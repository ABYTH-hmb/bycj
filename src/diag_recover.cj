import std.collection.*

func frontRead(lexer: FrontScanner, issues: ArrayList<String>, recover: Bool): Node {
    if (!recover) { return lexer.token() }
    while (true) {
        try {
            return lexer.token()
        } catch (e: IllegalArgumentException) {
            issues.add(e.message)
        }
    }
    throw IllegalArgumentException("unreachable scanner state")
}

// At a block boundary a semicolon can shift as an empty statement, and a
// closing brace can end the block. Outside a block the caller consumes the
// delimiter and restarts at the next external declaration.
func rewindToBlock(states: ArrayList<Int64>, values: ArrayList<Node>): Bool {
    while (states.size > 1) {
        let row = frontTables.actions[states[states.size-1]]
        if (row[frontTables.symbols["BlockItems"]] > 0 ||
            (row[frontTables.symbols["Stmt"]] > 0 && row[frontTables.symbols["Decl"]] > 0)) {
            return true
        }
        states.remove(at: states.size-1)
        values.remove(at: values.size-1)
    }
    false
}

func diagnostics(source: String): String {
    let issues = ArrayList<String>()
    parseFront(source,issues,true)
    if (issues.isEmpty()) { return "" }
    String.join(issues.toArray(), delimiter: "\n") + "\n"
}
