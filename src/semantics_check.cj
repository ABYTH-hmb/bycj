import std.collection.*

class SysYSemantics {
    let info = SemInfo()
    let scopes = ArrayList<HashMap<String,SSymbol>>()
    var currentReturn = "void"
    var loops: Int64 = 0

    init() {
        scopes.add(HashMap<String,SSymbol>())
        builtin("getint","int",[]); builtin("getch","int",[]); builtin("getfloat","float",[])
        builtin("getarray","int",["int[]"]); builtin("getfarray","int",["float[]"])
        builtin("putint","void",["int"]); builtin("putch","void",["int"])
        builtin("putfloat","void",["float"]); builtin("putarray","void",["int","int[]"])
        builtin("putfarray","void",["int","float[]"]); builtin("putf","void",["string"])
        builtin("starttime","void",[]); builtin("stoptime","void",[])
    }

    func builtin(name: String, base: String, args: Array<String>): Unit {
        let sym = SSymbol(info.declarations.size,name,SType(base),false,true,true)
        for (arg in args) {
            if (arg == "int[]" || arg == "float[]") {
                let t = SType(if (arg == "int[]") { "int" } else { "float" })
                t.dims.add(-1); sym.params.add(t)
            } else { sym.params.add(SType(arg)) }
        }
        scopes[0][name] = sym; info.declarations.add(sym)
    }

    func lookup(n: Node, missing: Int64): SSymbol {
        var i = scopes.size
        while (i > 0) {
            i--
            if (scopes[i].contains(n.name)) { return scopes[i][n.name] }
        }
        semError(n,missing,"undefined name '" + n.name + "'")
    }

    func declare(n: Node, typ: SType, fun: Bool): SSymbol {
        let scope = scopes[scopes.size-1]
        if (scope.contains(n.name)) {
            semError(n,if (fun) {4} else {2}, "duplicate declaration of '" + n.name + "'")
        }
        let sym = SSymbol(info.declarations.size,n.name,typ,n.kind == "const",scopes.size == 1,fun)
        scope[n.name] = sym; info.symbols[n.id] = sym; info.types[n.id] = typ
        info.declarations.add(sym)
        sym
    }

    func expression(n: Node): SType {
        let t = expressionType(n)
        info.types[n.id] = t
        t
    }

    func expressionType(n: Node): SType {
        match (n.kind) {
            case "int" => info.values[n.id] = semInt(n); SType("int")
            case "float" => info.values[n.id] = semFloat(n); SType("float")
            case "string" => SType("string")
            case "ref" =>
                let s = lookup(n,1)
                if (s.isFunc) { semError(n,6,"function name requires a call: " + n.name) }
                info.symbols[n.id] = s
                info.uses.add(n)
                if (n.kids.size > s.typ.dims.size) { semError(n,8,"too many subscripts for " + n.name) }
                for (i in n.kids) {
                    let t = expression(i)
                    if (!t.scalar() || t.base != "int") { semError(i,7,"array subscript must be an integer") }
                }
                let r = SType(s.typ.base)
                for (i in n.kids.size..s.typ.dims.size) { r.dims.add(s.typ.dims[i]) }
                r
            case "call" => callType(n)
            case "unary" =>
                let t = expression(n.kids[0])
                if (!t.scalar()) { semError(n,11,"unary operand must be numeric") }
                if (n.name == "!") { SType("int") } else { t }
            case "binary" =>
                let l = expression(n.kids[0]); let r = expression(n.kids[1])
                if (!l.scalar() || !r.scalar()) { semError(n,11,"binary operands must be numeric") }
                if (n.name == "%" && (l.base != "int" || r.base != "int")) {
                    semError(n,11,"remainder requires two integer operands")
                }
                if (n.name == "+" || n.name == "-" || n.name == "*" || n.name == "/" || n.name == "%") {
                    SType(if (l.base == "float" || r.base == "float") {"float"} else {"int"})
                } else { SType("int") }
            case _ => semError(n,11,"unexpected expression: " + n.kind)
        }
    }

