import Foundation
import Testing
@testable import SomeViewLogic

/// Mistakes that are easy to make when adding a lesson, a question or an icon,
/// and that the compiler can't see.
@Suite("Lessons and questions")
struct ContentTests {
    @Test("Every question can be answered", arguments: LessonLibrary.all.flatMap(\.questions))
    func questions(question: Question) {
        expectAnswerable(question)
    }

    @Test("Every chapter's check can be answered", arguments: BasicsChapter.allCases)
    func chapterChecks(chapter: BasicsChapter) {
        expectAnswerable(chapter.content.check)
    }

    /// Progress is saved by question ID, so two questions sharing one would mix up.
    @Test("No two questions share an ID, and each one can be found by it")
    func questionIDs() {
        let questions = LessonLibrary.all.flatMap(\.questions)
        let ids = Set(questions.map(\.id))
        #expect(ids.count == questions.count)
        // Looking one up would crash if two shared an ID.
        guard ids.count == questions.count else { return }
        for question in questions {
            #expect(LessonLibrary.question(question.id)?.prompt == question.prompt)
        }
    }

    /// People may have these saved from an older version, with a different answer.
    @Test("Retired question numbers aren't used again", arguments: ["datePicker.1", "list.2"])
    func retiredQuestions(id: String) {
        #expect(LessonLibrary.question(id) == nil)
    }

    @Test("Every lesson is complete", arguments: LessonLibrary.all)
    func lessons(lesson: Lesson) {
        #expect(!lesson.challenges.isEmpty)
        #expect(!lesson.useWhen.isEmpty)
        #expect(!lesson.avoidWhen.isEmpty)
        #expect(lesson.questions.allSatisfy { $0.lesson == lesson.id })
        #expect(lesson.docURL.host() == "developer.apple.com")
    }

    @Test("Next lesson follows the order of the Library, group by group")
    func lessonOrder() {
        let catalog = LessonCategory.allCases.flatMap { category in
            LessonLibrary.all.filter { $0.category == category }
        }
        let visited = sequence(first: LessonLibrary.all[0], next: \.next).prefix(catalog.count + 1)
        #expect(visited.map(\.id) == catalog.map(\.id))
    }

    private func expectAnswerable(_ question: some MultipleChoice, sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(question.choices.count >= 2, sourceLocation: sourceLocation)
        #expect(Set(question.choices).count == question.choices.count, "Two choices are the same",
                sourceLocation: sourceLocation)
        for text in question.choices + [question.prompt, question.explanation] {
            #expect(!text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, sourceLocation: sourceLocation)
        }
    }
}

@Suite("Search")
struct SearchTests {
    private func lessons(matching query: String) -> [ComponentID] {
        LessonLibrary.all.filter { $0.matches(query) }.map(\.id)
    }

    @Test("Finds lessons by everyday names, however they're typed", arguments: ["dropdown", "DropDown", "  dropdown "])
    func everydayNames(query: String) {
        #expect(lessons(matching: query) == [.menu, .picker])
    }

    @Test("Finds chapters and the café by what they're about")
    func steps() {
        #expect(PathStep.chapter(.sharing).matches("binding"))
        #expect(PathStep.chapter(.layout).matches("Spacer"))
        #expect(PathStep.cafe.matches("cafe"))
        #expect(PathStep.lesson(.menu).matches("dropdown"))
        #expect(!PathStep.chapter(.system).matches("binding"))
    }

    @Test("An empty search shows every lesson", arguments: ["", "   "])
    func emptySearch(query: String) {
        #expect(lessons(matching: query) == ComponentID.allCases)
        #expect(Glossary.groups(matching: query).count == Glossary.groups.count)
    }

    @Test("Finds nothing for nonsense")
    func nonsense() {
        #expect(lessons(matching: "xyzzy").isEmpty)
        #expect(Glossary.groups(matching: "xyzzy").isEmpty)
    }

    @Test("Searches the glossary's terms and their meanings")
    func glossary() {
        let byName = Glossary.groups(matching: "testflight").flatMap(\.terms).map(\.name)
        #expect(byName.contains("TestFlight"))

        let byMeaning = Glossary.groups(matching: "packaged iOS app").flatMap(\.terms).map(\.name)
        #expect(byMeaning == ["IPA"])
    }

    @Test("No term is in the glossary twice")
    func uniqueTerms() {
        let names = Glossary.groups.flatMap(\.terms).map(\.name)
        #expect(Set(names).count == names.count)
    }
}

@Suite("App icons")
struct AppIconTests {
    @Test("Each icon is found again by its asset name", arguments: AppIcon.all)
    func roundTrip(icon: AppIcon) {
        #expect(AppIcon(assetName: icon.assetName) == icon)
    }

    @Test("No two icons share a name, which they would if two schemes had the same ID")
    func uniqueNames() {
        #expect(Set(AppIcon.all.map(\.id)).count == AppIcon.all.count)
    }

    @Test("An unknown name falls back to the icon the app comes with")
    func unknownName() {
        #expect(AppIcon(assetName: "AppIcon-hologram") == .standard)
    }

    @Test("Each icon has its images. If not, run Tools/render-art.sh", arguments: AppIcon.all)
    func images(icon: AppIcon) throws {
        let folder = URL(filePath: #filePath)
            .deletingLastPathComponent()
            .appending(path: "../SomeView/Assets.xcassets/\(icon.assetName ?? "AppIcon").appiconset")
        let files = try FileManager.default.contentsOfDirectory(atPath: folder.path())
        #expect(files.contains { $0.hasSuffix(".png") })
    }
}
