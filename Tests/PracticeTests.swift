import Testing
@testable import SomeViewLogic

@Suite("Practice rounds")
struct PracticeTests {
    private let phone = Phone()
    private let everything = Question.all

    @Test("A round asks as many different questions as you chose", arguments: [1, 5, 8, 1000])
    func length(count: Int) {
        let round = QuizRound(from: everything, count: count)
        #expect(round.questions.count == min(count, everything.count))
        #expect(Set(round.questions.map(\.id)).count == round.questions.count)
    }

    @Test("Counts the score and keeps the misses")
    func scoring() throws {
        let progress = phone.launch()
        progress.startRound(with: everything, count: 3)
        let questions = try #require(progress.round).questions

        progress.play(correct: true)
        progress.play(correct: false)
        #expect(progress.roundsFinished == 0)
        progress.play(correct: true)

        let round = try #require(progress.round)
        #expect(round.current == nil)
        #expect(round.score == 2)
        #expect(round.missedQuestions.map(\.id) == [questions[1].id])
        #expect(progress.missedQuestions.map(\.id) == [questions[1].id])
        #expect(progress.lastRound == .init(score: 2, total: 3))
        #expect(progress.roundsFinished == 1)
    }

    @Test("Only the first answer counts")
    func answeringTwice() {
        let progress = phone.launch()
        progress.startRound(with: everything, count: 2)
        progress.answerRound(correct: false)
        progress.answerRound(correct: true)

        #expect(progress.round?.score == 0)
        #expect(progress.missedQuestions.count == 1)
    }

    @Test("A question can't be skipped")
    func skipping() {
        let progress = phone.launch()
        progress.startRound(with: everything, count: 2)
        progress.advanceRound()
        #expect(progress.round?.index == 0)
    }

    @Test("Getting a missed question right clears that one and no other")
    func reviewingMisses() {
        let progress = phone.launch()
        let questions = LessonLibrary.lesson(.menu).questions
        progress.startRound(with: questions, count: questions.count)
        for _ in questions { progress.play(correct: false) }
        #expect(progress.missedQuestions.map(\.id) == questions.map(\.id))

        progress.startRound(with: [questions[1]], count: 1)
        progress.play(correct: true)
        #expect(progress.missedQuestions.map(\.id) == questions.map(\.id).filter { $0 != questions[1].id })
    }

    @Test("Results list each page once, chapters first")
    func pagesToReview() {
        let progress = phone.launch()
        let menu = LessonLibrary.lesson(.menu).questions
        let questions = [menu[0], BasicsChapter.state.question, menu[1], LessonLibrary.lesson(.button).question]
        progress.startRound(with: questions, count: 4)
        while let question = progress.round?.current {
            progress.play(correct: question.step == .lesson(.button))
        }
        #expect(progress.round?.pagesToReview == [.chapter(.state), .lesson(.menu)])
    }

    @Test("Answering a chapter's question in a round finishes the chapter, like on its page")
    func chapterQuestion() {
        let progress = phone.launch()
        progress.startRound(with: [BasicsChapter.state.question], count: 1)
        progress.play(correct: false)
        #expect(!progress.isFinished(.state))
        #expect(progress.missedQuestions.map(\.id) == ["chapter.state"])

        progress.startRound(with: progress.missedQuestions, count: 1)
        progress.play(correct: true)
        #expect(progress.isFinished(.state))
        #expect(progress.missedQuestions.isEmpty)
    }

    @Test("A chapter's second question is kept apart from the one on its page")
    func secondChapterQuestion() throws {
        let progress = Phone().launch()
        let chapter = BasicsChapter.state
        #expect(chapter.questions.map(\.id) == ["chapter.state", "chapter.state.1"])
        #expect(Set(Question.all.map(\.id)).count == Question.all.count)

        let second = try #require(chapter.questions.last)
        progress.answer(second, correct: true)
        #expect(!progress.isFinished(chapter), "Nobody has read the chapter yet")
        #expect(progress.hasStarted)
        progress.answer(chapter.question, correct: true)
        #expect(progress.isFinished(chapter))
    }

    @Test("A wrong answer on a page is kept until it's answered correctly, there or in a round",
          arguments: [LessonLibrary.lesson(.menu).question, BasicsChapter.state.question], [true, false])
    func missedOnPage(question: Question, clearsOnPage: Bool) {
        phone.launch().answer(question, correct: false)
        let progress = phone.launch()
        #expect(progress.missedQuestions.map(\.id) == [question.id])

        if clearsOnPage {
            progress.answer(question, correct: true)
        } else {
            progress.startRound(with: progress.missedQuestions, count: 1)
            progress.play(correct: true)
        }
        #expect(progress.missedQuestions.isEmpty)
        #expect(phone.launch().missedQuestions.isEmpty)
    }

    @Test("Together, the topics cover every question once, apart from the one about code")
    func topics() {
        let ids = PracticeTopic.allCases.filter { $0 != .code }.flatMap(\.questions).map(\.id)
        #expect(ids.count == Question.all.count)
        #expect(Set(ids) == Set(Question.all.map(\.id)))
    }

    @Test("The topic about code has a question for every lesson, all with code")
    func codeTopic() {
        let questions = PracticeTopic.code.questions
        #expect(questions.map(\.step) == LessonLibrary.all.map { .lesson($0.id) })
        #expect(questions.allSatisfy { $0.code != nil })
    }

    @Test("Ending early doesn't count the round, but keeps its misses")
    func endingEarly() {
        let progress = phone.launch()
        progress.startRound(with: everything, count: 5)
        #expect(progress.round?.isUnderWay == false)
        progress.play(correct: false)
        #expect(progress.round?.isUnderWay == true)
        progress.endRound()

        #expect(progress.round == nil)
        #expect(progress.roundsFinished == 0)
        #expect(progress.lastRound == nil)
        #expect(progress.missedQuestions.count == 1)
    }
}

@Suite("Closing the app during a round")
struct ResumedRoundTests {
    private let phone = Phone()
    private let progress: ProgressStore
    private let questions: [Question]

    init() throws {
        progress = phone.launch()
        progress.startRound(with: LessonLibrary.all.map(\.question), count: 2)
        questions = try #require(progress.round).questions
    }

    @Test("Before answering: the same question comes back")
    func unanswered() {
        progress.play(correct: true)

        let round = phone.launch().round
        #expect(round?.questions.map(\.id) == questions.map(\.id))
        #expect(round?.current?.id == questions[1].id)
        #expect(round?.score == 1)
    }

    @Test("After answering: the next question comes up")
    func answered() {
        progress.answerRound(correct: true)

        let round = phone.launch().round
        #expect(round?.current?.id == questions[1].id)
        #expect(round?.hasAnswered == false)
        #expect(round?.score == 1)
    }

    @Test("After the last answer: the round counts and its results show once")
    func lastAnswer() {
        progress.play(correct: true)
        progress.answerRound(correct: false)

        let reopened = phone.launch()
        #expect(reopened.round != nil)
        #expect(reopened.round?.current == nil)
        #expect(reopened.lastRound == .init(score: 1, total: 2))

        let reopenedAgain = phone.launch()
        #expect(reopenedAgain.round == nil)
        #expect(reopenedAgain.roundsFinished == 1)
    }
}
