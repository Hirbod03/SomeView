import Foundation
import Testing
@testable import SomeViewLogic

/// The messages and their code are also in files, where `Tools/check-samples.sh` shows
/// them to the compiler. These tests keep the two the same.
@Suite("Xcode's messages")
struct MessageTests {
    private static let folder = URL(filePath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appending(path: "Mistakes")

    private func lines(_ code: String) -> String {
        code.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.joined(separator: "\n")
    }

    private func file(_ message: XcodeMessage, _ name: String) throws -> String {
        try String(contentsOf: Self.folder.appending(path: "\(message.id)/\(name).swift"), encoding: .utf8)
    }

    @Test("The code is the same as in its files", arguments: XcodeMessages.all.filter { $0.before != nil })
    func sameAsFiles(message: XcodeMessage) throws {
        let before = try file(message, "Before")
        #expect(lines(before).contains(lines(try #require(message.before))))
        #expect(lines(try file(message, "After")).contains(lines(try #require(message.after))))

        // The compiler doesn't see crashes, so those are marked with another word.
        let isCrash = message.message.hasPrefix("Fatal error")
        #expect(before.hasPrefix("// \(isCrash ? "Crashes" : "Error"): \(message.message)\n"))
    }

    @Test("Every folder belongs to a message")
    func orphans() throws {
        let folders = try FileManager.default.contentsOfDirectory(atPath: Self.folder.path(percentEncoded: false))
            .filter { !$0.hasPrefix(".") }
        #expect(Set(folders) == Set(XcodeMessages.all.filter { $0.before != nil }.map(\.id)))
    }

    @Test("No two messages share an ID or a text")
    func unique() {
        #expect(Set(XcodeMessages.all.map(\.id)).count == XcodeMessages.all.count)
        #expect(Set(XcodeMessages.all.map(\.message)).count == XcodeMessages.all.count)
    }

    @Test("Finds a message by words from it, whatever the names in it are")
    func search() {
        func ids(_ query: String) -> [String] { XcodeMessages.groups(matching: query).flatMap(\.messages).map(\.id) }
        #expect(ids("in scope") == ["scope"])
        #expect(ids("must be unwrapped") == ["optional"])
        #expect(ids("index out of range") == ["index"])
        #expect(ids("Cannot find 'myStore' in scope") == ["scope"])
        #expect(ids("Value of type ‘Button’ has no member ‘colour’") == ["member"])
        #expect(ids("Cannot find 'myStore' in xyzzy").isEmpty)
        #expect(ids("xyzzy").isEmpty)
        #expect(ids(" ").count == XcodeMessages.all.count)
    }
}
