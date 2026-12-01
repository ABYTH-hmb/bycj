import std.collection.*
import std.convert.*

var nextFrontId: Int64 = 0

class Node {
    let id: Int64
    let kind: String
    let name: String
    let line: Int64
    let col: Int64
    let kids = ArrayList<Node>()
    init(kind: String, name: String, line: Int64, col: Int64) {
        this.kind = kind
        this.name = name
        this.line = line
        this.col = col
        this.id = nextFrontId
        nextFrontId++
    }
}

func mark(n: Node): Node { Node("pos","",n.line,n.col) }
func leaf(kind: String, source: Node): Node { Node(kind,source.name,source.line,source.col) }
func build(kind: String, source: Node, children: Array<Node>): Node {
    let n = leaf(kind,source)
    for (child in children) { n.kids.add(child) }
    n
}
func appendOne(n: Node, child: Node): Node { n.kids.add(child); n }
func appendFlatten(n: Node, child: Node): Node {
    if (child.kind == "seq") {
        for (item in child.kids) { n.kids.add(item) }
    } else { n.kids.add(child) }
    n
}
func group(kind: String, child: Node): Node {
    appendFlatten(Node(kind,"",child.line,child.col),child)
}
func groupAt(kind: String, pos: Node, seq: Node): Node {
    let out = Node(kind,"",pos.line,pos.col)
    for (child in seq.kids) { out.kids.add(child) }
    out
}
func namedGroup(kind: String, pos: Node, seq: Node): Node {
    let out = leaf(kind,pos)
    for (child in seq.kids) { out.kids.add(child) }
    out
}
func prefixDim(pos: Node, remaining: Node): Node {
    let out = Node("dims","",pos.line,pos.col)
    out.kids.add(Node("empty","",pos.line,pos.col))
    for (child in remaining.kids) { out.kids.add(child) }
    out
}
func declareAll(kind: String, ty: Node, defs: Node): Node {
    let seq = Node("seq","",ty.line,ty.col)
    for (def in defs.kids) {
        let decl = leaf(kind,def)
        decl.kids.add(leaf("type",ty))
        for (child in def.kids) { decl.kids.add(child) }
        seq.kids.add(decl)
    }
    seq
}
func frontSyntax(pos: Node, msg: String): Nothing {
    throw IllegalArgumentException("Error type B at Line ${pos.line}: column ${pos.col}: ${msg}")
}
func callNode(pos: Node, args: Node): Node {
    for (i in 0..args.kids.size) {
        if (args.kids[i].kind == "string" && (pos.name != "putf" || i != 0)) {
            frontSyntax(args.kids[i],"a format string is only allowed as the first argument of putf")
        }
    }
    namedGroup("call",pos,args)
}
func rejectLogicalNot(n: Node): Unit {
    if (n.kind == "unary" && n.name == "!") { frontSyntax(n,"logical ! requires a condition") }
    if (n.kind == "unary" || n.kind == "binary") {
        for (child in n.kids) { rejectLogicalNot(child) }
    }
}
func checkedExp(n: Node): Node { rejectLogicalNot(n); n }

func escapeDigit(c: UInt8): Int64 {
    let x = Int64(c)
    if (x >= 48 && x <= 57) { return x-48 }
    if (x >= 65 && x <= 70) { return x-55 }
    if (x >= 97 && x <= 102) { return x-87 }
    -1
}
func stringError(n: Node, msg: String): Nothing {
    throw IllegalArgumentException("Error type A at Line ${n.line}: column ${n.col}: ${msg}")
}
func frontStringBytes(n: Node): Array<UInt8> {
    let raw = n.name.toArray()
    let data = ArrayList<UInt8>()
    var i: Int64 = 1
    let end = raw.size-1
    while (i < end) {
        if (raw[i] != 92) { data.add(raw[i]); i++; continue }
        i++
        if (i >= end) { stringError(n,"incomplete format-string escape") }
        if (raw[i] == 120 || (raw[i] >= 48 && raw[i] <= 55)) {
            let hex = raw[i] == 120
            let radix: Int64 = if (hex) {16} else {8}
            if (hex) { i++ }
            var v: Int64 = 0
            var count: Int64 = 0
            while (i < end && (hex || count < 3)) {
                let d = escapeDigit(raw[i])
                if (d < 0 || d >= radix) { break }
                v = v*radix + d
                if (v > 255) { stringError(n,"format-string escape exceeds one byte") }
                count++; i++
            }
            if (count == 0) { stringError(n,"hexadecimal escape needs digits") }
            data.add(UInt8(v)); continue
        }
        let decoded: UInt8 = match (Int64(raw[i])) {
            case 34 | 39 | 63 | 92 => raw[i]
            case 97 => 7
            case 98 => 8
            case 102 => 12
            case 110 => 10
            case 114 => 13
            case 116 => 9
            case 118 => 11
            case _ => stringError(n,"unknown format-string escape")
        }
        data.add(decoded); i++
    }
    data.toArray()
}
func frontCString(n: Node): String {
    let parts = ArrayList<String>()
    parts.add("\"")
    for (byte in frontStringBytes(n)) {
        let x = Int64(byte)
        parts.add("\\" + "${x/64}${(x/8)%8}${x%8}")
    }
    parts.add("\"")
    String.join(parts.toArray(),delimiter: "")
}

