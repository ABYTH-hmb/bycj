import std.collection.*

func c0Node(kind: String, name: String, pos: Node, kids: Array<Node>): Node {
    let n = Node(kind,name,pos.line,pos.col)
    for (k in kids) { n.kids.add(k) }
    n
}

class C0Expr {
    let n: Node
    let typ: String
    init(n: Node, typ: String) { this.n = n; this.typ = typ }
    func requireType(expected: String): Unit {
        if (typ != expected) { c0Fail(n,"expected " + expected + ", got " + typ) }
    }
}

class C0Signature {
    let result: String
    let params = ArrayList<String>()
    init(result: String) { this.result = result }
}

func c0Type(t: Node): Node {
    c0Node("type",if (t.kind == "void") { "void" } else { "int" },t,[])
}

func c0Returns(n: Node): Bool {
    if (n.kind == "return") { return true }
    if (n.kind == "if" && n.kids.size == 3) {
        return c0Returns(n.kids[1]) && c0Returns(n.kids[2])
    }
    if (n.kind == "block") {
        for (c in n.kids) { if (c0Returns(c)) { return true } }
    }
    false
}

class C0Parser {
    let scanner: C0Scanner
    var look: Node
    let scopes = ArrayList<HashMap<String,String>>()
    let funcs = HashMap<String,C0Signature>()
    var result = ""

    init(source: String) { scanner = C0Scanner(source); look = scanner.next() }
    func take(): Node { let current = look; look = scanner.next(); current }
    func expect(kind: String): Node {
        if (look.kind != kind) { c0Fail(look,"expected " + kind + ", got " + look.kind) }
        take()
    }
    func variable(name: String): String {
        var i = scopes.size
        while (i > 0) { i--; if (scopes[i].contains(name)) { return scopes[i][name] } }
        ""
    }
    func bind(id: Node, t: String): Unit {
        if (variable(id.name) != "") { c0Fail(id,"overlapping variable scopes for " + id.name) }
        scopes[scopes.size-1][id.name] = t
    }
    func typeToken(allowVoid: Bool): Node {
        if (look.kind != "int" && look.kind != "bool" && !(allowVoid && look.kind == "void")) {
            c0Fail(look,"expected scalar C0 type")
        }
        take()
    }

    func atom(): C0Expr {
        let t = take()
        match (t.kind) {
            case "INT_CONST" => return C0Expr(leaf("int",t),"int")
            case "true" | "false" =>
                return C0Expr(c0Node("int",if (t.kind == "true") {"1"} else {"0"},t,[]),"bool")
            case "(" => let e = expr(1); expect(")"); return e
            case "!" | "-" =>
                let sub = atom()
                sub.requireType(if (t.kind == "!") { "bool" } else { "int" })
                return C0Expr(c0Node("unary",t.name,t,[sub.n]),sub.typ)
            case "IDENT" =>
                let localType = variable(t.name)
                if (look.kind != "(") {
                    if (localType == "") { c0Fail(t,"undeclared variable " + t.name) }
                    return C0Expr(c0Node("ref","c0v_"+t.name,t,[]),localType)
                }
                if (localType != "") { c0Fail(t,t.name + " is a local variable, not a function") }
                if (!funcs.contains(t.name)) { c0Fail(t,"undeclared function " + t.name) }
                let sig = funcs[t.name]; take()
                let call = c0Node("call","c0f_"+t.name,t,[])
                if (look.kind != ")") {
                    while (true) {
                        if (call.kids.size >= sig.params.size) { c0Fail(look,"too many arguments") }
                        let a = expr(1)
                        a.requireType(sig.params[call.kids.size]); call.kids.add(a.n)
                        if (look.kind != ",") { break }
                        take()
                    }
                }
                expect(")")
                if (call.kids.size != sig.params.size) { c0Fail(t,"too few arguments") }
                return C0Expr(call,sig.result)
            case _ => c0Fail(t,"expected scalar expression, got " + t.kind)
        }
    }

    func precedence(op: String): Int64 {
        match (op) {
            case "||" => 1
            case "&&" => 2
            case "==" | "!=" => 3
            case "<" | "<=" | ">" | ">=" => 4
            case "+" | "-" => 5
            case "*" => 6
            case _ => 0
        }
    }
    func expr(min: Int64): C0Expr {
        var left = atom()
        while (precedence(look.kind) >= min) {
            let op = take(); let rank = precedence(op.kind); let right = expr(rank+1)
            var typ = "bool"
            if (rank <= 2) { left.requireType("bool"); right.requireType("bool") }
            else if (rank == 3) {
                if (left.typ == "void") { c0Fail(op,"void has no equality operation") }
                right.requireType(left.typ)
            } else {
                left.requireType("int"); right.requireType("int")
                if (rank >= 5) { typ = "int" }
            }
            left = C0Expr(c0Node("binary",op.name,op,[left.n,right.n]),typ)
        }
        left
    }

