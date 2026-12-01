import std.collection.*

// The emitted program is a typed three-address instruction list serialized in
// C11. Only storage declarations, scalar operations, calls and jumps remain.
func irCType(base: String): String {
    if (base == "int") { return "int32_t" }
    if (base == "float") { return "float" }
    if (base == "string") { return "const char *" }
    return "void"
}

func irFloatLiteral(value: Float32): String {
    let bits = Int64(value.toBits())
    let sign = if (bits >= 0x80000000) { "-" } else { "" }
    let exponent = (bits / 0x800000) % 256
    var fraction = bits % 0x800000
    if (exponent == 255) {
        return sign + if (fraction == 0) { "INFINITY" } else { "NAN" }
    }
    // Six hexadecimal digits hold the 23 fraction bits exactly.
    fraction *= 2
    let digits = "0123456789abcdef"
    var hex = ""
    var factor: Int64 = 0x100000
    while (factor > 0) {
        let digit = fraction / factor
        hex += digits[digit..digit + 1]
        fraction %= factor
        factor /= 16
    }
    let lead = if (exponent == 0) { "0" } else { "1" }
    let power = if (exponent == 0) { -126 } else { exponent - 127 }
    return "${sign}0x${lead}.${hex}p${power}f"
}

func irLiteral(value: SValue): String {
    if (value.base == "float") { return irFloatLiteral(value.f) }
    return "${value.i}"
}

func irCount(dims: ArrayList<Int64>, first: Int64): Int64 {
    var count: Int64 = 1
    for (i in first..dims.size) { count *= dims[i] }
    return count
}

// C11 needs a positive storage bound even when SysY declares zero elements.
// Offsets continue to use the original semantic extents.
func irStorageCount(dims: ArrayList<Int64>): Int64 {
    let n = irCount(dims, 0)
    return if (n == 0) { 1 } else { n }
}

class IRWriter {
    let info: SemInfo
    let out = StringBuilder()
    var serial: Int64 = 0
    var returnType = "void"
    var loopHead = ""
    var loopExit = ""

    init(info: SemInfo) { this.info = info }

    func next(prefix: String): String {
        serial++
        return "ir_${prefix}${serial}"
    }

    func line(s: String): Unit { out.append(s); out.append("\n") }
    func ins(s: String): Unit { line("    " + s) }
    func label(s: String): Unit { line(s + ": ;") }

    func temp(ctype: String, value: String): String {
        let name = next("t")
        ins("${ctype} ${name} = ${value};")
        return name
    }

    func variable(s: SSymbol): String { return "v_${s.id}" }

    func functionName(s: SSymbol): String {
        if (s.name == "starttime" || s.name == "stoptime") {
            return "_sysy_" + s.name
        }
        if (s.name == "main") { return "main" }
        for (n in ["getint","getch","getfloat","getarray","getfarray","putint",
                   "putch","putfloat","putarray","putfarray","putf"]) {
            if (s.name == n) { return n }
        }
        return "fn_${s.id}"
    }

    func header(n: Node): String {
        let fn = info.symbolOf(n)
        let items = n.kids[1].kids
        var args = ""
        for (i in 0..items.size) {
            let p = info.symbolOf(items[i])
            if (i > 0) { args += ", " }
            let pointer = if (p.typ.dims.size > 0) { " *" } else { " " }
            args += irCType(p.typ.base) + pointer + variable(p)
        }
        if (items.size == 0) { args = "void" }
        return irCType(fn.typ.base) + " " + functionName(fn) + "(" + args + ")"
    }

