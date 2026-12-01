class TensorValue {
    let name: String
    let shape: TensorShape
    init(name: String, shape: TensorShape) { this.name = name; this.shape = shape }
}

// Materialize expression results before copying to the destination. Thus
// A = A @ A uses the entire old A, and a broadcast call is evaluated once.
class TensorBuilder {
    let lower: TensorLowerer
    let pos: Node
    let out: Node
    init(lower: TensorLowerer, pos: Node, out: Node) { this.lower = lower; this.pos = pos; this.out = out }

    func ast(kind: String, name: String, kids: Array<Node>): Node {
        let n = Node(kind,name,pos.line,pos.col)
        for (child in kids) { n.kids.add(child) }
        n
    }
    func number(v: Int64): Node { ast("int","${v}",[]) }
    func ref(name: String): Node { ast("ref",name,[]) }
    func binary(op: String, left: Node, right: Node): Node { ast("binary",op,[left,right]) }
    func store(dest: Node, value: Node): Node { ast("assign","",[dest,value]) }
    func decl(name: String, shape: TensorShape): Node {
        let dims = ast("dims","",[])
        if (shape.rank == 2) { dims.kids.add(number(shape.rows)) }
        if (shape.rank > 0) { dims.kids.add(number(shape.cols)) }
        ast("var",name,[ast("type",shape.base,[]),dims])
    }
    func element(v: TensorValue, i: String, j: String): Node {
        let r = ref(v.name)
        if (v.shape.rank == 2) { r.kids.add(ref(i)) }
        if (v.shape.rank > 0) { r.kids.add(ref(j)) }
        r
    }
    func loop(index: String, length: Int64, body: Node): Node {
        let initVar = decl(index,TensorShape("int")); initVar.kids.add(number(0))
        let increment = store(ref(index),binary("+",ref(index),number(1)))
        let condition = binary("<",ref(index),number(length))
        let step = ast("block","",[body,increment])
        ast("block","",[initVar,ast("while","",[condition,step])])
    }
    func forCells(shape: TensorShape, i: String, j: String, body: Node): Node {
        let inner = loop(j,shape.cols,body)
        if (shape.rank == 2) { loop(i,shape.rows,inner) } else { inner }
    }
    func freshValue(shape: TensorShape): TensorValue {
        let name = lower.marks.fresh()
        out.kids.add(decl(name,shape))
        TensorValue(name,shape)
    }
    func copy(name: String, src: TensorValue): Unit {
        let i = lower.marks.fresh(); let j = lower.marks.fresh()
        let dest = TensorValue(name,src.shape)
        out.kids.add(forCells(src.shape,i,j,store(element(dest,i,j),element(src,i,j))))
    }
    func matrixProduct(n: Node, a: TensorValue, b: TensorValue): TensorValue {
        if (a.shape.rank != 2 || b.shape.rank != 2 || a.shape.cols != b.shape.rows) {
            tensorError(n,"@ requires MxN and NxP tensor shapes")
        }
        let shape = TensorShape(a.shape.base,2,a.shape.rows,b.shape.cols)
        let dest = freshValue(shape)
        let i = lower.marks.fresh(); let j = lower.marks.fresh(); let k = lower.marks.fresh()
        let sumName = lower.marks.fresh()
        let sum = decl(sumName,TensorShape(shape.base))
        sum.kids.add(if (shape.base == "float") { ast("float","0.0",[]) } else { number(0) })
        let product = binary("*",element(a,i,k),element(b,k,j))
        let collect = store(ref(sumName),binary("+",ref(sumName),product))
        let cell = ast("block","",[sum,loop(k,a.shape.cols,collect),store(element(dest,i,j),ref(sumName))])
        out.kids.add(forCells(shape,i,j,cell))
        dest
    }
    func value(n: Node): TensorValue {
        if (let Some(shape) <- lower.whole(n)) { return TensorValue(n.name,shape) }
        if (!lower.hasTensor(n)) {
            let base = lower.scalar(n)
            if (base != "int" && base != "float") { tensorError(n,"broadcast operand must be an int or float scalar") }
            let v = freshValue(TensorShape(base))
            out.kids.add(store(ref(v.name),n))
            return v
        }
        if (n.kind != "unary" && n.kind != "binary") { tensorError(n,"invalid use of a whole tensor") }
        let a = value(n.kids[0])
        let i = lower.marks.fresh(); let j = lower.marks.fresh()
        if (n.kind == "unary") {
            if (n.name != "+" && n.name != "-") { tensorError(n,"unsupported unary tensor operator") }
            let dest = freshValue(a.shape)
            let cell = ast("unary",n.name,[element(a,i,j)])
            out.kids.add(forCells(a.shape,i,j,store(element(dest,i,j),cell)))
            return dest
        }
        let b = value(n.kids[1])
        if (a.shape.base != b.shape.base) { tensorError(n,"tensor operands must have the same element type") }
        if (lower.marks.products.contains(tensorPos(n))) { return matrixProduct(n,a,b) }
        if (!["+","-","*","/","%"].contains(n.name)) { tensorError(n,"unsupported binary tensor operator") }
        if (n.name == "%" && a.shape.base != "int") { tensorError(n,"% requires int elements") }
        if (a.shape.rank > 0 && b.shape.rank > 0 && !a.shape.same(b.shape)) {
            tensorError(n,"elementwise tensor operands must have identical shapes")
        }
        let shape = if (a.shape.rank > 0) { a.shape } else { b.shape }
        let dest = freshValue(shape)
        let cell = binary(n.name,element(a,i,j),element(b,i,j))
        out.kids.add(forCells(shape,i,j,store(element(dest,i,j),cell)))
        dest
    }
}
