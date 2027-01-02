import Foundation
@testable import SomeViewLogic

/// Stands in for a phone with the app installed. Every phone has its own empty
/// storage, so tests can run at the same time and never touch real progress.
final class Phone {
    private let defaults = MemoryDefaults()
    /// The phone's clock. It stands still until a test moves it, and starts at noon so
    /// that an hour more or less stays on the same day.
    var now = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 4, hour: 12))!

    init() {}

    /// Starts with progress already on the phone, as an older version left it.
    init(savedProgress json: String) {
        defaults.set(Data(json.utf8), forKey: "progress.v1")
    }

    func wait(days: Int) {
        now = Calendar.current.date(byAdding: .day, value: days, to: now)!
    }

    /// Opens the app. Calling it again is closing the app and opening it once more.
    func launch() -> ProgressStore {
        ProgressStore(defaults: defaults, now: { self.now })
    }
}

/// Real UserDefaults would leave a file on the Mac for every test, even after
/// removing what's in it.
private final class MemoryDefaults: UserDefaults, @unchecked Sendable {
    private var values: [String: Any] = [:]

    override func data(forKey key: String) -> Data? { values[key] as? Data }
    override func set(_ value: Any?, forKey key: String) { values[key] = value }
}

extension ProgressStore {
    func master(_ lesson: Lesson) {
        for index in lesson.challenges.indices { completeChallenge(index, in: lesson.id) }
        answer(lesson.question, correct: true)
    }

    func finish(_ step: PathStep) {
        switch step {
        case .chapter(let chapter): finishChapter(chapter)
        case .lesson(let id): master(LessonLibrary.lesson(id))
        case .cafe: CafePart.allCases.forEach(markInspected)
        case .build(let project):
            project.content.steps.indices.forEach { setBuildStep($0, of: project, done: true) }
        }
    }

    /// Answers the current question and moves on.
    func play(correct: Bool) {
        answerRound(correct: correct)
        advanceRound()
    }
}