    func writeProgram(root: Node): String {
        line("/* SysY typed three-address IR, executable C11 serialization */")
        line("#include <stdint.h>")
        line("#include <stddef.h>")
        line("#include <math.h>")
        line("_Static_assert(sizeof(float) == 4, \"SysY requires f32\");")
        line("extern int32_t getint(void), getch(void), getarray(int32_t *), getfarray(float *);")
        line("extern float getfloat(void);")
        line("extern void putint(int32_t), putch(int32_t), putfloat(float), putarray(int32_t,int32_t *), putfarray(int32_t,float *);")
        line("extern void putf(const char *, ...), _sysy_starttime(int32_t), _sysy_stoptime(int32_t);")
        for (n in root.kids) {
            if (n.kind == "func") { line(header(n) + ";") }
            else { globalStorage(n) }
        }
        for (n in root.kids) {
            if (n.kind != "func") { continue }
            returnType = info.symbolOf(n).typ.base
            line("")
            line(header(n) + " { /* SysY " + n.name + " */")
            stmt(n.kids[2])
            line("}")
        }
        return out.toString()
    }

    func globalStorage(n: Node): Unit {
        let sym = info.symbolOf(n)
        let dims = sym.typ.dims
        var head = "static " + irCType(sym.typ.base) + " " + variable(sym)
        let slots = info.initializers(n)
        if (dims.size == 0) {
            let value = if (slots.size == 0) { "0" } else {
                irLiteral(info.constant(slots[0].expr))
            }
            line(head + " = " + value + ";")
            return
        }
        head += "[${irStorageCount(dims)}]"
        if (slots.size == 0) { line(head + " = {0};"); return }
        line(head + " = {")
        for (slot in slots) {
            ins("[${slot.index}] = ${irLiteral(info.constant(slot.expr))},")
        }
        line("};")
    }

    func convert(value: String, fromType: String, toType: String): String {
        if (fromType == toType) { return value }
        return temp(irCType(toType), "(" + irCType(toType) + ")" + value)
    }

    func asType(n: Node, toType: String): String {
        return convert(expr(n), info.typeOf(n).base, toType)
    }

    func localStorage(n: Node): Unit {
        let sym = info.symbolOf(n)
        let dims = sym.typ.dims
        let name = variable(sym)
        let ty = irCType(sym.typ.base)
        if (dims.size == 0) {
            ins(ty + " " + name + ";")
            if (n.kids.size == 3) {
                let slots = info.initializers(n)
                let value = if (slots.size == 0) { "0" } else { asType(slots[0].expr, sym.typ.base) }
                ins(name + " = " + value + ";")
            }
            return
        }
        let count = irStorageCount(dims)
        if (n.kids.size < 3) { ins("${ty} ${name}[${count}];"); return }
        ins("${ty} ${name}[${count}] = {0};")
        for (slot in info.initializers(n)) {
            let value = asType(slot.expr, sym.typ.base)
            ins("${name}[${slot.index}] = ${value};")
        }
    }

    func address(n: Node): String {
        let sym = info.symbolOf(n)
        let dims = sym.typ.dims
        let base = variable(sym)
        if (dims.size == 0) { return "(&" + base + ")" }
        if (n.kids.size == 0) { return base }
        var offset = "0"
        for (i in 0..n.kids.size) {
            let idx = expr(n.kids[i])
            let wide = temp("ptrdiff_t", "(ptrdiff_t)" + idx)
            let stride = irCount(dims, i + 1)
            let step = if (stride == 1) { wide } else { temp("ptrdiff_t", "${wide} * ${stride}") }
            offset = if (i == 0) { step } else { temp("ptrdiff_t", offset + " + " + step) }
        }
        return temp(irCType(sym.typ.base) + " *", base + " + " + offset)
    }

    func callExpr(n: Node): String {
        let fn = info.symbolOf(n)
        var operands = ""
        for (i in 0..n.kids.size) {
            let arg = n.kids[i]
            var value = expr(arg)
            if (i < fn.params.size && fn.params[i].dims.size == 0 && fn.params[i].base != "string") {
                value = convert(value, info.typeOf(arg).base, fn.params[i].base)
            }
            if (i > 0) { operands += ", " }
            operands += value
        }
        if (n.name == "starttime" || n.name == "stoptime") { operands = "${n.line}" }
        let op = functionName(fn) + "(" + operands + ")"
        if (fn.typ.base == "void") { ins(op + ";"); return "" }
        return temp(irCType(fn.typ.base), op)
    }

