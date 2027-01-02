import Foundation
import Testing
@testable import SomeViewLogic

/// Code in a question or a chapter is text, so the compiler never sees it. Each one is also
/// in a file, which `Tools/check-samples.sh` compiles. These tests keep the two the same.
@Suite("Code in questions and chapters")
struct SnippetTests {
    private static let folder = URL(filePath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appending(path: "Snippets")
    private static let chapterFolder = folder.appending(path: "Chapters")

    private static let chaptersWithCode = BasicsChapter.allCases.filter { $0.content.code != nil }
    /// Their code belongs in different places, such as a property and the statements that
    /// use it, so no file can have it in one piece.
    private static let chaptersInParts: Set<BasicsChapter> = [.saving]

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

    @Test("The code of a chapter is the same as in its file", arguments: chaptersWithCode)
    func sameAsFile(chapter: BasicsChapter) throws {
        let code = try #require(chapter.content.code)
        let url = Self.chapterFolder.appending(path: "\(chapter.rawValue).swift")
        let file = trimmedLines(try String(contentsOf: url, encoding: .utf8)).joined(separator: "\n")
        let parts = Self.chaptersInParts.contains(chapter) ? code.components(separatedBy: "\n\n") : [code]
        // Each part is searched for after the one before it, so the order has to match too.
        var rest = file[...]
        for part in parts {
            let range = try #require(rest.range(of: trimmedLines(part).joined(separator: "\n")))
            rest = rest[range.upperBound...]
        }
    }

    @Test("Every file belongs to a question")
    func orphans() throws {
        #expect(try swiftFiles(in: Self.folder) == Set(ComponentID.allCases.map { "\($0.rawValue).swift" }))
    }

    @Test("Every file in Chapters belongs to a chapter with code")
    func chapterOrphans() throws {
        #expect(try swiftFiles(in: Self.chapterFolder) == Set(Self.chaptersWithCode.map { "\($0.rawValue).swift" }))
    }

    /// Only those directly in the folder, so the ones in Chapters don't count as questions.
    private func swiftFiles(in folder: URL) throws -> Set<String> {
        let files = try FileManager.default.contentsOfDirectory(atPath: folder.path(percentEncoded: false))
        return Set(files.filter { $0.hasSuffix(".swift") })
    }
}
