import std.collection.*

// The baseline backend annotates actual lw/sw instructions that access
// non-aliased i32 IR temporaries. Their canonical stack slots remain valid
// spill locations. Non-candidates (including globals and addresses) stay put.
class ColorInsn {
    var def: Int64 = -1
    var useId: Int64 = -1
    let succ = ArrayList<Int64>()
    var liveIn = HashSet<Int64>()
    var liveOut = HashSet<Int64>()
    let code: String
    let original: String
    let mark: String
    init(line: String) {
        original = line
        let parts = line.split("#", removeEmpty:false)
        code = optTrim(parts[0])
        mark = if (parts.size > 1) { optTrim(parts[1]) } else { "" }
    }
}

func colorSetEqual(a: HashSet<Int64>, b: HashSet<Int64>): Bool {
    if (a.size != b.size) { return false }
    for (v in a) { if (!b.contains(v)) { return false } }
    return true
}

class ColorFunction {
    let lines = ArrayList<ColorInsn>()
    let names = ArrayList<String>()
    let ids = HashMap<String,Int64>()
    let edges = ArrayList<HashSet<Int64>>()
    let assignment = ArrayList<Int64>()
    let labels = HashMap<String,Int64>()
    let regs = ["s1","s2","s3"]
    var rounds: Int64 = 0
    var enable = true
    let title: String
    init(raw: ArrayList<String>) {
        title = optTrim(raw[0]).split(" ",removeEmpty:true)[1].split(",")[0]
        for (line in raw) {
            let item = ColorInsn(line)
            if (item.code.endsWith(":")) { labels[item.code[0..item.code.size-1]] = lines.size }
            if (item.mark.startsWith("vload ") || item.mark.startsWith("vstore ")) {
                let name = item.mark.split(" ",removeEmpty:true)[1]
                if (!ids.contains(name)) {
                    ids[name] = names.size
                    names.add(name)
                    edges.add(HashSet<Int64>())
                    assignment.add(-1)
                }
                if (item.mark.startsWith("vload ")) { item.useId = ids[name] }
                else { item.def = ids[name] }
            }
            lines.add(item)
        }
        connect()
        if (enable && names.size > 0) { solveLiveness(); interfere(); allocate() }
    }

    func connect(): Unit {
        for (i in 0..lines.size) {
            let ins = lines[i]
            let code = ins.code
            let parts = code.split(" ",removeEmpty:true)
            let op = if (parts.size > 0) { parts[0] } else { "" }
            if (op == "ret" || op == "jr" || op == "tail") { continue }
            let unconditional = op == "j"
            let conditional = op.startsWith("b") && !code.endsWith(":")
            if (unconditional || conditional) {
                let args = code[op.size..code.size].split(",")
                let dest = optTrim(args[args.size-1])
                if (!labels.contains(dest)) { enable = false; return }
                ins.succ.add(labels[dest])
            }
            if (!unconditional && i+1 < lines.size) { ins.succ.add(i+1) }
        }
    }

    func solveLiveness(): Unit {
        var changed = true
        while (changed) {
            changed = false
            rounds++
            var i = lines.size
            while (i > 0) {
                i--
                let ins = lines[i]
                let after = HashSet<Int64>()
                for (j in ins.succ) { for (v in lines[j].liveIn) { after.add(v) } }
                let before = HashSet<Int64>()
                for (v in after) { if (v != ins.def) { before.add(v) } }
                if (ins.useId >= 0) { before.add(ins.useId) }
                if (!colorSetEqual(before, ins.liveIn) || !colorSetEqual(after, ins.liveOut)) {
                    changed = true
                    ins.liveIn = before
                    ins.liveOut = after
                }
            }
        }
    }

    func interfere(): Unit {
        for (ins in lines) {
            if (ins.def < 0) { continue }
            for (v in ins.liveOut) {
                if (v != ins.def) {
                    edges[ins.def].add(v)
                    edges[v].add(ins.def)
                }
            }
        }
    }

