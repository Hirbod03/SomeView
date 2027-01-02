import Testing
@testable import SomeViewLogic

@Suite("The path")
struct PathTests {
    private let phone = Phone()

    @Test("Every chapter, lesson and build, and the café, are on it exactly once")
    func everythingOnce() {
        let steps = LearningPath.steps + LearningPath.alsoUseful.steps
        let everything = BasicsChapter.allCases.map(PathStep.chapter)
            + ComponentID.allCases.map(PathStep.lesson) + [.cafe]
            + BuildProject.allCases.map(PathStep.build)
        #expect(steps.count == everything.count)
        #expect(Set(steps) == Set(everything))
    }

    /// Chapters are numbered, so the numbers shouldn't jump around on the path.
    @Test("Chapters come in the order of their numbers")
    func chapterOrder() {
        let chapters = LearningPath.steps.compactMap { step -> BasicsChapter? in
            if case .chapter(let chapter) = step { chapter } else { nil }
        }
        #expect(chapters == BasicsChapter.allCases)
    }

    @Test("Going from step to step visits the whole path, across stages")
    func stepAfterStep() {
        let visited = sequence(first: LearningPath.steps[0], next: LearningPath.step(after:))
            .prefix(LearningPath.steps.count + 1)
        #expect(Array(visited) == LearningPath.steps)
    }

    @Test("Optional steps lead to each other, and not back to the path")
    func optionalSteps() {
        let optional = LearningPath.alsoUseful.steps
        let visited = sequence(first: optional[0], next: LearningPath.step(after:)).prefix(optional.count + 1)
        #expect(Array(visited) == optional)
    }

    @Test("Offers each step in turn, and nothing after the last one")
    func nextStep() {
        let progress = phone.launch()
        for step in LearningPath.steps {
            #expect(progress.nextStep == step)
            progress.finish(step)
            #expect(progress.isFinished(step))
        }
        #expect(progress.nextStep == nil)
        #expect(phone.launch().nextStep == nil)
    }

    /// In 0.3, opening Menu made the app forget that Button was half done.
    @Test("Doing a later step doesn't skip an unfinished one")
    func laterSteps() {
        let progress = phone.launch()
        progress.finish(.lesson(.menu))
        progress.finish(.chapter(.names))
        #expect(progress.nextStep == .chapter(.system))

        progress.finish(.chapter(.system))
        #expect(progress.nextStep == .chapter(.views))
    }

    @Test("The café is finished by its last part, not before")
    func cafe() {
        let progress = phone.launch()
        for (index, part) in CafePart.allCases.enumerated() {
            #expect(!progress.isFinished(.cafe))
            progress.markInspected(part)
            #expect(progress.partsFound == index + 1)
        }
        #expect(progress.isFinished(.cafe))
    }

    @Test("Any kind of step counts as a start, but saving a lesson doesn't")
    func hasStarted() {
        let new = Phone().launch()
        new.toggleSaved(.button)
        #expect(!new.hasStarted)

        let chapter = Phone().launch(), lesson = Phone().launch(), cafe = Phone().launch()
        chapter.finishChapter(.system)
        lesson.completeChallenge(0, in: .button)
        cafe.markInspected(.title)
        #expect(chapter.hasStarted && lesson.hasStarted && cafe.hasStarted)
    }
}
