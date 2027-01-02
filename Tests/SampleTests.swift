import Foundation
import Testing
@testable import SomeViewLogic

/// Whether the files exist and are used. `Tools/check-samples.sh` compiles them.
@Suite("Complete files")
struct SampleTests {
    private static let folder = URL(filePath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appending(path: "Samples")

    private static let buildFiles = BuildProject.allCases.flatMap(\.content.steps).flatMap(\.files)

    @Test("Every lesson has a file that works in a new project", arguments: LessonLibrary.all)
    func lessons(lesson: Lesson) throws {
        let url = try #require(lesson.sample.url(in: Self.folder), "There's no \(lesson.sample.path)")
        let code = try String(contentsOf: url, encoding: .utf8)
        // A new project's app file shows a view with this name.
        for part in ["import SwiftUI", "struct ContentView: View", "#Preview"] {
            #expect(code.contains(part), "\(lesson.sample.path) has no \(part)")
        }
    }

    @Test("Every file that a build refers to exists")
    func builds() {
        for file in Self.buildFiles {
            #expect(file.url(in: Self.folder) != nil, "There's no \(file.path)")
        }
    }

    /// A file that nothing refers to is a mistake in its path, or a leftover.
    @Test("Every file is shown somewhere in the app")
    func orphans() throws {
        let used = Set((LessonLibrary.all.map(\.sample) + Self.buildFiles).map(\.path))
        let files = try FileManager.default.subpathsOfDirectory(atPath: Self.folder.path(percentEncoded: false))
            .filter { $0.hasSuffix(".swift") }
        #expect(!files.isEmpty)
        for file in files {
            #expect(used.contains(file), "Nothing refers to \(file)")
        }
    }

    @Test("A missing file has no URL, and a file is called what it's called in Xcode")
    func urls() {
        #expect(Sample("Lessons/hologram/ContentView.swift").url(in: Self.folder) == nil)
        #expect(Sample("Builds/app/1/Drink.swift").name == "Drink.swift")
    }
}
