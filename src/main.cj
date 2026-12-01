import std.fs.*
import std.env.*

main(args: Array<String>): Int64 {
    let modes = ["tokens","ast","check","ir","ir-prop","ir-fold","ir-dce","ir-opt",
        "asm","asm-prop","asm-fold","asm-dce","asm-tac-opt","asm-color","asm-opt",
        "reg-trace","diagnose","lint","c0-ast","c0-ir","c0-asm","c0-asm-opt",
        "tensor-ast","tensor-ir","tensor-asm","tensor-asm-opt"]
    if (args.size != 2 || !modes.contains(args[0])) {
        getStdErr().write(("usage: sysyc " + String.join(modes, delimiter: "|") + " FILE.sy\n").toArray())
        return 2
    }
    try {
        let source = String.fromUtf8(File.readFrom(args[1]))
        var mode = args[0]
        if (mode == "tokens") { print(tokenDump(source)); return 0 }
        if (mode == "diagnose") {
            let errors = diagnostics(source)
            if (!errors.isEmpty()) { getStdErr().write(errors.toArray()); return 1 }
            return 0
        }
        let root = if (mode.startsWith("c0-")) {
            mode = mode[3..mode.size]
            parseC0(source)
        } else if (mode.startsWith("tensor-")) {
            mode = mode[7..mode.size]
            parseTensor(source)
        } else { parseSource(source) }
        if (mode == "ast") { print(treeDump(root)); return 0 }
        let info = checkProgram(root)
        if (mode == "check") { print(info.dump()); return 0 }
        if (mode == "lint") {
            let warnings = uninitWarnings(root, info)
            if (!warnings.isEmpty()) { getStdErr().write(warnings.toArray()); return 1 }
            return 0
        }
        let pass = match (mode) {
            case "ir-prop" | "asm-prop" => "prop"
            case "ir-fold" | "asm-fold" => "fold"
            case "ir-dce" | "asm-dce" => "dce"
            case "ir-opt" | "asm-opt" | "asm-tac-opt" => "all"
            case _ => "none"
        }
        let ir = rvOptimize(emitIR(root, info), pass)
        if (mode.startsWith("ir")) { print(ir); return 0 }
        let assembly = rvAssembly(ir)
        if (mode == "reg-trace") { print(rvColorTrace(assembly)) }
        else if (mode == "asm-opt" || mode == "asm-color") { print(rvColor(assembly)) }
        else { print(assembly) }
        return 0
    } catch (e: Exception) {
        getStdErr().write((e.message + "\n").toArray())
        return 1
    }
}