    func branch(n: Node, yes: String, no: String): Unit {
        if (n.kind == "binary" && (n.name == "&&" || n.name == "||")) {
            let rhs = next("rhs")
            if (n.name == "&&") { branch(n.kids[0], rhs, no) }
            else { branch(n.kids[0], yes, rhs) }
            label(rhs)
            branch(n.kids[1], yes, no)
            return
        }
        if (n.kind == "unary" && n.name == "!") { branch(n.kids[0], no, yes); return }
        let value = expr(n)
        ins("if (" + value + " != 0) goto " + yes + "; else goto " + no + ";")
    }

    func booleanValue(n: Node): String {
        let dest = next("t")
        let yes = next("true")
        let no = next("false")
        let done = next("join")
        ins("int32_t " + dest + ";")
        branch(n, yes, no)
        label(yes); ins(dest + " = 1;"); ins("goto " + done + ";")
        label(no); ins(dest + " = 0;")
        label(done)
        return dest
    }

    func expr(n: Node): String {
        match (n.kind) {
            case "int" | "float" => return irLiteral(info.constant(n))
            case "string" => return frontCString(n)
            case "ref" =>
                let ptr = address(n)
                if (info.typeOf(n).dims.size > 0) { return ptr }
                return temp(irCType(info.typeOf(n).base), "*" + ptr)
            case "call" => return callExpr(n)
            case "unary" =>
                let v = expr(n.kids[0])
                return temp(irCType(info.typeOf(n).base), n.name + "(" + v + ")")
            case "binary" =>
                if (n.name == "&&" || n.name == "||") { return booleanValue(n) }
                let lt = info.typeOf(n.kids[0]).base
                let rt = info.typeOf(n.kids[1]).base
                let common = if (lt == "float" || rt == "float") { "float" } else { "int" }
                let a = asType(n.kids[0], common)
                let b = asType(n.kids[1], common)
                return temp(irCType(info.typeOf(n).base), "(" + a + ") " + n.name + " (" + b + ")")
            case _ => throw IllegalArgumentException("IR: unknown expression " + n.kind)
        }
    }

    func stmt(n: Node): Unit {
        match (n.kind) {
            case "block" =>
                ins("{")
                for (child in n.kids) { stmt(child) }
                ins("}")
            case "var" | "const" => localStorage(n)
            case "assign" =>
                let ptr = address(n.kids[0])
                let value = asType(n.kids[1], info.typeOf(n.kids[0]).base)
                ins("*" + ptr + " = " + value + ";")
            case "exprstmt" =>
                if (n.kids.size > 0) { expr(n.kids[0]) }
                ()
            case "return" =>
                if (n.kids.size == 0) { ins("return;") }
                else { ins("return " + asType(n.kids[0], returnType) + ";") }
            case "if" =>
                let yes = next("if")
                let done = next("join")
                let no = if (n.kids.size == 3) { next("else") } else { done }
                branch(n.kids[0], yes, no)
                label(yes); stmt(n.kids[1])
                if (n.kids.size == 3) { ins("goto " + done + ";"); label(no); stmt(n.kids[2]) }
                label(done)
            case "while" =>
                let savedHead = loopHead
                let savedExit = loopExit
                loopHead = next("while")
                loopExit = next("exit")
                let body = next("body")
                label(loopHead); branch(n.kids[0], body, loopExit)
                label(body); stmt(n.kids[1]); ins("goto " + loopHead + ";")
                label(loopExit)
                loopHead = savedHead
                loopExit = savedExit
            case "break" => ins("goto " + loopExit + ";")
            case "continue" => ins("goto " + loopHead + ";")
            case _ => throw IllegalArgumentException("IR: unknown statement " + n.kind)
        }
    }
}

func emitIR(root: Node, info: SemInfo): String { return IRWriter(info).writeProgram(root) }
