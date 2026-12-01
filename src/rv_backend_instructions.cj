import std.collection.*
import std.convert.*

class RVFunction {
    let program: RVProgram
    let name: String
    let result: String
    let slots = HashMap<String,RVSlot>()
    let ordered = ArrayList<RVSlot>()
    let params = ArrayList<RVSlot>()
    // ra, s0; s1-s3 are reserved for the optional coloring pass.
    var used: Int64 = 40
    init(program: RVProgram, header: String) {
        this.program = program
        let fields = rvBefore(header,"(").split(" ",removeEmpty: true)
        name = fields[1]
        result = if (fields[0] == "float") { "f32" } else { fields[0] }
        let args = rvDropEnd(rvAfter(header,"("),")")
        if (args != "void") {
            for (arg in args.split(",")) {
                let slot = RVSlot(arg.trimAscii())
                allocate(slot); params.add(slot)
            }
        }
    }

    func allocate(slot: RVSlot): Unit {
        if (slots.contains(slot.name)) { throw IllegalArgumentException("RV64: duplicate storage " + slot.name) }
        used = rvAlign(used + slot.width() * slot.count,slot.width())
        slot.offset = -used
        slots[slot.name] = slot
        ordered.add(slot)
    }
    func instruction(s: String): Unit { program.write("    " + s) }
    func mark(s: String): Unit { program.write(s + ":") }
    func addressOffset(dst: String, base: String, offset: Int64): Unit {
        if (offset >= -2048 && offset <= 2047) {
            instruction("addi ${dst}, ${base}, ${offset}")
        } else {
            instruction("li t6, ${offset}"); instruction("add ${dst}, ${base}, t6")
        }
    }
    func memory(op: String, reg: String, base: String, offset: Int64, note: String): Unit {
        if (offset >= -2048 && offset <= 2047) {
            instruction("${op} ${reg}, ${offset}(${base})" + note)
        } else {
            addressOffset("t6",base,offset); instruction("${op} ${reg}, 0(t6)" + note)
        }
    }
    func slotOf(s: String): RVSlot {
        if (slots.contains(s)) { return slots[s] }
        if (program.globals.contains(s)) { return program.globals[s] }
        throw IllegalArgumentException("RV64: unknown value " + s)
    }
    func kindOf(s: String): String {
        if (s.startsWith("ir_t") || s.startsWith("v_")) {
            let slot = slotOf(s)
            if (slot.array) { return if (slot.kind == "f32") { "fptr" } else { "iptr" } }
            return slot.kind
        }
        if (s.startsWith("\"")) { return "iptr" }
        if (rvFloatSpelling(s)) { return "f32" }
        "i32"
    }
    func address(slot: RVSlot, dst: String): Unit {
        if (slots.contains(slot.name)) { addressOffset(dst,"s0",slot.offset) }
        else { instruction("la ${dst}, " + slot.name) }
    }
    func access(slot: RVSlot, op: String, reg: String, reading: Bool): Unit {
        if (slots.contains(slot.name)) {
            var note = ""
            if (slot.kind == "i32" && slot.name.startsWith("ir_t")) {
                note = if (reading) { " # vload " } else { " # vstore " }
                note += slot.name
            }
            memory(op,reg,"s0",slot.offset,note)
        } else {
            instruction("la t6, " + slot.name)
            instruction("${op} ${reg}, 0(t6)")
        }
    }
    func readInt(s: String, dst: String): Unit {
        if (s.startsWith("\"")) { instruction("la ${dst}, " + program.literal(s)); return }
        if (!s.startsWith("ir_t") && !s.startsWith("v_")) {
            instruction("li ${dst}, " + s); return
        }
        let slot = slotOf(s)
        if (slot.array) { address(slot,dst); return }
        access(slot,if (slot.width() == 8) { "ld" } else { "lw" },dst,true)
    }
    func readFloat(s: String, dst: String): Unit {
        if (s.startsWith("ir_t") || s.startsWith("v_")) { access(slotOf(s),"flw",dst,true); return }
        instruction("la t6, " + program.literal(s))
        instruction("flw ${dst}, 0(t6)")
    }
    func save(slot: RVSlot): Unit {
        if (slot.kind == "f32") { access(slot,"fsw","ft0",false) }
        else { access(slot,if (slot.width() == 8) { "sd" } else { "sw" },"t0",false) }
    }
    func receive(): Unit {
        let abi = RVArguments()
        for (slot in params) {
            let loc = abi.location(slot.kind == "f32")
            if (loc.startsWith("fa")) { access(slot,"fsw",loc,false) }
            else if (loc.startsWith("a")) {
                access(slot,if (slot.width() == 8) { "sd" } else { "sw" },loc,false)
            } else {
                memory(if (slot.width() == 8) { "ld" } else { "lw" },"t0","s0",Int64.parse(loc),"")
                access(slot,if (slot.width() == 8) { "sd" } else { "sw" },"t0",false)
            }
        }
    }
    func emit(lines: Array<String>): Unit {
        for (raw in lines) {
            let s = rvDropEnd(raw.trimAscii(),";")
            if (rvDecl(s)) { allocate(RVSlot(rvBefore(s," = "))) }
        }
        program.write(".text"); program.write(".p2align 2")
        program.write(".globl " + name); program.write(".type " + name + ", @function"); mark(name)
        for (slot in ordered) {
            if (!slot.array) {
                let kind = if (slot.kind.endsWith("ptr")) { "addr" } else { slot.kind }
                program.write("# slot " + slot.name + " ${slot.offset} " + kind)
            }
        }
        instruction("mv t4, sp")
        addressOffset("sp","sp",-rvAlign(used,16))
        instruction("sd ra, -8(t4)"); instruction("sd s0, -16(t4)"); instruction("mv s0, t4")
        program.write("# color-save")
        receive()
        for (raw in lines) { this.statement(raw.trimAscii()) }
        if (name == "main") { instruction("li a0, 0") }
        mark(".Lrv_return_" + name)
        program.write("# color-restore")
        instruction("ld ra, -8(s0)"); instruction("mv sp, s0"); instruction("ld s0, -16(sp)")
        instruction("ret"); program.write(".size ${name}, .-${name}")
    }