func frontDigit(x: Int64): Bool { x >= 48 && x <= 57 }
func frontAlpha(x: Int64): Bool { x == 95 || (x >= 65 && x <= 90) || (x >= 97 && x <= 122) }
func numericColumn(ch: Int64): Int64 {
    if (ch == 48) { return 0 }
    if (ch >= 49 && ch <= 55) { return 1 }
    if (ch == 56 || ch == 57) { return 2 }
    if (ch == 120 || ch == 88) { return 3 }
    if (ch == 101 || ch == 69) { return 5 }
    if ((ch >= 97 && ch <= 102) || (ch >= 65 && ch <= 70)) { return 4 }
    if (ch == 112 || ch == 80) { return 6 }
    if (ch == 46) { return 7 }
    if (ch == 43 || ch == 45) { return 8 }
    -1
}

foreign func strtof(s: CString, end: CPointer<CString>): Float32

func fitsLiteral(spelling: String, isFloat: Bool): Bool {
    if (isFloat) {
        unsafe {
            let c = LibC.mallocCString(spelling)
            let value = strtof(c, CPointer<CString>())
            LibC.free(c)
            return value <= Float32.Max
        }
    }
    let digits = spelling.toArray()
    let hex = spelling.startsWith("0x") || spelling.startsWith("0X")
    var i: Int64 = if (hex) { 2 } else { 0 }
    let radix: Int64 = if (hex) { 16 } else if (digits[0] == 48) { 8 } else { 10 }
    var value: Int64 = 0
    while (i < digits.size) {
        let c = Int64(digits[i])
        let d = if (c <= 57) { c-48 } else if (c >= 97) { c-87 } else { c-55 }
        value = value*radix+d
        if (value > 4294967295) { return false }
        i++
    }
    true
}

class FrontScanner {
    let bytes: Array<UInt8>
    var cursor: Int64 = 0
    var line: Int64 = 1
    var col: Int64 = 1
    init(source: String) { bytes = source.toArray() }
    func at(offset: Int64): Int64 {
        if (cursor+offset < bytes.size) { Int64(bytes[cursor+offset]) } else { -1 }
    }
    func step(): Unit {
        let ch = at(0)
        cursor++
        if (ch == 13) {
            if (at(0) == 10) { cursor++ }
            line++; col = 1
        } else if (ch == 10) { line++; col = 1 }
        else if (ch < 128 || ch >= 192) { col++ }
    }
    func raw(start: Int64): String { String.fromUtf8(bytes[start..cursor]) }
    func fail(l: Int64, c: Int64, msg: String): Nothing {
        throw IllegalArgumentException("Error type A at Line ${l}: column ${c}: ${msg}")
    }
    func trivia(): Unit {
        while (true) {
            let ch = at(0)
            if (ch == 32 || (ch >= 9 && ch <= 13)) { step(); continue }
            if (ch == 47 && at(1) == 47) {
                while (at(0) >= 0 && at(0) != 10 && at(0) != 13) { step() }
                continue
            }
            if (ch == 47 && at(1) == 42) {
                let l = line; let c = col
                step(); step()
                while (!(at(0) == 42 && at(1) == 47)) {
                    if (at(0) < 0) { fail(l,c,"unterminated block comment") }
                    step()
                }
                step(); step(); continue
            }
            break
        }
    }
    func number(start: Int64, l: Int64, c: Int64): Node {
        var state: Int64 = 0
        while (true) {
            let column = numericColumn(at(0))
            if (column < 0) { break }
            let next = frontNumericEdges[state][column]
            if (next < 0) { break }
            step()
            state = next
        }
        let spelling = raw(start)
        let kind = frontNumericKind[state]
        if (kind == "-" || frontAlpha(at(0)) || at(0) == 46) {
            fail(l,c,"malformed numeric literal starting '${spelling}'")
        }
        if (!fitsLiteral(spelling,kind == "FLOAT_CONST")) { fail(l,c,"numeric literal out of 32-bit range") }
        Node(kind,spelling,l,c)
    }
    func token(): Node {
        trivia()
        let l = line; let c = col; let start = cursor; let ch = at(0)
        if (ch < 0) { return Node("EOF","",l,c) }
        if (frontAlpha(ch)) {
            step()
            while (frontAlpha(at(0)) || frontDigit(at(0))) { step() }
            let word = raw(start)
            for (key in frontKeywords) {
                if (word == key) { return Node(key,word,l,c) }
            }
            return Node("IDENT",word,l,c)
        }
        if (frontDigit(ch) || (ch == 46 && frontDigit(at(1)))) { return number(start,l,c) }
        if (ch == 34) {
            step()
            while (at(0) != 34) {
                if (at(0) < 0 || at(0) == 10 || at(0) == 13) { fail(l,c,"unterminated string") }
                if (at(0) == 92) {
                    step()
                    if (at(0) < 0 || at(0) == 10 || at(0) == 13) { fail(l,c,"unterminated string escape") }
                }
                step()
            }
            step()
            let tok = Node("STRING",raw(start),l,c)
            frontStringBytes(tok)
            return tok
        }
        if (ch < 32 || ch >= 127) {
            step()
            while (at(0) >= 128 && at(0) < 192) { step() }
            fail(l,c,"invalid source character")
        }
        for (op in frontOperators) {
            let chars = op.toArray()
            var matched = true
            for (i in 0..chars.size) { if (Int64(chars[i]) != at(i)) { matched = false; break } }
            if (matched) {
                for (_ in 0..chars.size) { step() }
                return Node(op,op,l,c)
            }
        }
        step()
        fail(l,c,"unrecognized character '${raw(start)}'")
    }
}

