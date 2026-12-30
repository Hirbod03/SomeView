import Foundation
import Observation

/// What the learner has done so far, saved to UserDefaults after every change.
@Observable
final class ProgressStore {
    struct RoundResult: Codable, Equatable {
        let score: Int
        let total: Int
    }

    private struct Snapshot: Codable {
        var challenges: Set<String> = []
        var questions: Set<String> = []
        var inspected: Set<String> = []
        var basics: Set<String> = []
        var saved: Set<String> = []
        var missed: Set<String> = []
        var lastLesson: String?
        var roundsFinished = 0
        var lastRound: RoundResult?

        init() {}

        /// Missing keys are fine, so progress saved by an older version still loads.
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            challenges = try container.decodeIfPresent(Set<String>.self, forKey: .challenges) ?? []
            questions = try container.decodeIfPresent(Set<String>.self, forKey: .questions) ?? []
            inspected = try container.decodeIfPresent(Set<String>.self, forKey: .inspected) ?? []
            basics = try container.decodeIfPresent(Set<String>.self, forKey: .basics) ?? []
            saved = try container.decodeIfPresent(Set<String>.self, forKey: .saved) ?? []
            missed = try container.decodeIfPresent(Set<String>.self, forKey: .missed) ?? []
            lastLesson = try container.decodeIfPresent(String.self, forKey: .lastLesson)
            roundsFinished = try container.decodeIfPresent(Int.self, forKey: .roundsFinished) ?? 0
            lastRound = try container.decodeIfPresent(RoundResult.self, forKey: .lastRound)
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
        remove(id.rawValue, from: \.missed)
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

    // MARK: Saved lessons

    func isSaved(_ id: ComponentID) -> Bool {
        snapshot.saved.contains(id.rawValue)
    }

    func toggleSaved(_ id: ComponentID) {
        if isSaved(id) {
            remove(id.rawValue, from: \.saved)
        } else {
            insert(id.rawValue, into: \.saved)
        }
    }

    // MARK: Picking up where you left off

    func openLesson(_ id: ComponentID) {
        guard snapshot.lastLesson != id.rawValue else { return }
        snapshot.lastLesson = id.rawValue
        save()
    }

    /// The last lesson opened, or the next unmastered one after it.
    /// Nil once every lesson is mastered.
    var suggestedLesson: Lesson? {
        let all = LessonLibrary.all
        let start = all.firstIndex { $0.id.rawValue == snapshot.lastLesson } ?? 0
        return (all[start...] + all[..<start]).first { !isMastered($0) }
    }

    // MARK: Practice

    var roundsFinished: Int { snapshot.roundsFinished }
    var lastRound: RoundResult? { snapshot.lastRound }

    /// Questions answered wrong in Practice and not yet answered correctly since.
    var missedQuestions: [Question] {
        LessonLibrary.all.filter { snapshot.missed.contains($0.id.rawValue) }.map(\.question)
    }

    func missQuestion(_ id: ComponentID) {
        insert(id.rawValue, into: \.missed)
    }

    func finishRound(score: Int, total: Int) {
        snapshot.roundsFinished += 1
        snapshot.lastRound = RoundResult(score: score, total: total)
        save()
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

    /// Clears progress. Saved lessons are a choice, not progress, so they stay.
    func reset() {
        let saved = snapshot.saved
        snapshot = Snapshot()
        snapshot.saved = saved
        save()
    }

    private func insert(_ value: String, into set: WritableKeyPath<Snapshot, Set<String>>) {
        guard !snapshot[keyPath: set].contains(value) else { return }
        snapshot[keyPath: set].insert(value)
        save()
    }

    private func remove(_ value: String, from set: WritableKeyPath<Snapshot, Set<String>>) {
        guard snapshot[keyPath: set].remove(value) != nil else { return }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: key)
        }
    }
}