    func invoke(call: String): Unit {
        let fn = rvBefore(call,"(")
        let raw = rvDropEnd(rvAfter(call,"("),")")
        let args = raw.split(", ",removeEmpty: true)
        let abi = RVArguments()
        let locations = ArrayList<String>()
        for (a in args) { locations.add(abi.location(kindOf(a) == "f32" && fn != "putf")) }
        let bytes = rvAlign(abi.stack,16)
        if (bytes > 0) { addressOffset("sp","sp",-bytes) }
        for (i in 0..args.size) {
            let a = args[i]
            let loc = locations[i]
            if (loc.startsWith("fa")) { readFloat(a,loc); continue }
            let dst = if (loc.startsWith("a")) { loc } else { "t0" }
            if (kindOf(a) == "f32") {
                readFloat(a,"ft0")
                if (fn == "putf") {
                    // C default argument promotion: variadic float becomes double.
                    instruction("fcvt.d.s ft0, ft0"); instruction("fmv.x.d ${dst}, ft0")
                } else { instruction("fmv.x.w ${dst}, ft0") }
            } else { readInt(a,dst) }
            if (!loc.startsWith("a")) { memory("sd",dst,"sp",Int64.parse(loc),"") }
        }
        instruction("call " + fn)
        if (bytes > 0) { addressOffset("sp","sp",bytes) }
    }

