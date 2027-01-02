import Foundation
import Testing
@testable import SomeViewLogic

/// Mistakes that are easy to make when adding a lesson, a question or an icon,
/// and that the compiler can't see.
@Suite("Lessons and questions")
struct ContentTests {
    @Test("Every question can be answered", arguments: Question.all)
    func questions(question: Question) {
        #expect(question.choices.count >= 2)
        #expect(Set(question.choices).count == question.choices.count, "Two choices are the same")
        for text in question.choices + [question.prompt, question.explanation] {
            #expect(!text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    /// Progress is saved by question ID, so two questions sharing one would mix up.
    @Test("No two questions share an ID, and each one can be found by it")
    func questionIDs() {
        let ids = Set(Question.all.map(\.id))
        #expect(ids.count == Question.all.count)
        // Looking one up would crash if two shared an ID.
        guard ids.count == Question.all.count else { return }
        for question in Question.all {
            #expect(Question.find(question.id)?.source == question.source)
        }
    }

    @Test("Questions keep the IDs they're saved by")
    func savedIDs() {
        #expect(LessonLibrary.lesson(.button).questions.map(\.id) == ["button", "button.1", "button.2", "button.3", "button.5"])
        #expect(BasicsChapter.sharing.question.id == "chapter.sharing")
    }

    /// People may have these saved from an older version, with a different answer.
    @Test("Retired question numbers aren't used again", arguments: ["datePicker.1", "list.2"])
    func retiredQuestions(id: String) {
        #expect(Question.find(id) == nil)
    }

    @Test("Every lesson is complete", arguments: LessonLibrary.all)
    func lessons(lesson: Lesson) {
        #expect(!lesson.challenges.isEmpty)
        #expect(!lesson.useWhen.isEmpty)
        #expect(!lesson.avoidWhen.isEmpty)
        #expect(lesson.questions.allSatisfy { $0.step == .lesson(lesson.id) })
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

    /// VoiceOver reads the label before the part is found.
    @Test("A part of the café doesn't give away its component", arguments: CafePart.allCases)
    func cafeLabels(part: CafePart) {
        for lesson in LessonLibrary.all {
            #expect(!part.label.localizedCaseInsensitiveContains(lesson.name))
        }
        #expect(CafePart.allCases.filter { $0.label == part.label } == [part])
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
