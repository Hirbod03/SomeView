import Testing
@testable import SomeViewLogic

/// The JSON here is what's already on people's phones. If a change breaks one of
/// these tests, make the app read the old format. Don't change the JSON.
@Suite("Progress saved by other versions")
struct SavedDataTests {
    @Test("Loads when newer fields are missing")
    func oldestFormat() {
        let progress = Phone(savedProgress: """
        {"challenges": ["toggle.0", "toggle.1"], "questions": ["toggle"], "inspected": ["searchField"]}
        """).launch()

        #expect(progress.isMastered(LessonLibrary.lesson(.toggle)))
        #expect(progress.isInspected("searchField"))
        #expect(progress.roundsFinished == 0)
        #expect(progress.round == nil)
    }

    @Test("Continues a round from when each lesson had one question")
    func roundWithLessonIDs() {
        let progress = Phone(savedProgress: """
        {"missed": ["button"],
         "round": {"ids": ["button", "menu"], "index": 1, "score": 0, "missed": ["button"], "hasAnswered": false}}
        """).launch()

        #expect(progress.round?.current?.id == LessonLibrary.lesson(.menu).question.id)
        #expect(progress.round?.missedQuestions.map(\.lesson) == [.button])
        #expect(progress.missedQuestions.map(\.id) == [LessonLibrary.lesson(.button).question.id])
    }

    @Test("A round it can't read doesn't take the rest with it")
    func unreadableRound() {
        let progress = Phone(savedProgress: """
        {"saved": ["sheet"], "roundsFinished": 4, "round": {"ids": 12}}
        """).launch()

        #expect(progress.round == nil)
        #expect(progress.isSaved(.sheet))
        #expect(progress.roundsFinished == 4)
    }

    @Test("Ignores lessons and questions that no longer exist")
    func removedContent() {
        let progress = Phone(savedProgress: """
        {"missed": ["button.999", "hologram"], "lastLesson": "hologram",
         "round": {"ids": ["button.999"], "index": 0, "score": 0, "missed": [], "hasAnswered": false}}
        """).launch()

        #expect(progress.round == nil)
        #expect(progress.missedQuestions.isEmpty)
        #expect(progress.suggestedLesson?.id == LessonLibrary.all.first?.id)
    }

    @Test("Starts over when the data is damaged, and can save again")
    func damagedData() {
        let phone = Phone(savedProgress: "{\"challenges\": [")
        let progress = phone.launch()
        #expect(progress.suggestedLesson?.id == LessonLibrary.all.first?.id)

        progress.toggleSaved(.list)
        #expect(phone.launch().isSaved(.list))
    }
}