    func integerOperation(op: String, wide: Bool): Unit {
        let arith = match (op) {
            case "+" => "add"
            case "-" => "sub"
            case "*" => "mul"
            case "/" => "div"
            case "%" => "rem"
            case _ => ""
        }
        if (arith != "") {
            instruction(arith + (if (wide) { "" } else { "w" }) + " t0, t0, t1")
            return
        }
        match (op) {
            case "==" | "!=" =>
                instruction("xor t0, t0, t1")
                instruction((if (op == "==") { "seqz" } else { "snez" }) + " t0, t0")
            case "<" | ">=" => instruction("slt t0, t0, t1")
            case ">" | "<=" => instruction("slt t0, t1, t0")
            case _ => throw IllegalArgumentException("RV64: unsupported integer op " + op)
        }
        if (op == "<=" || op == ">=") { instruction("xori t0, t0, 1") }
    }

    func floatOperation(op: String): Unit {
        let arith = match (op) {
            case "+" => "fadd.s"
            case "-" => "fsub.s"
            case "*" => "fmul.s"
            case "/" => "fdiv.s"
            case _ => ""
        }
        if (arith != "") { instruction(arith + " ft0, ft0, ft1"); return }
        match (op) {
            case "==" | "!=" => instruction("feq.s t0, ft0, ft1")
            case "<" => instruction("flt.s t0, ft0, ft1")
            case ">" => instruction("flt.s t0, ft1, ft0")
            case "<=" => instruction("fle.s t0, ft0, ft1")
            case ">=" => instruction("fle.s t0, ft1, ft0")
            case _ => throw IllegalArgumentException("RV64: unsupported float op " + op)
        }
        if (op == "!=") { instruction("xori t0, t0, 1") }
    }

    func binary(a: String, op: String, b: String, dst: RVSlot): Unit {
        if (kindOf(a) == "f32" || kindOf(b) == "f32") {
            readFloat(a,"ft0"); readFloat(b,"ft1"); floatOperation(op)
        } else {
            readInt(a,"t0"); readInt(b,"t1")
            if (dst.kind.endsWith("ptr")) {
                // The serialized pointer arithmetic is in elements, including
                // array parameters whose actual address comes from the caller.
                instruction("slli t1, t1, 2")
            }
            integerOperation(op,dst.width() == 8)
        }
    }

    func assign(dst: RVSlot, rhs: String): Unit {
        if (rhs.startsWith("*(&")) {
            let src = rvDropEnd(rhs[3..rhs.size],")")
            if (dst.kind == "f32") { readFloat(src,"ft0") } else { readInt(src,"t0") }
        } else if (rhs.startsWith("*")) {
            readInt(rhs[1..rhs.size],"t1")
            instruction(if (dst.kind == "f32") { "flw ft0, 0(t1)" } else { "lw t0, 0(t1)" })
        } else if (rhs.startsWith("(int32_t)")) {
            readFloat(rvAfter(rhs,"(int32_t)"),"ft0"); instruction("fcvt.w.s t0, ft0, rtz")
        } else if (rhs.startsWith("(float)")) {
            readInt(rvAfter(rhs,"(float)"),"t0"); instruction("fcvt.s.w ft0, t0")
        } else if (rhs.startsWith("(ptrdiff_t)")) {
            readInt(rvAfter(rhs,"(ptrdiff_t)"),"t0")
        } else if (rhs.startsWith("+(") || rhs.startsWith("-(") || rhs.startsWith("!(")) {
            let src = rvDropEnd(rhs[2..rhs.size],")")
            if (kindOf(src) == "f32") {
                readFloat(src,"ft0")
                if (rhs.startsWith("-")) { instruction("fneg.s ft0, ft0") }
                if (rhs.startsWith("!")) {
                    instruction("fmv.w.x ft1, zero"); instruction("feq.s t0, ft0, ft1")
                }
            } else {
                readInt(src,"t0")
                if (rhs.startsWith("-")) { instruction("negw t0, t0") }
                if (rhs.startsWith("!")) { instruction("seqz t0, t0") }
            }
        } else if (rhs.contains(" ")) {
            let words = rhs.split(" ",removeEmpty: true)
            if (words.size == 3 && !rhs.startsWith("fn_") && !rhs.contains(", ")) {
                let a = words[0].replace("(","").replace(")","")
                let b = words[2].replace("(","").replace(")","")
                binary(a,words[1],b,dst)
            } else {
                invoke(rhs); getResult(dst)
            }
        } else if (rhs.contains("(")) {
            invoke(rhs); getResult(dst)
        } else if (dst.kind == "f32") { readFloat(rhs,"ft0") }
        else { readInt(rhs,"t0") }
        save(dst)
    }