func tokenDump(source: String): String {
    let scanner = FrontScanner(source)
    let parts = ArrayList<String>()
    while (true) {
        let token = scanner.token()
        parts.add("${token.line}:${token.col} ${token.kind} ${token.name}\n")
        if (token.kind == "EOF") { break }
    }
    String.join(parts.toArray(), delimiter: "")
}

class FrontTables {
    let symbols = HashMap<String,Int64>()
    let actions = ArrayList<Array<Int64>>()
    init() {
        for (i in 0..frontSymbols.size) { symbols[frontSymbols[i]] = i }
        for (s in frontRows) {
            let row = Array<Int64>(frontSymbols.size,repeat: 0)
            let fields = s.split(" ",removeEmpty: true)
            var j: Int64 = 0
            while (j < fields.size) {
                row[Int64.parse(fields[j])] = Int64.parse(fields[j+1]); j += 2
            }
            actions.add(row)
        }
    }
}
let frontTables = FrontTables()

func parseSource(source: String): Node {
    parseFront(source, ArrayList<String>(), false)
}
func parseFront(source: String, issues: ArrayList<String>, recover: Bool): Node {
    let states = ArrayList<Int64>()
    let values = ArrayList<Node>()
    states.add(0)
    let lexer = FrontScanner(source)
    var look = frontRead(lexer,issues,recover)
    while (true) {
        let row = frontTables.actions[states[states.size-1]]
        let action = row[frontTables.symbols[look.kind]]
        if (action == 999999) { return values[0] }
        try {
            if (action > 0) {
                states.add(action-1); values.add(look); look = frontRead(lexer,issues,recover)
            } else if (action < 0) {
                let prod = -action
                let width = frontWidths[prod]
                let children = Array<Node>(width,{i => values[values.size-width+i]})
                let result = frontReduce(prod,children,look)
                for (_ in 0..width) {
                    states.remove(at: states.size-1)
                    values.remove(at: values.size-1)
                }
                values.add(result)
                let next = frontTables.actions[states[states.size-1]][frontLhs[prod]]
                states.add(next-1)
            } else {
                let expected = ArrayList<String>()
                for (i in 0..frontSymbols.size) {
                    if (frontSymbols[i] == "@start") { break }
                    if (row[i] != 0) { expected.add(frontSymbols[i]) }
                }
                let options = String.join(expected.toArray(), delimiter: " ")
                frontSyntax(look,"unexpected '${look.kind}', expected one of [${options}]")
            }
        } catch (e: IllegalArgumentException) {
            if (!recover) { throw e }
            issues.add(e.message)
            while (look.kind != ";" && look.kind != "}" && look.kind != "EOF") {
                look = frontRead(lexer,issues,true)
            }
            if (look.kind == "EOF") { return Node("invalid","",look.line,look.col) }
            if (!rewindToBlock(states,values)) { look = frontRead(lexer,issues,true) }
        }
    }
    throw IllegalArgumentException("unreachable parser state")
}
func treeLines(n: Node, prefix: String, lines: ArrayList<String>): Unit {
    lines.add("${prefix}${n.kind} ${n.name} @${n.line}:${n.col}\n")
    for (child in n.kids) { treeLines(child,prefix+"  ",lines) }
}
func treeDump(n: Node): String {
    let lines = ArrayList<String>()
    treeLines(n,"",lines)
    String.join(lines.toArray(), delimiter: "")
}
