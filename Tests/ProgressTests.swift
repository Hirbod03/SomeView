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
        progress.passQuestion(lesson.question)

        #expect(progress.stepsDone(in: lesson) == progress.stepsTotal(in: lesson))
        #expect(progress.isMastered(lesson))
    }

    @Test("Any of a lesson's questions counts, but only once")
    func anyQuestionCounts() {
        let progress = phone.launch()
        let lesson = LessonLibrary.lesson(.slider)

        progress.passQuestion(lesson.questions[2])
        #expect(progress.stepsDone(in: lesson) == 1)

        progress.passQuestion(lesson.questions[0])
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
        before.openLesson(.grid)
        before.finishChapter(.state)
        before.markInspected("searchField")

        let after = phone.launch()
        #expect(after.isMastered(LessonLibrary.lesson(.toggle)))
        #expect(after.isSaved(.sheet))
        #expect(after.suggestedLesson?.id == .grid)
        #expect(after.isFinished(.state))
        #expect(after.isInspected("searchField"))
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
        progress.openLesson(.grid)
        progress.finishChapter(.state)
        progress.markInspected("searchField")
        progress.startRound(with: LessonLibrary.lesson(.menu).questions, count: 1)
        progress.play(correct: false)
        progress.reset()

        // Check what's on screen now, and what was saved.
        for store in [progress, phone.launch()] {
            #expect(store.isSaved(.sheet))
            #expect(store.stepsDone(in: LessonLibrary.lesson(.toggle)) == 0)
            #expect(store.suggestedLesson?.id == LessonLibrary.all.first?.id)
            #expect(!store.isFinished(.state))
            #expect(!store.isInspected("searchField"))
            #expect(store.round == nil)
            #expect(store.lastRound == nil)
            #expect(store.roundsFinished == 0)
            #expect(store.missedQuestions.isEmpty)
        }
    }
}

@Suite("Suggested lesson")
struct SuggestedLessonTests {
    private let progress: ProgressStore

    init() { progress = Phone().launch() }

    @Test("Starts with the first lesson")
    func firstLesson() {
        #expect(progress.suggestedLesson?.id == LessonLibrary.all.first?.id)
    }

    @Test("Continues the last one opened, then the one after it")
    func continues() {
        let lesson = LessonLibrary.lesson(.stepper)
        progress.openLesson(lesson.id)
        #expect(progress.suggestedLesson?.id == lesson.id)

        progress.master(lesson)
        #expect(progress.suggestedLesson?.id == lesson.next?.id)
    }

    @Test("Goes back to the start after the last lesson")
    func wrapsAround() throws {
        let last = try #require(LessonLibrary.all.last)
        progress.openLesson(last.id)
        progress.master(last)
        #expect(progress.suggestedLesson?.id == LessonLibrary.all.first?.id)
    }

    @Test("Suggests nothing once every lesson is mastered")
    func allMastered() {
        LessonLibrary.all.forEach(progress.master)
        #expect(progress.suggestedLesson == nil)
    }
}