    func getResult(dst: RVSlot): Unit {
        instruction(if (dst.kind == "f32") { "fmv.s ft0, fa0" } else { "mv t0, a0" })
    }

    func store(lhs: String, rhs: String): Unit {
        if (lhs.startsWith("*(&")) {
            assign(slotOf(rvDropEnd(lhs[3..lhs.size],")")),rhs); return
        }
        if (lhs.startsWith("*")) {
            let ptr = lhs[1..lhs.size]
            readInt(ptr,"t1")
            if (kindOf(ptr) == "fptr") { readFloat(rhs,"ft0"); instruction("fsw ft0, 0(t1)") }
            else { readInt(rhs,"t0"); instruction("sw t0, 0(t1)") }
            return
        }
        if (lhs.contains("[")) {
            let slot = slotOf(rvBefore(lhs,"["))
            let off = Int64.parse(rvDropEnd(rvAfter(lhs,"["),"]")) * 4
            address(slot,"t1")
            if (slot.kind == "f32") { readFloat(rhs,"ft0"); memory("fsw","ft0","t1",off,"") }
            else { readInt(rhs,"t0"); memory("sw","t0","t1",off,"") }
            return
        }
        assign(slotOf(lhs),rhs)
    }

    func zeroArray(slot: RVSlot): Unit {
        address(slot,"t0")
        instruction("li t1, ${slot.count}")
        let loop = program.fresh()
        mark(loop); instruction("sw zero, 0(t0)"); instruction("addi t0, t0, 4")
        instruction("addi t1, t1, -1"); instruction("bnez t1, " + loop)
    }

    func statement(raw: String): Unit {
        if (raw == "" || raw == "{" || raw == "}") { return }
        if (raw.endsWith(": ;")) { mark(rvLabel(rvDropEnd(raw,": ;"))); return }
        let s = rvDropEnd(raw,";")
        if (s.startsWith("if (")) {
            let src = rvBefore(rvAfter(s,"if (")," != 0)")
            let yes = rvBefore(rvAfter(s,"goto "),";")
            let no = rvAfter(s,"else goto ")
            if (kindOf(src) == "f32") {
                readFloat(src,"ft0"); instruction("fmv.w.x ft1, zero"); instruction("feq.s t0, ft0, ft1")
                instruction("beqz t0, " + rvLabel(yes))
            } else { readInt(src,"t0"); instruction("bnez t0, " + rvLabel(yes)) }
            instruction("j " + rvLabel(no)); return
        }
        if (s.startsWith("goto ")) { instruction("j " + rvLabel(rvAfter(s,"goto "))); return }
        if (s == "return" || s.startsWith("return ")) {
            if (s != "return") {
                let value = rvAfter(s,"return ")
                if (result == "f32") { readFloat(value,"fa0") } else { readInt(value,"a0") }
            }
            instruction("j .Lrv_return_" + name); return
        }
        if (rvDecl(s)) {
            if (!s.contains(" = ")) { return }
            let slot = slotOf(RVSlot(rvBefore(s," = ")).name)
            if (slot.array) { zeroArray(slot) }
            else { assign(slot,rvAfter(s," = ")) }
            return
        }
        if (s.contains(" = ")) { store(rvBefore(s," = "),rvAfter(s," = ")); return }
        if (s.contains("(")) { invoke(s); return }
        throw IllegalArgumentException("RV64: unsupported IR instruction " + s)
    }
}
