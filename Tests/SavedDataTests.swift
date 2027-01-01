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
        #expect(progress.round?.missedQuestions.map(\.step) == [.lesson(.button)])
        #expect(progress.missedQuestions.map(\.id) == [LessonLibrary.lesson(.button).question.id])
    }

    /// Everything 0.3.1 saves, closed after answering the second of four questions wrong.
    @Test("Continues a round from 0.3.1")
    func roundFromBeforeThePath() {
        let progress = Phone(savedProgress: """
        {"basics": ["system"], "challenges": ["button.0"], "questions": ["button"], "saved": ["sheet"],
         "missed": ["button.3", "slider"], "inspected": ["title"], "lastLesson": "button", "roundsFinished": 2,
         "lastRound": {"score": 5, "total": 8},
         "round": {"ids": ["button", "button.3", "menu.1", "toggle"], "index": 1, "score": 1,
                   "missed": ["button.3"], "hasAnswered": true}}
        """).launch()

        #expect(progress.round?.questions.map(\.id) == ["button", "button.3", "menu.1", "toggle"])
        #expect(progress.round?.current?.id == "menu.1")
        #expect(progress.round?.score == 1)
        #expect(progress.round?.pagesToReview == [.lesson(.button)])
        #expect(progress.missedQuestions.map(\.id) == ["button.3", "slider"])
        #expect(progress.isFinished(.system))

        progress.play(correct: true)
        progress.play(correct: true)
        #expect(progress.lastRound == .init(score: 3, total: 4))
        #expect(progress.roundsFinished == 3)
    }

    /// Everything that's saved since there's a path, before chapters were part of Practice.
    @Test("Continues a round from before chapters were part of Practice")
    func roundWithoutChapters() {
        let progress = Phone(savedProgress: """
        {"basics": ["system", "layout"], "builds": ["profileCard.0"], "challenges": ["list.1"], "questions": ["menu"],
         "saved": [], "missed": ["list"], "inspected": ["rewards"], "roundsFinished": 0,
         "round": {"ids": ["menu", "list", "sheet.2"], "index": 2, "score": 1, "missed": ["list"], "hasAnswered": false}}
        """).launch()

        #expect(progress.round?.current?.id == "sheet.2")
        #expect(progress.round?.pagesToReview == [.lesson(.list)])
        #expect(progress.missedQuestions.map(\.id) == ["list"])
        #expect(progress.isBuildStepDone(0, of: .profileCard))
        #expect(progress.isFinished(.layout))
    }

    @Test("Continues a round that mixes chapters and lessons")
    func roundWithChapters() {
        let progress = Phone(savedProgress: """
        {"missed": ["chapter.sharing", "chapter.hologram"],
         "round": {"ids": ["chapter.sharing", "chapter.hologram", "chapter.views", "list"], "index": 2, "score": 0,
                   "missed": ["chapter.sharing", "chapter.hologram"], "hasAnswered": false}}
        """).launch()

        #expect(progress.round?.questions.map(\.id) == ["chapter.sharing", "chapter.views", "list"])
        #expect(progress.round?.current?.step == .chapter(.views))
        #expect(progress.round?.score == 0)
        #expect(progress.round?.pagesToReview == [.chapter(.sharing)])
        #expect(progress.missedQuestions.map(\.id) == ["chapter.sharing"])
    }

    /// Saved apart from the progress, under `practiceTopic`.
    @Test("Finds the topic chosen in an older version", arguments: [
        ("Actions", LessonCategory.actions), ("Input", .input), ("Display", .display),
        ("Layout", .layout), ("Getting around", .navigation)
    ])
    func practiceTopic(saved: String, category: LessonCategory) {
        #expect(PracticeTopic(rawValue: saved) == .lessons(category))
    }

    @Test("Finds every topic again by what's saved, and nothing for a topic that's gone")
    func topicsRoundTrip() {
        for topic in PracticeTopic.allCases {
            #expect(PracticeTopic(rawValue: topic.rawValue) == topic)
        }
        #expect(PracticeTopic(rawValue: "Holograms") == nil)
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
