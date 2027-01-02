import Testing
@testable import SomeViewLogic

@Suite("Changed lines of code")
struct CodeDiffTests {
    private let stack = """
    VStack(alignment: .center, spacing: 12) {
        Block("1")
        Block("2")
    }
    """

    @Test("The same code has no changes")
    func same() {
        #expect(CodeDiff.changedLines(from: stack, to: stack).isEmpty)
    }

    @Test("A different value changes only its own line")
    func oneValue() {
        let new = stack.replacingOccurrences(of: "12", with: "8")
        #expect(CodeDiff.changedLines(from: stack, to: new) == [0])
    }

    @Test("Lines after an added one haven't changed")
    func addedLine() {
        let new = stack.replacingOccurrences(of: "    Block(\"2\")", with: "    Spacer()\n    Block(\"2\")")
        #expect(CodeDiff.changedLines(from: stack, to: new) == [2])
        #expect(CodeDiff.changedLines(from: stack, to: stack + "\n.padding()\n.disabled(true)") == [4, 5])
    }

    @Test("A removed line marks nothing, unless another line changed with it")
    func removedLine() {
        #expect(CodeDiff.changedLines(from: stack + "\n.disabled(true)", to: stack).isEmpty)
        let new = "HStack {\n    Block(\"1\")\n}"
        #expect(CodeDiff.changedLines(from: stack, to: new) == [0])
    }

    @Test("Swapping two lines marks one of them, because the other stayed in place")
    func swappedLines() {
        let old = "Text(\"Hello\")\n    .padding(20)\n    .background(.blue)"
        let new = "Text(\"Hello\")\n    .background(.blue)\n    .padding(20)"
        #expect(CodeDiff.changedLines(from: old, to: new).count == 1)
    }

    @Test("Code with nothing in common has changed on every line")
    func everythingNew() {
        #expect(CodeDiff.changedLines(from: stack, to: "Text(\"1\")\nText(\"2\")") == [0, 1])
    }

    @Test("A different indentation counts as a change")
    func indentation() {
        #expect(CodeDiff.changedLines(from: "a\nb", to: "a\n  b") == [1])
    }

    @Test("Indentation is the spaces in front, not the ones within")
    func countsIndentation() {
        #expect(CodeDiff.indentation(of: "    Text(\"a b\")") == 4)
        #expect(CodeDiff.indentation(of: "}") == 0)
        #expect(CodeDiff.indentation(of: "") == 0)
    }
}
