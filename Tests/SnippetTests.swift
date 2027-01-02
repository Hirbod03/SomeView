import Foundation
import Testing
@testable import SomeViewLogic

/// Code in a question is text, so the compiler never sees it. Each one is also in a
/// file, which `Tools/check-samples.sh` compiles. These tests keep the two the same.
@Suite("Code in questions")
struct SnippetTests {
    private static let folder = URL(filePath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appending(path: "Snippets")

    private func trimmedLines(_ code: String) -> [String] {
        code.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
    }

    @Test("The code is the same as in its file", arguments: ComponentID.allCases)
    func sameAsFile(id: ComponentID) throws {
        let code = try #require(LessonLibrary.codeQuestion(for: id).code)
        let url = Self.folder.appending(path: "\(id.rawValue).swift")
        let file = trimmedLines(try String(contentsOf: url, encoding: .utf8)).joined(separator: "\n")
        #expect(file.contains(trimmedLines(code).joined(separator: "\n")))
    }

    @Test("Every file belongs to a question")
    func orphans() throws {
        let files = try FileManager.default.contentsOfDirectory(atPath: Self.folder.path(percentEncoded: false))
            .filter { $0.hasSuffix(".swift") }
        #expect(Set(files) == Set(ComponentID.allCases.map { "\($0.rawValue).swift" }))
    }
}