    func simple(allowDecl: Bool): Node {
        if (look.kind == "int" || look.kind == "bool") {
            if (!allowDecl) { c0Fail(look,"declaration not permitted here") }
            let t = take(); let id = expect("IDENT")
            let decl = c0Node("var","c0v_"+id.name,id,[c0Type(t),c0Node("dims","",id,[])])
            if (look.kind == "=") {
                take(); let e = expr(1); e.requireType(t.kind); decl.kids.add(e.n)
            }
            bind(id,t.kind)
            return decl
        }
        let lhs = expr(1)
        if (!["=","+=","-=","*=","++","--"].contains(look.kind)) {
            return c0Node("exprstmt","",lhs.n,[lhs.n])
        }
        let op = take()
        if (lhs.n.kind != "ref") { c0Fail(lhs.n,"assignment requires a variable") }
        if (op.kind == "=") {
            let rhs = expr(1); rhs.requireType(lhs.typ)
            return c0Node("assign","",op,[lhs.n,rhs.n])
        }
        lhs.requireType("int")
        let rhs = if (op.kind == "++" || op.kind == "--") {
            c0Node("int","1",op,[])
        } else {
            let arg = expr(1); arg.requireType("int"); arg.n
        }
        let binop = match (op.kind) { case "++" | "+=" => "+"; case "--" | "-=" => "-"; case _ => "*" }
        let read = c0Node("ref",lhs.n.name,lhs.n,[])
        return c0Node("assign","",op,[lhs.n,c0Node("binary",binop,op,[read,rhs])])
    }

    func block(): Node {
        let start = expect("{")
        let body = c0Node("block","",start,[])
        scopes.add(HashMap<String,String>())
        while (look.kind != "}") { body.kids.add(stmt(true)) }
        take()
        scopes.remove(at: scopes.size-1)
        body
    }
    func stmt(allowDecl: Bool): Node {
        let t = look
        match (t.kind) {
            case "{" => return block()
            case "if" | "while" =>
                take(); expect("("); let cond = expr(1); cond.requireType("bool"); expect(")")
                let n = c0Node(t.kind,"",t,[cond.n,stmt(false)])
                if (t.kind == "if" && look.kind == "else") { take(); n.kids.add(stmt(false)) }
                return n
            case "for" =>
                take(); expect("(")
                scopes.add(HashMap<String,String>())
                let outer = c0Node("block","",t,[])
                if (look.kind != ";") { outer.kids.add(simple(true)) }
                expect(";"); let test = expr(1); test.requireType("bool"); expect(";")
                let body = c0Node("block","",t,[])
                let step = if (look.kind == ")") { c0Node("block","",t,[]) } else { simple(false) }
                expect(")")
                body.kids.add(stmt(false)); body.kids.add(step)
                outer.kids.add(c0Node("while","",t,[test.n,body]))
                scopes.remove(at: scopes.size-1)
                return outer
            case "return" =>
                take(); let node = c0Node("return","",t,[])
                if (look.kind != ";") {
                    if (result == "void") { c0Fail(t,"a void function cannot return a value") }
                    let e = expr(1); e.requireType(result); node.kids.add(e.n)
                } else if (result != "void") { c0Fail(t,"missing return value") }
                expect(";"); return node
            case _ =>
                let n = simple(allowDecl); expect(";"); return n
        }
    }

    func functionDef(): Node {
        let t = typeToken(true); let id = expect("IDENT"); expect("(")
        if (funcs.contains(id.name)) { c0Fail(id,"duplicate definition " + id.name) }
        let sig = C0Signature(t.name); funcs[id.name] = sig; result = t.name
        scopes.add(HashMap<String,String>())
        let params = c0Node("params","",id,[])
        if (look.kind != ")") {
            while (true) {
                let pt = typeToken(false); let name = expect("IDENT")
                sig.params.add(pt.kind); bind(name,pt.kind)
                params.kids.add(c0Node("param","c0v_"+name.name,name,[c0Type(pt),c0Node("dims","",name,[])]))
                if (look.kind != ",") { break }
                take()
            }
        }
        expect(")")
        let body = block()
        scopes.remove(at: scopes.size-1)
        if (t.name != "void" && !c0Returns(body)) { c0Fail(id,"not every path returns a value") }
        return c0Node("func","c0f_"+id.name,id,[c0Type(t),params,body])
    }

    func program(): Node {
        let start = look; let p = c0Node("program","",start,[])
        while (look.kind != "EOF") { p.kids.add(functionDef()) }
        if (!funcs.contains("main") || funcs["main"].result != "int" || !funcs["main"].params.isEmpty()) {
            c0Fail(start,"this program requires int main()")
        }
        // CMU C0 writes the signed result and exits successfully (reference p.25).
        let body = c0Node("block","",start,[
            c0Node("exprstmt","",start,[c0Node("call","putint",start,[c0Node("call","c0f_main",start,[])])]),
            c0Node("exprstmt","",start,[c0Node("call","putch",start,[c0Node("int","10",start,[])])]),
            c0Node("return","",start,[c0Node("int","0",start,[])])])
        p.kids.add(c0Node("func","main",start,[c0Node("type","int",start,[]),c0Node("params","",start,[]),body]))
        let warnings = uninitWarnings(p,checkProgram(p))
        if (warnings != "") {
            throw IllegalArgumentException("C0 definite initialization failed:\n" +
                                          warnings.replace("'c0v_", "'"))
        }
        return p
    }
}

func parseC0(source: String): Node { C0Parser(source).program() }
