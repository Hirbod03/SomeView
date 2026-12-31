import Testing
@testable import SomeViewLogic

@Suite("Practice rounds")
struct PracticeTests {
    private let phone = Phone()
    private let everything = LessonLibrary.all.flatMap(\.questions)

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
