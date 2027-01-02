import Testing
@testable import SomeViewLogic

@Suite("Lesson progress")
struct ProgressTests {
    private let phone = Phone()

    @Test("A lesson is mastered by its last step, not before", arguments: ComponentID.allCases)
    func mastering(id: ComponentID) {
        let progress = phone.launch()
        let lesson = LessonLibrary.lesson(id)

        for index in lesson.challenges.indices {
            progress.completeChallenge(index, in: id)
            #expect(progress.stepsDone(in: lesson) == index + 1)
            #expect(!progress.isMastered(lesson))
        }
        progress.answer(lesson.question, correct: true)

        #expect(progress.stepsDone(in: lesson) == progress.stepsTotal(in: lesson))
        #expect(progress.isMastered(lesson))
    }

    @Test("Any of a lesson's questions counts, but only once")
    func anyQuestionCounts() {
        let progress = phone.launch()
        let lesson = LessonLibrary.lesson(.slider)

        progress.answer(lesson.questions[2], correct: true)
        #expect(progress.stepsDone(in: lesson) == 1)

        progress.answer(lesson.questions[0], correct: true)
        #expect(progress.stepsDone(in: lesson) == 1)
    }

    @Test("Repeating a challenge doesn't count twice")
    func repeatedChallenge() {
        let progress = phone.launch()
        progress.completeChallenge(0, in: .button)
        progress.completeChallenge(0, in: .button)

        #expect(progress.challengesDone(in: LessonLibrary.lesson(.button)) == 1)
        #expect(!progress.isChallengeDone(0, in: .menu))
    }

    @Test("Everything is still there after closing the app")
    func survivesRelaunch() {
        let before = phone.launch()
        before.master(LessonLibrary.lesson(.toggle))
        before.toggleSaved(.sheet)
        before.finishChapter(.state)
        before.markInspected(.search)

        let after = phone.launch()
        #expect(after.isMastered(LessonLibrary.lesson(.toggle)))
        #expect(after.isSaved(.sheet))
        #expect(after.isFinished(.state))
        #expect(after.isInspected(.search))
    }

    @Test("Saving a lesson can be undone")
    func toggleSaved() {
        let progress = phone.launch()
        progress.toggleSaved(.alert)
        #expect(progress.isSaved(.alert))
        progress.toggleSaved(.alert)
        #expect(!progress.isSaved(.alert))
        #expect(!phone.launch().isSaved(.alert))
    }

    @Test("Resetting clears progress but keeps saved lessons")
    func reset() {
        let progress = phone.launch()
        progress.master(LessonLibrary.lesson(.toggle))
        progress.toggleSaved(.sheet)
        progress.finishChapter(.state)
        progress.markInspected(.search)
        progress.startRound(with: LessonLibrary.lesson(.menu).questions, count: 1)
        progress.play(correct: false)
        progress.reset()

        // Check what's on screen now, and what was saved.
        for store in [progress, phone.launch()] {
            #expect(store.isSaved(.sheet))
            #expect(store.stepsDone(in: LessonLibrary.lesson(.toggle)) == 0)
            #expect(store.nextStep == LearningPath.steps.first)
            #expect(!store.hasStarted)
            #expect(!store.isFinished(.state))
            #expect(!store.isInspected(.search))
            #expect(store.round == nil)
            #expect(store.lastRound == nil)
            #expect(store.roundsFinished == 0)
            #expect(store.missedQuestions.isEmpty)
            #expect(store.nextReview(after: phone.now) == nil)
        }
    }
}
