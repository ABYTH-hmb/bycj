import std.collection.*
import std.convert.*

// These passes consume only IRWriter's typed three-address serialization.
// Strings in putf remain byte-for-byte unchanged during name substitution.
func optTrim(s: String): String {
    let b = s.toArray()
    var i: Int64 = 0
    var j = b.size
    while (i < j && b[i] <= 32) { i++ }
    while (j > i && b[j-1] <= 32) { j-- }
    return s[i..j]
}

func optWord(c: UInt8): Bool {
    return (c >= 65 && c <= 90) || (c >= 97 && c <= 122) ||
        (c >= 48 && c <= 57) || c == 95
}

func optWords(s: String, visit: (String) -> String): String {
    let b = s.toArray()
    let out = StringBuilder()
    var i: Int64 = 0
    var begin: Int64 = 0
    while (i < b.size) {
        if (b[i] == 34) {
            i++
            while (i < b.size) {
                let c = b[i]
                i++
                if (c == 34) { break }
                if (c == 92 && i < b.size) { i++ }
            }
        } else if (optWord(b[i])) {
            let first = i
            while (i < b.size && optWord(b[i])) { i++ }
            out.append(s[begin..first])
            out.append(visit(s[first..i]))
            begin = i
        } else { i++ }
    }
    out.append(s[begin..s.size])
    return out.toString()
}

func optInt(s: String): Bool {
    if (s.size == 0 || s.size > 11) { return false }
    let b = s.toArray()
    let start = if (b[0] == 45) { 1i64 } else { 0i64 }
    if (start == b.size) { return false }
    for (i in start..b.size) { if (b[i] < 48 || b[i] > 57) { return false } }
    let n = Int64.parse(s)
    return n >= -2147483648 && n <= 2147483647
}

func optEval(left: Int64, op: String, right: Int64): String {
    match (op) {
        case "+" => return semI32(left + right).toString()
        case "-" => return semI32(left - right).toString()
        case "*" => return semI32(left * right).toString()
        case "/" | "%" =>
            if (right == 0 || (left == -2147483648 && right == -1)) { return "" }
            return (if (op == "/") { left / right } else { left % right }).toString()
        case "==" => return if (left == right) { "1" } else { "0" }
        case "!=" => return if (left != right) { "1" } else { "0" }
        case "<" => return if (left < right) { "1" } else { "0" }
        case ">" => return if (left > right) { "1" } else { "0" }
        case "<=" => return if (left <= right) { "1" } else { "0" }
        case ">=" => return if (left >= right) { "1" } else { "0" }
        case _ => return ""
    }
}

func optFold(rhs: String): String {
    let words = rhs.split(" ", removeEmpty: true)
    if (words.size == 3 && words[0].startsWith("(") && words[0].endsWith(")") &&
        words[2].startsWith("(") && words[2].endsWith(")")) {
        let a = words[0][1..words[0].size-1]
        let b = words[2][1..words[2].size-1]
        if (optInt(a) && optInt(b)) {
            let v = optEval(Int64.parse(a), words[1], Int64.parse(b))
            if (v != "") { return v }
        }
    } else if ((rhs.startsWith("-(") || rhs.startsWith("+(")) && rhs.endsWith(")")) {
        let a = rhs[2..rhs.size-1]
        if (optInt(a)) {
            return if (rhs.startsWith("-")) { semI32(-Int64.parse(a)).toString() } else { a }
        }
    }
    return rhs
}

func optScalar(s: String): String {
    if (s.startsWith("*(&v_") && s.endsWith(")")) { return s[3..s.size-1] }
    return s
}

func optCall(s: String): Bool {
    let bytes = s.toArray()
    var i: Int64 = 0
    while (i < bytes.size && optWord(bytes[i])) { i++ }
    return i > 0 && i < bytes.size && bytes[i] == 40
}

class OptLocal {
    let names = HashSet<String>()
    let known = HashMap<String,String>()
    let propagate: Bool
    let fold: Bool
    init(p: Bool, f: Bool) { propagate = p; fold = f }

    func use(s: String): String {
        if (!propagate) { return s }
        // A bare decimal INT32_MIN has wider type in C11 expressions. Leave
        // the corresponding i32 temporary in place when used as an operand.
        return optWords(s, { v =>
            if (v.startsWith("ir_t") && known.contains(v) && known[v] != "-2147483648") {
                known[v]
            } else { v }
        })
    }

