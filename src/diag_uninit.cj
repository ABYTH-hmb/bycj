import std.collection.*

// A declaration id denotes a scalar or every cell of an initialized array.
// "id:offset" denotes just one row-major element of a local array.
class InitPath {
    let known = HashSet<String>()
    var reachable = true

    func copyPath(): InitPath {
        let other = InitPath()
        other.reachable = reachable
        for (k in known) { other.known.add(k) }
        other
    }
    func contains(k: String): Bool {
        known.contains(k) || known.contains(k.split(":")[0])
    }
    func forget(id: String): Unit {
        let remove = ArrayList<String>()
        for (k in known) {
            if (k == id || k.startsWith(id+":")) { remove.add(k) }
        }
        for (k in remove) { known.remove(k) }
    }
}

func initJoin(a: InitPath, b: InitPath): InitPath {
    if (!a.reachable) { return b.copyPath() }
    if (!b.reachable) { return a.copyPath() }
    let both = InitPath()
    for (k in a.known) { if (b.contains(k)) { both.known.add(k) } }
    for (k in b.known) { if (a.contains(k)) { both.known.add(k) } }
    both
}

class InitAnalysis {
    let info: SemInfo
    let warnings = ArrayList<String>()
    let loopBreaks = ArrayList<ArrayList<InitPath>>()
    init(info: SemInfo) { this.info = info }

    // Only static facts are used to rule out a control-flow edge.
    func truth(n: Node): Int64 {
        if (info.values.contains(n.id)) { return if (info.constant(n).truth()) {1} else {0} }
        if (n.kind == "ref" && n.kids.isEmpty()) {
            let s = info.symbolOf(n)
            if (s.isConst && s.typ.scalar() && s.constReady) {
                return if (s.cells.contains(0) && s.cells[0].truth()) {1} else {0}
            }
        }
        if (n.kind == "unary" && n.name == "!") {
            let v = truth(n.kids[0])
            if (v >= 0) { return 1-v }
        }
        if (n.kind == "binary" && (n.name == "&&" || n.name == "||")) {
            let a = truth(n.kids[0]); let b = truth(n.kids[1])
            if (n.name == "&&") {
                if (a == 0 || b == 0) { return 0 }
                if (a == 1 && b == 1) { return 1 }
            } else {
                if (a == 1 || b == 1) { return 1 }
                if (a == 0 && b == 0) { return 0 }
            }
        }
        -1
    }

    func element(n: Node, s: SSymbol): String {
        let id = "${s.id}"
        if (s.typ.scalar()) { return id }
        if (n.kids.size != s.typ.dims.size) { return "" }
        var offset: Int64 = 0
        for (i in 0..n.kids.size) {
            let sub = n.kids[i]
            var k: Int64 = -1
            if (info.values.contains(sub.id)) { k = info.constant(sub).i }
            else if (sub.kind == "ref" && sub.kids.isEmpty()) {
                let bound = info.symbolOf(sub)
                if (bound.isConst && bound.constReady && bound.typ.scalar()) {
                    k = if (bound.cells.contains(0)) { bound.cells[0].i } else { 0 }
                }
            }
            if (k < 0 || k >= s.typ.dims[i]) { return "" }
            offset = offset*s.typ.dims[i]+k
        }
        id + ":" + "${offset}"
    }

    func readExpr(n: Node, state: InitPath): Unit {
        if (n.kind == "ref") {
            for (sub in n.kids) { readExpr(sub,state) }
            let s = info.symbolOf(n)
            if (s.isGlobal || !info.typeOf(n).scalar() || state.known.contains("${s.id}")) { return }
            let key = element(n,s)
            if (key == "" || !state.contains(key)) {
                let label = if (s.typ.scalar()) { n.name } else { n.name+"[...]" }
                warnings.add("Warning at Line ${n.line}: column ${n.col}: '${label}' may be uninitialized (declaration #${s.id})")
            }
            return
        }
        if (n.kind == "binary" && (n.name == "&&" || n.name == "||")) {
            readExpr(n.kids[0],state)
            let v = truth(n.kids[0])
            if ((v == 0 && n.name == "&&") || (v == 1 && n.name == "||")) { return }
            readExpr(n.kids[1],state)
            return
        }
        for (c in n.kids) { readExpr(c,state) }
    }

    func store(n: Node, state: InitPath): Unit {
        let s = info.symbolOf(n)
        if (s.isGlobal) { return }
        let key = element(n,s)
        if (key == "") { return }
        state.known.add(key)
        if (!s.typ.scalar() && !state.known.contains("${s.id}")) {
            var total: Int64 = 1
            for (d in s.typ.dims) { total *= d }
            var set: Int64 = 0
            for (k in state.known) { if (k.startsWith("${s.id}:")) { set++ } }
            if (set == total) { state.known.add("${s.id}") }
        }
    }

    func visit(n: Node, state: InitPath): InitPath {
        if (!state.reachable) { return state }
        match (n.kind) {
            case "block" =>
                var next = state
                for (c in n.kids) { next = visit(c,next) }
                return next
            case "var" | "const" =>
                let id = "${info.symbolOf(n).id}"
                state.forget(id)
                if (n.kids.size == 3) {
                    for (slot in info.initializers(n)) {
                        readExpr(slot.expr,state)
                        state.known.add(id + ":" + "${slot.index}")
                    }
                    state.known.add(id)
                }
            case "assign" =>
                let dest = n.kids[0]
                for (sub in dest.kids) { readExpr(sub,state) }
                readExpr(n.kids[1],state)
                store(dest,state)
            case "if" =>
                let cond = n.kids[0]
                readExpr(cond,state)
                let value = truth(cond)
                if (value == 1) { return visit(n.kids[1],state) }
                let other = state.copyPath()
                if (value == 0) {
                    return if (n.kids.size == 3) { visit(n.kids[2],other) } else { other }
                }
                let yes = visit(n.kids[1],state)
                let no = if (n.kids.size == 3) { visit(n.kids[2],other) } else { other }
                return initJoin(yes,no)
            case "while" =>
                let cond = n.kids[0]
                readExpr(cond,state)
                let value = truth(cond)
                if (value == 0) { return state }
                let exits = ArrayList<InitPath>()
                loopBreaks.add(exits)
                visit(n.kids[1],state.copyPath())
                loopBreaks.remove(at: loopBreaks.size-1)
                // Outer locals only gain initialization. A possible first
                // iteration has the weakest entry facts of every iteration.
                state.reachable = value != 1
                var after = state
                for (edge in exits) { after = initJoin(after,edge) }
                return after
            case "break" =>
                loopBreaks[loopBreaks.size-1].add(state.copyPath())
                state.reachable = false
            case "continue" => state.reachable = false
            case "return" =>
                for (c in n.kids) { readExpr(c,state) }
                state.reachable = false
            case "exprstmt" => for (c in n.kids) { readExpr(c,state) }
            case _ => ()
        }
        state
    }

    func run(root: Node): String {
        for (decl in root.kids) {
            if (decl.kind != "func") { continue }
            let entry = InitPath()
            for (p in decl.kids[1].kids) { entry.known.add("${info.symbolOf(p).id}") }
            visit(decl.kids[2],entry)
        }
        if (warnings.isEmpty()) { return "" }
        String.join(warnings.toArray(), delimiter: "\n") + "\n"
    }
}

func uninitWarnings(root: Node, info: SemInfo): String {
    InitAnalysis(info).run(root)
}
