import std.collection.*

// SysY2026 @ has exactly the same precedence and associativity as *. Preserve
// its source position while reusing the 2022 LALR grammar. Only tokens in code
// are rewritten; the final input retains the original comment and string bytes.
func tensorPos(n: Node): String { "${n.line}:${n.col}" }
func tensorError(n: Node, reason: String): Nothing {
    throw IllegalArgumentException("Tensor error at line ${n.line}, column ${n.col}: " + reason)
}

class TensorShape {
    let base: String
    let rank: Int64
    let rows: Int64
    let cols: Int64
    init(base: String) { this.base = base; rank = 0; rows = 1; cols = 1 }
    init(base: String, rank: Int64, rows: Int64, cols: Int64) {
        this.base = base; this.rank = rank; this.rows = rows; this.cols = cols
    }
    func same(t: TensorShape): Bool {
        base == t.base && rank == t.rank && rows == t.rows && cols == t.cols
    }
}

class TensorBinding {
    let shape: TensorShape
    let arrayRank: Int64
    var extent: ?Int64 = None
    init(shape: TensorShape, arrayRank: Int64) { this.shape = shape; this.arrayRank = arrayRank }
}

class TensorMark {
    let types = HashSet<String>()
    let products = HashSet<String>()
    let names = HashSet<String>()
    var serial: Int64 = 0
    func normalize(source: String): String {
        let bytes = source.toArray()
        let scanner = FrontScanner(source.replace("@","*"))
        var expectType = false
        while (true) {
            let tok = scanner.token()
            if (expectType) {
                if (tok.kind != "int" && tok.kind != "float") { tensorError(tok,"expected int or float after tensor") }
                types.add(tensorPos(tok)); expectType = false
            }
            if (tok.kind == "EOF") { break }
            if (tok.kind == "IDENT") {
                names.add(tok.name)
                if (tok.name == "tensor") {
                    expectType = true
                    for (i in scanner.cursor-6..scanner.cursor) { bytes[i] = 32 }
                }
            }
            if (tok.kind == "*" && bytes[scanner.cursor-1] == 64) {
                products.add(tensorPos(tok)); bytes[scanner.cursor-1] = 42
            }
        }
        String.fromUtf8(bytes)
    }
    func fresh(): String {
        while (true) {
            serial++
            let candidate = "__tensor_${serial}"
            if (!names.contains(candidate)) { return candidate }
        }
        throw IllegalArgumentException("tensor identifier space exhausted")
    }
}