    func allocate(): Unit {
        let removed = HashSet<Int64>()
        let order = ArrayList<Int64>()
        while (order.size < names.size) {
            var choice: Int64 = -1
            var maxDegree: Int64 = -1
            for (v in 0..names.size) {
                if (removed.contains(v)) { continue }
                var degree: Int64 = 0
                for (u in edges[v]) { if (!removed.contains(u)) { degree++ } }
                if (degree < regs.size) { choice = v; break }
                if (degree > maxDegree) { maxDegree = degree; choice = v }
            }
            removed.add(choice)
            order.add(choice)
        }
        while (!order.isEmpty()) {
            let v = order.remove(at:order.size-1)
            let unavailable = HashSet<Int64>()
            for (u in edges[v]) { unavailable.add(assignment[u]) }
            for (color in 0..regs.size) {
                if (!unavailable.contains(color)) { assignment[v] = color; break }
            }
        }
    }

    func setText(values: HashSet<Int64>): String {
        var s = "{"
        for (i in 0..names.size) {
            if (values.contains(i)) {
                if (s.size > 1) { s += "," }
                s += names[i]
            }
        }
        return s + "}"
    }

    func trace(out: StringBuilder): Unit {
        out.append("function ${title}  colors={s1,s2,s3}  fixed-point rounds=${rounds}\n")
        if (!enable) { out.append("unresolved branch: using stack baseline\n"); return }
        for (i in 0..lines.size) {
            let ins = lines[i]
            if (ins.def >= 0 || ins.useId >= 0 || ins.succ.size > 1) {
                let label = if (ins.mark == "") { ins.code } else { ins.mark }
                out.append("  [${i}] ${label}  IN=" + setText(ins.liveIn) +
                    "  OUT=" + setText(ins.liveOut) + "\n")
            }
        }
        for (i in 0..names.size) {
            let alloc = if (assignment[i] < 0) { "spill(stack)" } else { regs[assignment[i]] }
            out.append("  " + names[i] + " neighbors=" + setText(edges[i]) + " -> " + alloc + "\n")
        }
    }

    func emit(out: StringBuilder): Unit {
        for (ins in lines) {
            if (ins.mark == "color-save" || ins.mark == "color-restore") {
                for (i in 0..regs.size) {
                    if (assignment.contains(i)) {
                        let op = if (ins.mark == "color-save") { "sd" } else { "ld" }
                        out.append("    ${op} ${regs[i]}, ${-24 - i*8}(s0)\n")
                    }
                }
            } else if (ins.def >= 0 || ins.useId >= 0) {
                let v = if (ins.def >= 0) { ins.def } else { ins.useId }
                let color = assignment[v]
                if (color < 0) { out.append(ins.original + "\n"); continue }
                let operand = optTrim(ins.code[2..ins.code.size].split(",")[0])
                if (ins.def >= 0) {
                    // An sw followed by lw sign-extends its 32-bit value.
                    out.append("    addiw ${regs[color]}, ${operand}, 0\n")
                } else { out.append("    mv ${operand}, ${regs[color]}\n") }
            } else { out.append(ins.original + "\n") }
        }
    }
}

func colorProgram(text: String, trace: Bool): String {
    let out = StringBuilder()
    var inside = false
    let body = ArrayList<String>()
    for (line in text.split("\n", removeEmpty:false)) {
        let s = optTrim(line)
        if (s.startsWith(".type ") && s.contains("@function")) { inside = true }
        if (inside) {
            body.add(line)
            if (s.startsWith(".size ")) {
                let function = ColorFunction(body)
                if (trace) { function.trace(out) } else { function.emit(out) }
                body.clear()
                inside = false
            }
        } else if (!trace) { out.append(line + "\n") }
    }
    if (inside) { throw IllegalArgumentException("unterminated assembly function") }
    return out.toString()
}

func rvColor(asmText: String): String { return colorProgram(asmText,false) }
func rvColorTrace(asmText: String): String { return colorProgram(asmText,true) }
