import Foundation
import Observation

/// What the learner has done so far, saved to UserDefaults after every change.
@Observable
final class ProgressStore {
    private struct Snapshot: Codable {
        var challenges: Set<String> = []
        var questions: Set<String> = []
        var inspected: Set<String> = []
        var basics: Set<String> = []

        init() {}

        /// Missing keys are fine, so progress saved by an older version still loads.
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            challenges = try container.decodeIfPresent(Set<String>.self, forKey: .challenges) ?? []
            questions = try container.decodeIfPresent(Set<String>.self, forKey: .questions) ?? []
            inspected = try container.decodeIfPresent(Set<String>.self, forKey: .inspected) ?? []
            basics = try container.decodeIfPresent(Set<String>.self, forKey: .basics) ?? []
        }
    }

    private var snapshot: Snapshot
    private let defaults: UserDefaults
    private let key = "progress.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let saved = try? JSONDecoder().decode(Snapshot.self, from: data) {
            snapshot = saved
        } else {
            snapshot = Snapshot()
        }
    }

    // MARK: Challenges and questions

    func completeChallenge(_ index: Int, in id: ComponentID) {
        insert("\(id.rawValue).\(index)", into: \.challenges)
    }

    func isChallengeDone(_ index: Int, in id: ComponentID) -> Bool {
        snapshot.challenges.contains("\(id.rawValue).\(index)")
    }

    func passQuestion(_ id: ComponentID) {
        insert(id.rawValue, into: \.questions)
    }

    /// Steps finished in a lesson: each challenge counts, plus the question.
    func stepsDone(in lesson: Lesson) -> Int {
        let challenges = lesson.challenges.indices.filter { isChallengeDone($0, in: lesson.id) }.count
        return challenges + (snapshot.questions.contains(lesson.id.rawValue) ? 1 : 0)
    }

    func stepsTotal(in lesson: Lesson) -> Int {
        lesson.challenges.count + 1
    }

    func isMastered(_ lesson: Lesson) -> Bool {
        stepsDone(in: lesson) == stepsTotal(in: lesson)
    }

    // MARK: Basics

    func finishChapter(_ chapter: BasicsChapter) {
        insert(chapter.rawValue, into: \.basics)
    }

    func isFinished(_ chapter: BasicsChapter) -> Bool {
        snapshot.basics.contains(chapter.rawValue)
    }

    // MARK: Inspector

    func markInspected(_ part: String) {
        insert(part, into: \.inspected)
    }

    func isInspected(_ part: String) -> Bool {
        snapshot.inspected.contains(part)
    }

    // MARK: Storage

    func reset() {
        snapshot = Snapshot()
        save()
    }

    private func insert(_ value: String, into set: WritableKeyPath<Snapshot, Set<String>>) {
        guard !snapshot[keyPath: set].contains(value) else { return }
        snapshot[keyPath: set].insert(value)
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: key)
        }
    }
}