class TensorLowerer {
    let marks = TensorMark()
    let scopes = ArrayList<HashMap<String,TensorBinding>>()
    let returns = HashMap<String,String>()
    init() {
        scopes.add(HashMap<String,TensorBinding>())
        returns["getfloat"] = "float"
    }
    func binding(name: String): ?TensorBinding {
        var i = scopes.size
        while (i > 0) {
            i--
            if (scopes[i].contains(name)) { return scopes[i][name] }
        }
        None
    }
    func constant(n: Node): ?Int64 {
        if (n.kind == "int") { return semInt(n).i }
        if (n.kind == "ref" && n.kids.isEmpty()) {
            if (let Some(b) <- binding(n.name)) { return b.extent }
        }
        if (n.kind == "unary") {
            if (let Some(v) <- constant(n.kids[0])) {
                return if (n.name == "-") { semI32(-v) } else { v }
            }
        }
        if (n.kind == "binary" && !marks.products.contains(tensorPos(n))) {
            if (let Some(a) <- constant(n.kids[0])) {
                if (let Some(b) <- constant(n.kids[1])) {
                    match (n.name) {
                        case "+" => return semI32(a+b)
                        case "-" => return semI32(a-b)
                        case "*" => return semI32(a*b)
                        case "/" => if (b != 0) { return semI32(a/b) }
                        case "%" => if (b != 0) { return semI32(a%b) }
                        case _ => ()
                    }
                }
            }
        }
        None
    }
    func dimension(n: Node): Int64 {
        let v = constant(n) ?? tensorError(n,"extent must be a static positive integer")
        if (v <= 0) { tensorError(n,"extent must be positive") }
        v
    }
    func declaredShape(n: Node): TensorShape {
        let ty = n.kids[0]
        if (!marks.types.contains(tensorPos(ty))) { return TensorShape(ty.name) }
        if (scopes.size == 1 || n.kind != "var") { tensorError(n,"this extension accepts local, mutable tensor declarations") }
        let dims = n.kids[1].kids
        if (dims.size != 1 && dims.size != 2) { tensorError(n,"this extension supports rank one or two") }
        let rows = if (dims.size == 1) { 1 } else { dimension(dims[0]) }
        TensorShape(ty.name,dims.size,rows,dimension(dims[dims.size-1]))
    }
    // Scalar expressions follow the existing language rules. A tensor must
    // have all its indices here. Whole tensors enter only the dedicated
    // elementwise/matmul path below, never the SysY2022 array-decay path.
    func scalar(n: Node): String {
        if (marks.products.contains(tensorPos(n)) && n.kind == "binary") { tensorError(n,"@ requires a tensor result context") }
        var result = if (n.kind == "float") { "float" } else { "int" }
        if (n.kind == "call") { result = returns.get(n.name) ?? "int" }
        if (n.kind == "ref") {
            if (let Some(b) <- binding(n.name)) {
                result = b.shape.base
                if (b.shape.rank > 0 && n.kids.size != b.shape.rank) {
                    tensorError(n,"a scalar tensor access must supply every index")
                }
                if (b.shape.rank == 0 && n.kids.size < b.arrayRank) { result = "array" }
            }
        }
        for (child in n.kids) {
            let ty = scalar(child)
            if ((n.kind == "unary" || n.kind == "binary") && ty == "float") { result = "float" }
        }
        if (n.kind == "binary" && ["<",">","<=",">=","==","!="].contains(n.name) ||
            n.kind == "unary" && n.name == "!") { result = "int" }
        result
    }
    func whole(n: Node): ?TensorShape {
        if (n.kind == "ref" && n.kids.isEmpty()) {
            if (let Some(b) <- binding(n.name)) {
                if (b.shape.rank > 0) { return b.shape }
            }
        }
        None
    }
    func hasTensor(n: Node): Bool {
        if (whole(n).isSome() || (n.kind == "binary" && marks.products.contains(tensorPos(n)))) { return true }
        for (child in n.kids) { if (hasTensor(child)) { return true } }
        false
    }
    func declaration(n: Node): Node {
        let shape = declaredShape(n)
        let b = TensorBinding(shape,n.kids[1].kids.size)
        scopes[scopes.size-1][n.name] = b
        if (n.kids.size < 3) { return n }
        let initial = n.kids[2]
        if (shape.rank == 0 || initial.kind == "list") {
            scalar(initial)
            if (n.kind == "const" && shape.base == "int" && b.arrayRank == 0) { b.extent = constant(initial) }
            return n
        }
        let seq = Node("seq","",n.line,n.col)
        let plain = build(n.kind,n,[n.kids[0],n.kids[1]])
        seq.kids.add(plain)
        assignment(n,n.name,shape,initial,seq)
        seq
    }
    func assignment(site: Node, name: String, shape: TensorShape, expr: Node, seq: Node): Unit {
        let builder = TensorBuilder(this,site,seq)
        let value = builder.value(expr)
        if (!shape.same(value.shape)) { tensorError(site,"tensor assignment needs identical element type and shape") }
        builder.copy(name,value)
    }
    func local(n: Node): Node {
        if (n.kind == "var" || n.kind == "const") { return declaration(n) }
        if (n.kind == "block") {
            let block = Node("block","",n.line,n.col)
            scopes.add(HashMap<String,TensorBinding>())
            for (child in n.kids) { appendFlatten(block,local(child)) }
            scopes.remove(at:scopes.size-1)
            return block
        }
        if (n.kind == "assign") {
            if (let Some(shape) <- whole(n.kids[0])) {
                let block = Node("block","",n.line,n.col)
                assignment(n,n.kids[0].name,shape,n.kids[1],block)
                return block
            }
        }
        if (n.kind == "if" || n.kind == "while") {
            scalar(n.kids[0])
            for (i in 1..n.kids.size) { n.kids[i] = local(n.kids[i]) }
            return n
        }
        if (n.kind == "exprstmt" && n.kids.size == 1 && hasTensor(n.kids[0])) {
            let block = Node("block","",n.line,n.col)
            TensorBuilder(this,n,block).value(n.kids[0])
            return block
        }
        scalar(n)
        n
    }
    func program(source: String): Node {
        let root = parseSource(marks.normalize(source))
        let items = Node("program","",root.line,root.col)
        for (n in root.kids) {
            if (n.kind != "func") { appendFlatten(items,declaration(n)); continue }
            if (marks.types.contains(tensorPos(n.kids[0]))) { tensorError(n,"tensor function results are outside this subset") }
            returns[n.name] = n.kids[0].name
            scopes.add(HashMap<String,TensorBinding>())
            for (p in n.kids[1].kids) {
                if (marks.types.contains(tensorPos(p.kids[0]))) { tensorError(p,"tensor formal parameters are outside this subset") }
                scopes[scopes.size-1][p.name] = TensorBinding(TensorShape(p.kids[0].name),p.kids[1].kids.size)
            }
            n.kids[2] = local(n.kids[2])
            scopes.remove(at:scopes.size-1)
            items.kids.add(n)
        }
        items
    }
}

func parseTensor(source: String): Node { TensorLowerer().program(source) }