    func callType(n: Node): SType {
        let s = lookup(n,3)
        if (!s.isFunc) { semError(n,5,"object is not callable: " + n.name) }
        info.symbols[n.id] = s
        info.uses.add(n)
        let variadic = n.name == "putf"
        if (n.kids.size < s.params.size || (!variadic && n.kids.size != s.params.size)) {
            semError(n,9,"argument count mismatch for " + n.name)
        }
        for (i in 0..n.kids.size) {
            let a = n.kids[i]; let actual = expression(a)
            if (i >= s.params.size) {
                if (!actual.scalar()) { semError(a,9,"putf variadic argument must be numeric") }
                continue
            }
            let formal = s.params[i]
            if (formal.base != actual.base || formal.dims.size != actual.dims.size) {
                semError(a,9,"argument type " + actual.show() + " does not match " + formal.show())
            }
            for (j in 1..formal.dims.size) {
                if (formal.dims[j] != actual.dims[j]) { semError(a,9,"array parameter dimensions differ") }
            }
        }
        if (variadic) { checkFormat(n) }
        s.typ
    }

    func checkFormat(n: Node): Unit {
        let fmt = n.kids[0]; let bytes = frontStringBytes(fmt)
        var arg: Int64 = 1; var pos: Int64 = 0
        while (pos < bytes.size && bytes[pos] != 0) {
            if (bytes[pos] != 37) { pos++; continue }
            pos++
            if (pos >= bytes.size || bytes[pos] == 0) { semError(fmt,9,"incomplete putf conversion") }
            let code = bytes[pos]
            if (code != 100 && code != 99 && code != 102) {
                semError(fmt,9,"unsupported putf conversion; expected %d, %c or %f")
            }
            if (arg >= n.kids.size) { semError(n,9,"not enough arguments for putf format") }
            let expected = if (code == 102) { "float" } else { "int" }
            if (info.typeOf(n.kids[arg]).base != expected) {
                semError(n.kids[arg],9,"putf conversion requires " + expected)
            }
            arg++; pos++
        }
        if (arg != n.kids.size) { semError(n,9,"unused argument in putf call") }
    }

    func evaluate(n: Node): SValue {
        if (info.values.contains(n.id)) { return info.values[n.id] }
        let v = evaluateInner(n)
        info.values[n.id] = v
        v
    }

    func evaluateInner(n: Node): SValue {
        match (n.kind) {
            case "ref" =>
                let s = info.symbolOf(n)
                if (!s.isConst || !s.constReady || n.kids.size != s.typ.dims.size) {
                    semError(n,13,"a constant scalar value is required: " + n.name)
                }
                var index: Int64 = 0
                for (j in 0..n.kids.size) {
                    let k = evaluate(n.kids[j]).i
                    if (k < 0 || k >= s.typ.dims[j]) { semError(n,13,"constant array index outside its extent") }
                    index = index*s.typ.dims[j]+k
                }
                if (s.cells.contains(index)) { s.cells[index] }
                else if (s.typ.base == "float") { SValue(0.0f32) } else { SValue(0i64) }
            case "binary" =>
                let l = evaluate(n.kids[0])
                if (n.name == "&&" && !l.truth()) { return semBool(false) }
                if (n.name == "||" && l.truth()) { return semBool(true) }
                semBinary(n,l,evaluate(n.kids[1]))
            case "unary" =>
                let a = evaluate(n.kids[0])
                if (n.name == "!") { semBool(!a.truth()) } else if (n.name == "+") { a }
                else if (a.base == "float") { SValue(-a.f) } else { SValue(semI32(-a.i)) }
            case _ => semError(n,13,"expected a compile-time constant")
        }
    }

    func declType(n: Node): SType {
        let t = SType(n.kids[0].name)
        for (d in n.kids[1].kids) {
            if (d.kind == "empty" && n.kind == "param" && t.dims.isEmpty()) { t.dims.add(-1); continue }
            let dt = expression(d)
            if (!dt.scalar() || dt.base != "int") { semError(d,13,"array extent must be an integer constant") }
            let k = evaluate(d).i
            if (k < 0) { semError(d,13,"negative array extent") }
            t.dims.add(k)
        }
        // Check suffix products as well as the whole object: they are address strides.
        var i = t.dims.size; var stride: Int64 = 1
        while (i > 0) {
            i--; let k = t.dims[i]
            if (k < 0) { continue }
            if (k > 0 && stride > (Int64.Max/4)/k) { semError(n,13,"array byte stride is too large") }
            stride *= k
        }
        t
    }

    func variable(n: Node): Unit {
        let t = declType(n)
        let s = declare(n,t,false)
        let slots = ArrayList<SInit>()
        info.initLists[n.id] = slots
        if (n.kids.size < 3) {
            if (s.isConst) { semError(n,13,"constant requires an initializer") }
            return
        }
        let shape = Array<Int64>(t.dims.size+1,repeat:1)
        var j = t.dims.size
        while (j > 0) { j--; shape[j] = shape[j+1]*t.dims[j] }
        initObject(n.kids[2],s,slots,shape,0,0)
        s.constReady = s.isConst
    }

