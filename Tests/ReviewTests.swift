import Foundation
import Testing
@testable import SomeViewLogic

@Suite("Questions that come back")
struct ReviewTests {
    private let phone = Phone()
    private let question = LessonLibrary.lesson(.menu).question

    private func isDue(_ progress: ProgressStore) -> Bool {
        progress.dueQuestions(on: phone.now).map(\.id) == [question.id]
    }

    @Test("A correct answer comes back the next day, even if that's within 24 hours")
    func firstReview() {
        let progress = phone.launch()
        progress.answer(question, correct: true)
        #expect(!isDue(progress))

        phone.now += 11 * 3600
        #expect(!isDue(progress))
        phone.now += 2 * 3600
        #expect(isDue(progress))
    }

    @Test("Each correct answer makes the next gap longer, up to the last one")
    func gaps() {
        for gap in ReviewSchedule.gaps + [60, 60] {
            // A new launch each time, so this also checks that the schedule is saved.
            phone.launch().answer(question, correct: true)
            phone.wait(days: gap - 1)
            #expect(!isDue(phone.launch()), "Too early for a gap of \(gap)")
            phone.wait(days: 1)
            #expect(isDue(phone.launch()), "Not back after \(gap)")
        }
    }

    @Test("Answering again before it's due changes nothing")
    func early() {
        let progress = phone.launch()
        for _ in 1...5 { progress.answer(question, correct: true) }
        phone.wait(days: 1)
        #expect(isDue(progress))
    }

    @Test("A wrong answer moves it to the missed questions, and it starts over from there")
    func forgotten() {
        let progress = phone.launch()
        for gap in [1, 3, 7] {
            progress.answer(question, correct: true)
            phone.wait(days: gap)
        }
        progress.answer(question, correct: false)
        #expect(!isDue(progress))
        #expect(progress.missedQuestions.map(\.id) == [question.id])

        progress.answer(question, correct: true)
        #expect(progress.missedQuestions.isEmpty)
        phone.wait(days: 1)
        #expect(isDue(progress))
    }

    @Test("Answers in a round count too, and the longest wait comes first")
    func rounds() {
        let progress = phone.launch()
        let questions = LessonLibrary.lesson(.toggle).questions
        for question in [questions[2], questions[0]] {
            progress.startRound(with: [question], count: 1)
            progress.play(correct: true)
            phone.wait(days: 1)
        }
        #expect(progress.dueQuestions(on: phone.now).map(\.id) == [questions[2].id, questions[0].id])
    }

    @Test("Knows the next day with something to review")
    func nextReview() {
        let progress = phone.launch()
        #expect(progress.nextReview(after: phone.now) == nil)
        progress.answer(question, correct: true)
        let tomorrow = Calendar.current.startOfDay(for: phone.now.addingTimeInterval(86_400))
        #expect(progress.nextReview(after: phone.now) == tomorrow)
        phone.wait(days: 1)
        // It's due now, so it isn't next anymore.
        #expect(progress.nextReview(after: phone.now) == nil)
    }

    @Test("A schedule it can't read, or for a question that's gone, doesn't take the rest with it",
          arguments: [#"{"reviews": 12, "saved": ["sheet"]}"#,
                      #"{"reviews": {"hologram": {"level": 0, "due": 0}}, "saved": ["sheet"]}"#])
    func unreadable(json: String) {
        let progress = Phone(savedProgress: json).launch()
        #expect(progress.isSaved(.sheet))
        #expect(progress.dueQuestions(on: phone.now).isEmpty)
    }
}
