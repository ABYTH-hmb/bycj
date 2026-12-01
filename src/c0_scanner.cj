func c0Fail(pos: Node, message: String): Nothing {
    throw IllegalArgumentException("C0 error at Line ${pos.line}: column ${pos.col}: " + message)
}

class C0Scanner {
    let cursor: FrontScanner
    init(source: String) { cursor = FrontScanner(source) }

    func trivia(): Unit {
        while (true) {
            let c = cursor.at(0)
            if (c == 32 || (c >= 9 && c <= 13)) { cursor.step(); continue }
            if (c != 47 || (cursor.at(1) != 47 && cursor.at(1) != 42)) { return }
            let pos = Node("","",cursor.line,cursor.col)
            let block = cursor.at(1) == 42
            cursor.step(); cursor.step()
            if (cursor.at(0) == 64) { c0Fail(pos,"contracts are outside the C0 scalar subset") }
            if (!block) {
                while (cursor.at(0) >= 0 && cursor.at(0) != 10 && cursor.at(0) != 13) { cursor.step() }
                continue
            }
            var depth: Int64 = 1
            while (depth > 0) {
                if (cursor.at(0) < 0) { c0Fail(pos,"unterminated nested comment") }
                if (cursor.at(0) == 47 && cursor.at(1) == 42) {
                    cursor.step(); cursor.step(); depth++
                } else if (cursor.at(0) == 42 && cursor.at(1) == 47) {
                    cursor.step(); cursor.step(); depth--
                } else { cursor.step() }
            }
        }
    }

    func next(): Node {
        trivia()
        let l = cursor.line; let c = cursor.col; let start = cursor.cursor
        let ch = cursor.at(0)
        if (ch < 0) { return Node("EOF","",l,c) }
        if (frontAlpha(ch)) {
            cursor.step()
            while (frontAlpha(cursor.at(0)) || frontDigit(cursor.at(0))) { cursor.step() }
            let word = cursor.raw(start)
            for (k in ["int","bool","void","if","else","while","for","return","true","false",
                       "string","char","struct","typedef","break","continue","assert","error",
                       "NULL","alloc","alloc_array"]) {
                if (word == k) { return Node(word,word,l,c) }
            }
            return Node("IDENT",word,l,c)
        }
        if (frontDigit(ch)) {
            var radix: Int64 = 10
            var limit: Int64 = 2147483648
            if (ch == 48 && (cursor.at(1) == 88 || cursor.at(1) == 120)) {
                cursor.step(); cursor.step(); radix = 16; limit = 4294967295
            } else if (ch == 48 && frontDigit(cursor.at(1))) {
                c0Fail(Node("","",l,c),"decimal literals cannot have leading zeros")
            }
            var count: Int64 = 0; var value: Int64 = 0
            while (cursor.at(0) >= 0 && cursor.at(0) < 128) {
                let d = escapeDigit(UInt8(cursor.at(0)))
                if (d < 0 || d >= radix) { break }
                if (value > (limit-d)/radix) { c0Fail(Node("","",l,c),"integer literal is out of range") }
                value = value*radix+d; count++; cursor.step()
            }
            if (count == 0 || frontAlpha(cursor.at(0)) || cursor.at(0) == 46) {
                c0Fail(Node("","",l,c),"malformed C0 integer literal")
            }
            return Node("INT_CONST",cursor.raw(start),l,c)
        }
        for (op in ["++","--","+=","-=","*=","<=",">=","==","!=","&&","||",
                    "(",")","{","}",",",";","+","-","*","<",">","=","!"]) {
            let b = op.toArray()
            if (Int64(b[0]) != ch || (b.size == 2 && cursor.at(1) != Int64(b[1]))) { continue }
            for (_ in 0..b.size) { cursor.step() }
            return Node(op,op,l,c)
        }
        c0Fail(Node("","",l,c),"unsupported character or operator in C0 scalar subset")
    }
}