    func line(raw: String): String {
        let text = optTrim(raw)
        if (raw.contains("{ /* SysY ")) { names.clear(); known.clear(); return raw }
        if (!raw.startsWith("    ")) { known.clear(); return raw }
        if (optCall(text)) {
            let rewritten = use(text)
            known.clear()
            return "    " + rewritten
        }
        let fields = text.split(" = ")
        if (fields.size != 2 || !text.endsWith(";")) {
            if (text.startsWith("int32_t ") && text.endsWith(";")) {
                let name = text[8..text.size-1]
                names.add(name)
                known.remove(name)
                return raw
            }
            let replaced = use(text)
            if (text.startsWith("goto ") || text.startsWith("if (") ||
                text.startsWith("return")) { known.clear() }
            return "    " + replaced
        }
        let lhs = fields[0]
        var rhs = fields[1][0..fields[1].size-1]
        let scalar = optScalar(rhs)
        if (propagate && scalar != rhs && known.contains(scalar)) { rhs = known[scalar] }
        else { rhs = use(rhs) }
        let target = if (lhs.startsWith("int32_t ")) { lhs[8..lhs.size] } else { optScalar(lhs) }
        if (lhs.startsWith("int32_t ") && !target.startsWith("*")) { names.add(target) }
        if (optCall(rhs) || (lhs.startsWith("*") && lhs == target)) { known.clear() }
        if (names.contains(target)) {
            if (fold) { rhs = optFold(rhs) }
            known.remove(target)
            if (optInt(rhs)) { known[target] = rhs }
        }
        return "    " + lhs + " = " + rhs + ";"
    }
}

// Fold literal edges before tracing reachable instructions. Keep lexical
// braces from the original serialization, including braces around dead blocks.
func optReach(lines: ArrayList<String>): ArrayList<String> {
    let labels = HashMap<String,Int64>()
    for (i in 0..lines.size) {
        let s = optTrim(lines[i])
        if (s.endsWith(": ;")) { labels[s[0..s.size-3]] = i }
        if (s.startsWith("if (")) {
            let parts = s.split(" ", removeEmpty: true)
            if (parts.size == 9) {
                let value = parts[1][1..parts[1].size]
                if (optInt(value)) {
                    lines[i] = "    goto " + if (Int64.parse(value) != 0) { parts[5] } else { parts[8] }
                }
            }
        }
    }
    let pending = ArrayList<Int64>()
    let live = HashSet<Int64>()
    pending.add(0)
    while (!pending.isEmpty()) {
        let i = pending.remove(at: pending.size-1)
        if (i >= lines.size || live.contains(i)) { continue }
        live.add(i)
        let s = optTrim(lines[i])
        if (s.startsWith("goto ")) { pending.add(labels[s[5..s.size-1]]) }
        else if (s.startsWith("if (")) {
            let t = s.split("goto ")
            for (j in 1..t.size) { pending.add(labels[t[j].split(";")[0]]) }
        } else if (!s.startsWith("return ") && s != "return;") { pending.add(i+1) }
    }
    let out = ArrayList<String>()
    for (i in 0..lines.size) {
        let s = optTrim(lines[i])
        if (live.contains(i) || s == "{" || s == "}") { out.add(lines[i]) }
    }
    return out
}

func optDropTemps(lines: ArrayList<String>): ArrayList<String> {
    let uses = HashSet<String>()
    let keep = Array<Bool>(lines.size, repeat:true)
    var i = lines.size
    while (i > 0) {
        i--
        let s = optTrim(lines[i])
        let fields = s.split(" = ")
        var operands = s
        if (fields.size == 2 && fields[0].startsWith("int32_t ir_t")) {
            let name = fields[0][8..fields[0].size]
            let rhs = fields[1][0..fields[1].size-1]
            // An unused constant has neither observable effects nor traps.
            if (!uses.contains(name) && optInt(rhs)) { keep[i] = false; continue }
            operands = rhs
        }
        optWords(operands, { v => if (v.startsWith("ir_t")) { uses.add(v) }; v })
    }
    let out = ArrayList<String>()
    for (k in 0..lines.size) { if (keep[k]) { out.add(lines[k]) } }
    return out
}

func rvOptimize(ir: String, mode: String): String {
    if (mode == "none") { return ir }
    if (!["all","prop","fold","dce"].contains(mode)) {
        throw IllegalArgumentException("unknown optimization pass: " + mode)
    }
    let passes = OptLocal(mode == "all" || mode == "prop", mode == "all" || mode == "fold")
    let dead = mode == "all" || mode == "dce"
    let out = StringBuilder()
    let body = ArrayList<String>()
    var inside = false
    for (line in ir.split("\n", removeEmpty:false)) {
        if (line.contains("{ /* SysY ")) { inside = true }
        if (!inside) { out.append(line + "\n"); continue }
        body.add(passes.line(line))
        if (line == "}") {
            let filtered = if (dead) { optDropTemps(optReach(body)) } else { body }
            for (s in filtered) { out.append(s + "\n") }
            inside = false
            body.clear()
        }
    }
    return out.toString()
}
