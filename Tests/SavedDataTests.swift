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
        #expect(progress.roundsFinished == 0)
        #expect(progress.round == nil)
    }

    /// Everything 0.3.1 saves, from before there was a path.
    @Test("Progress from 0.3.1 counts on the path")
    func beforeThePath() {
        let progress = Phone(savedProgress: """
        {"basics": ["system", "names", "views", "frame", "describing", "state"],
         "challenges": ["button.0"], "questions": ["button"], "saved": ["sheet"], "missed": ["menu.1"],
         "inspected": ["title", "icon", "rewards", "search", "temperature", "drinks",
                       "size", "quantity", "extraShot", "sweetness", "pickup", "order"],
         "lastLesson": "menu", "roundsFinished": 2, "lastRound": {"score": 5, "total": 8}}
        """).launch()

        #expect(progress.isFinished(.cafe))
        #expect(progress.isFinished(.chapter(.state)))
        #expect(!progress.isFinished(.lesson(.button)))
        // State is finished, but layout now comes before it.
        #expect(progress.nextStep == .chapter(.layout))
        #expect(progress.isSaved(.sheet))
        #expect(progress.missedQuestions.map(\.id) == ["menu.1"])
        #expect(progress.roundsFinished == 2)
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
        #expect(progress.nextStep == LearningPath.steps.first)
    }

    @Test("Keeps your place and score when a question before it is gone")
    func removedEarlierQuestion() {
        let progress = Phone(savedProgress: """
        {"round": {"ids": ["datePicker.1", "button", "menu", "toggle"], "index": 2, "score": 1,
                   "missed": ["button"], "hasAnswered": false}}
        """).launch()

        #expect(progress.round?.questions.map(\.id) == ["button", "menu", "toggle"])
        #expect(progress.round?.current?.id == "menu")
        #expect(progress.round?.score == 0)
        #expect(progress.round?.missedQuestions.map(\.id) == ["button"])
    }

    @Test("Moves on when the current question is gone", arguments: [true, false])
    func removedCurrentQuestion(hasAnswered: Bool) {
        let progress = Phone(savedProgress: """
        {"round": {"ids": ["button", "list.2", "menu"], "index": 1, "score": \(hasAnswered ? 2 : 1),
                   "missed": [], "hasAnswered": \(hasAnswered)}}
        """).launch()

        #expect(progress.round?.current?.id == "menu")
        #expect(progress.round?.hasAnswered == false)
        #expect(progress.round?.score == 1)
    }

    @Test("Starts over when the data is damaged, and can save again")
    func damagedData() {
        let phone = Phone(savedProgress: "{\"challenges\": [")
        let progress = phone.launch()
        #expect(progress.nextStep == LearningPath.steps.first)

        progress.toggleSaved(.list)
        #expect(phone.launch().isSaved(.list))
    }
}