    func initObject(n: Node,s: SSymbol,slots: ArrayList<SInit>,shape: Array<Int64>,level: Int64,start: Int64): Unit {
        let rank = s.typ.dims.size
        if (n.kind != "list") {
            if (level < rank) { semError(n,12,"an array initializer requires braces") }
            let it = expression(n)
            if (!it.scalar()) { semError(n,12,"initializer must be a scalar numeric value") }
            if (rank > 0 && s.typ.base == "int" && it.base == "float") {
                semError(n,12,"float element in int array initializer")
            }
            if (s.isGlobal || s.isConst) {
                let raw = evaluate(n); let converted = semConvert(n,raw,s.typ.base)
                if (s.isConst) { s.cells[start] = converted }
            }
            slots.add(SInit(start,n))
            return
        }
        let width = shape[level]
        if (width == 0) {
            if (n.kids.size > s.typ.dims[level]) { semError(n,13,"too many subarrays in zero-size initializer") }
            for (item in n.kids) {
                if (item.kind != "list") { semError(item,13,"zero-size subarray cannot contain a scalar") }
                initObject(item,s,slots,shape,level+1,start)
            }
            return
        }
        var used: Int64 = 0
        for (item in n.kids) {
            if (used >= width) { semError(item,13,"too many elements in initializer") }
            var inner = rank
            if (item.kind == "list" && level < rank) {
                inner = level + 1
                while (inner < rank && used % shape[inner] != 0) { inner++ }
            }
            initObject(item,s,slots,shape,inner,start+used)
            used += shape[inner]
        }
    }

    func stmt(n: Node): Unit {
        match (n.kind) {
            case "var" | "const" => variable(n)
            case "block" =>
                scopes.add(HashMap<String,SSymbol>())
                for (c in n.kids) { stmt(c) }
                scopes.remove(at:scopes.size-1)
            case "if" | "while" =>
                if (!expression(n.kids[0]).scalar()) { semError(n,11,"condition requires a numeric scalar") }
                if (n.kind == "while") { loops++ }
                stmt(n.kids[1])
                if (n.kids.size > 2) { stmt(n.kids[2]) }
                if (n.kind == "while") { loops-- }
            case "break" | "continue" =>
                if (loops == 0) { semError(n,13,n.kind + " outside loop") }
            case "return" =>
                if ((currentReturn == "void") != n.kids.isEmpty()) { semError(n,10,"return value does not match function result") }
                if (!n.kids.isEmpty() && !expression(n.kids[0]).scalar()) { semError(n,10,"return requires a scalar value") }
            case "assign" =>
                let l = n.kids[0]
                if (l.kind != "ref") { semError(l,12,"left operand is not an assignable object") }
                let t = expression(l)
                if (!t.scalar()) { semError(l,12,"cannot assign a whole array") }
                if (info.symbolOf(l).isConst) { semError(l,13,"cannot modify const object " + l.name) }
                if (!expression(n.kids[1]).scalar()) { semError(n,12,"assignment requires a scalar value") }
            case "exprstmt" =>
                if (!n.kids.isEmpty()) { expression(n.kids[0]); () }
            case _ => semError(n,13,"unexpected statement: " + n.kind)
        }
    }

    func functionDecl(n: Node): Unit {
        let fnSym = declare(n,SType(n.kids[0].name),true)
        currentReturn = fnSym.typ.base
        scopes.add(HashMap<String,SSymbol>())
        for (p in n.kids[1].kids) {
            let t = declType(p)
            declare(p,t,false)
            fnSym.params.add(t)
        }
        for (item in n.kids[2].kids) { stmt(item) }
        scopes.remove(at:scopes.size-1)
    }

    func analyze(root: Node): SemInfo {
        for (n in root.kids) {
            if (n.kind == "func") { functionDecl(n) } else { variable(n) }
        }
        if (!scopes[0].contains("main") || !scopes[0]["main"].isFunc) {
            semError(root,13,"complete SysY program requires int main()")
        }
        let entry = scopes[0]["main"]
        if (entry.typ.base != "int" || !entry.params.isEmpty()) {
            for (n in root.kids) {
                if (n.name == "main") { semError(n,13,"entry function must have signature int main()") }
            }
        }
        info
    }
}

func checkProgram(root: Node): SemInfo { SysYSemantics().analyze(root) }
