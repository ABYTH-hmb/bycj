import std.collection.*

class SType {
    let base: String
    let dims = ArrayList<Int64>()
    init(base: String) { this.base = base }
    func scalar(): Bool { dims.isEmpty() && (base == "int" || base == "float") }
    func show(): String {
        var s = base
        for (d in dims) {
            if (d < 0) { s += "[]" } else { s += "[${d}]" }
        }
        s
    }
}

class SValue {
    let base: String
    let i: Int64
    let f: Float32
    init(v: Int64) { base = "int"; i = v; f = 0.0 }
    init(v: Float32) { base = "float"; i = 0; f = v }
    func asFloat(): Float32 { if (base == "int") { Float32(i) } else { f } }
    func truth(): Bool { if (base == "int") { i != 0 } else { f != 0.0 } }
}

class SInit {
    let index: Int64
    let expr: Node
    init(index: Int64, expr: Node) { this.index = index; this.expr = expr }
}

class SSymbol {
    let id: Int64
    let name: String
    let typ: SType
    let isConst: Bool
    let isGlobal: Bool
    let isFunc: Bool
    let params = ArrayList<SType>()
    let cells = HashMap<Int64,SValue>()
    var constReady = false
    init(id: Int64, name: String, typ: SType, isConst: Bool, isGlobal: Bool, isFunc: Bool) {
        this.id = id; this.name = name; this.typ = typ
        this.isConst = isConst; this.isGlobal = isGlobal; this.isFunc = isFunc
    }
}

class SemInfo {
    let types = HashMap<Int64,SType>()
    let symbols = HashMap<Int64,SSymbol>()
    let values = HashMap<Int64,SValue>()
    let initLists = HashMap<Int64,ArrayList<SInit>>()
    let declarations = ArrayList<SSymbol>()
    let uses = ArrayList<Node>()
    func typeOf(n: Node): SType { types[n.id] }
    func symbolOf(n: Node): SSymbol { symbols[n.id] }
    func constant(n: Node): SValue { values[n.id] }
    func initializers(n: Node): ArrayList<SInit> { initLists[n.id] }
    func dump(): String {
        var s = "SYMBOL  SCOPE     NAME : TYPE\n"
        for (x in declarations) {
            let scope = if (x.isGlobal) { "global" } else { "local" }
            var form = if (x.isConst) { "const " } else { "" }
            if (x.isFunc) {
                form += "func("
                for (i in 0..x.params.size) {
                    if (i > 0) { form += ", " }
                    form += x.params[i].show()
                }
                if (x.name == "putf") { form += ", ..." }
                form += ") -> "
            }
            s += "#${x.id}  ${scope}  ${x.name} : ${form}${x.typ.show()}\n"
        }
        s += "BINDINGS (source position -> declaration)\n"
        for (n in uses) {
            s += "${n.line}:${n.col} ${n.kind} ${n.name} -> #${symbolOf(n).id} : ${typeOf(n).show()}\n"
        }
        s
    }
}

func semError(n: Node, code: Int64, message: String): Nothing {
    throw IllegalArgumentException("Error type ${code} at Line ${n.line}: ${message} (column ${n.col})")
}

// Round the literal directly to IEEE-754 binary32, including hexadecimal floats.
func semFloat(n: Node): SValue {
    unsafe {
        let s = LibC.mallocCString(n.name)
        let v = strtof(s, CPointer<CString>())
        LibC.free(s)
        SValue(v)
    }
}

func semInt(n: Node): SValue {
    let chars = n.name.toArray()
    var radix: Int64 = 10
    var j: Int64 = 0
    if (chars.size > 1 && chars[0] == 48) {
        if (chars[1] == 120 || chars[1] == 88) { radix = 16; j = 2 }
        else { radix = 8 }
    }
    var v: Int64 = 0
    while (j < chars.size) {
        let ch = Int64(chars[j])
        let digit = if (ch >= 97) { ch - 87 } else if (ch >= 65) { ch - 55 } else { ch - 48 }
        if (digit < 0 || digit >= radix || v > (4294967295 - digit) / radix) {
            semError(n, 13, "invalid or out-of-range 32-bit integer literal " + n.name)
        }
        v = v * radix + digit; j++
    }
    SValue(semI32(v))
}

func semI32(v: Int64): Int64 {
    let low = v & 4294967295
    if (low > 2147483647) { low - 4294967296 } else { low }
}

func semBool(b: Bool): SValue { SValue(if (b) { 1i64 } else { 0i64 }) }

func semConvert(n: Node, v: SValue, target: String): SValue {
    if (v.base == target) { return v }
    if (target == "float") { return SValue(Float32(v.i)) }
    let f = Float64(v.f)
    if (!(f >= -2147483648.0 && f < 2147483648.0)) {
        semError(n, 13, "constant is outside the range of int32")
    }
    SValue(Int64(f))
}

func semBinary(n: Node, l: SValue, r: SValue): SValue {
    let op = n.name
    if (op == "&&") { return semBool(l.truth() && r.truth()) }
    if (op == "||") { return semBool(l.truth() || r.truth()) }
    if (l.base == "float" || r.base == "float") {
        let a = l.asFloat(); let b = r.asFloat()
        match (op) {
            case "+" => SValue(a+b)
            case "-" => SValue(a-b)
            case "*" => SValue(a*b)
            case "/" => SValue(a/b)
            case "<" => semBool(a<b)
            case "<=" => semBool(a<=b)
            case ">" => semBool(a>b)
            case ">=" => semBool(a>=b)
            case "==" => semBool(a==b)
            case "!=" => semBool(a!=b)
            case _ => semError(n,11,"unsupported float operator " + op)
        }
    } else {
        let a = l.i; let b = r.i
        if ((op == "/" || op == "%") && b == 0) {
            semError(n,13,"division by zero in a required constant expression")
        }
        match (op) {
            case "+" => SValue(semI32(a+b))
            case "-" => SValue(semI32(a-b))
            case "*" => SValue(semI32(a*b))
            case "/" => SValue(semI32(a/b))
            case "%" => SValue(a%b)
            case "<" => semBool(a<b)
            case "<=" => semBool(a<=b)
            case ">" => semBool(a>b)
            case ">=" => semBool(a>=b)
            case "==" => semBool(a==b)
            case "!=" => semBool(a!=b)
            case _ => semError(n,11,"unknown operator " + op)
        }
    }
}
