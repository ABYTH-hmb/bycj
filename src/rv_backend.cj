import std.collection.*
import std.convert.*

// Input is the restricted C11 spelling emitted by IRWriter, not general C.
// Storage is laid out once per function; a four-byte SysY element and an
// eight-byte pointer/index are deliberately distinct.
func rvBefore(s: String, delimiter: String): String {
    let i = s.indexOf(delimiter) ?? s.size
    s[0..i].trimAscii()
}

func rvAfter(s: String, delimiter: String): String {
    let i = s.indexOf(delimiter) ?? throw IllegalArgumentException("RV64: expected " + delimiter + " in " + s)
    s[i + delimiter.size..s.size].trimAscii()
}

func rvDropEnd(s: String, suffix: String): String {
    if (s.endsWith(suffix)) { s[0..s.size - suffix.size].trimAscii() } else { s }
}

func rvAlign(n: Int64, alignment: Int64): Int64 { (n + alignment - 1) / alignment * alignment }

func rvFloatBits(s: String): Int64 {
    unsafe {
        let text = LibC.mallocCString(s)
        let value = strtof(text, CPointer<CString>())
        LibC.free(text)
        return Int64(value.toBits())
    }
}

func rvFloatSpelling(s: String): Bool {
    s.contains(".") || s.contains("INFINITY") || s.contains("NAN") ||
        s.contains("p") || s.contains("P")
}

class RVSlot {
    let name: String
    let kind: String
    let count: Int64
    let array: Bool
    var offset: Int64 = 0
    init(decl: String) {
        let words = decl.split(" ", removeEmpty: true)
        let word = words[words.size - 1]
        let raw = if (word.startsWith("*")) { word[1..word.size] } else { word }
        name = rvBefore(raw, "[")
        array = raw.contains("[")
        count = if (array) { Int64.parse(rvDropEnd(rvAfter(raw, "["), "]")) } else { 1 }
        let ptr = decl.contains("*")
        kind = match (words[0]) {
            case "float" => if (ptr) { "fptr" } else { "f32" }
            case "ptrdiff_t" => "i64"
            case "int32_t" => if (ptr) { "iptr" } else { "i32" }
            case _ => throw IllegalArgumentException("RV64: unknown storage " + decl)
        }
    }
    func width(): Int64 { if (kind == "f32" || kind == "i32") { 4 } else { 8 } }
}

func rvDecl(s: String): Bool {
    s.startsWith("int32_t ") || s.startsWith("float ") || s.startsWith("ptrdiff_t ")
}

func rvLabel(s: String): String { ".L" + s }

class RVProgram {
    let globals = HashMap<String, RVSlot>()
    let constants = HashMap<String, String>()
    let pool = StringBuilder()
    let output = StringBuilder()
    var serial: Int64 = 0
    func write(s: String): Unit { output.append(s); output.append("\n") }
    func fresh(): String {
        serial++
        ".Lrv_data_${serial}"
    }
    func literal(s: String): String {
        if (constants.contains(s)) { return constants[s] }
        let name = fresh()
        constants[s] = name
        if (s.startsWith("\"")) {
            pool.append(name + ":\n    .asciz " + s + "\n")
        } else {
            pool.append(".p2align 2\n" + name + ":\n    .word ${rvFloatBits(s)}\n")
        }
        name
    }
    func dataWord(s: String, kind: String): Unit {
        write("    .word " + if (kind == "f32") { "${rvFloatBits(s)}" } else { s })
    }
    func global(lines: Array<String>, start: Int64): Int64 {
        let decl = rvAfter(lines[start], "static ")
        let slot = RVSlot(rvBefore(decl," = "))
        globals[slot.name] = slot
        let initial = rvDropEnd(rvAfter(decl," = "),";")
        write(".section .data"); write(".p2align 2"); write(slot.name + ":")
        if (!slot.array) { dataWord(initial,slot.kind); return start + 1 }
        if (initial == "{0}") { write("    .zero ${4 * slot.count}"); return start + 1 }
        var i = start + 1
        var cursor: Int64 = 0
        while (i < lines.size && lines[i].trimAscii() != "};") {
            let row = lines[i].trimAscii()
            let index = Int64.parse(rvBefore(row[1..row.size],"]"))
            if (index > cursor) { write("    .zero ${4 * (index - cursor)}") }
            dataWord(rvDropEnd(rvAfter(row," = "),","),slot.kind)
            cursor = index + 1
            i++
        }
        if (slot.count > cursor) { write("    .zero ${4 * (slot.count - cursor)}") }
        i + 1
    }
    func generate(input: String): String {
        let lines = input.split("\n")
        var i: Int64 = 0
        while (i < lines.size) {
            let row = lines[i]
            if (row.startsWith("static ")) { i = global(lines,i); continue }
            if (row.contains(" { /* SysY ")) {
                let head = rvBefore(row," {")
                let begin = i + 1
                i = begin
                while (i < lines.size && lines[i] != "}") { i++ }
                if (i == lines.size) { throw IllegalArgumentException("RV64: unterminated function " + head) }
                RVFunction(this,head).emit(lines[begin..i])
            }
            i++
        }
        write(".section .rodata"); output.append(pool.toString())
        write(".section .note.GNU-stack,\"\",@progbits")
        output.toString()
    }
}

// The integer and float argument register banks advance independently. Once
// fa0-fa7 are full, remaining named floats use the integer calling convention.
class RVArguments {
    var integers: Int64 = 0
    var floats: Int64 = 0
    var stack: Int64 = 0
    func location(floating: Bool): String {
        if (floating && floats < 8) { let n = floats; floats++; return "fa${n}" }
        if (integers < 8) { let n = integers; integers++; return "a${n}" }
        let n = stack; stack += 8; "${n}"
    }
}

func rvAssembly(ir: String): String { RVProgram().generate(ir) }
