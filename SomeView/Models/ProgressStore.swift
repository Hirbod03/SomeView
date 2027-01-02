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
        /// Steps of the builds that the learner has checked off.
        var builds: Set<String> = []
        var saved: Set<String> = []
        var missed: Set<String> = []
        /// When to ask again, for each question last answered correctly. A question is
        /// never both in here and in `missed`.
        var reviews: [String: ReviewSchedule] = [:]
        var roundsFinished = 0
        var lastRound: RoundResult?
        var round: QuizRound?

        init() {}

        /// Missing keys are fine, so progress saved by an older version still loads.
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            challenges = try container.decodeIfPresent(Set<String>.self, forKey: .challenges) ?? []
            questions = try container.decodeIfPresent(Set<String>.self, forKey: .questions) ?? []
            inspected = try container.decodeIfPresent(Set<String>.self, forKey: .inspected) ?? []
            basics = try container.decodeIfPresent(Set<String>.self, forKey: .basics) ?? []
            builds = try container.decodeIfPresent(Set<String>.self, forKey: .builds) ?? []
            saved = try container.decodeIfPresent(Set<String>.self, forKey: .saved) ?? []
            missed = try container.decodeIfPresent(Set<String>.self, forKey: .missed) ?? []
            roundsFinished = try container.decodeIfPresent(Int.self, forKey: .roundsFinished) ?? 0
            lastRound = try container.decodeIfPresent(RoundResult.self, forKey: .lastRound)
            // A round this version can't read isn't worth losing the rest over.
            round = try? container.decodeIfPresent(QuizRound.self, forKey: .round)
            reviews = (try? container.decodeIfPresent([String: ReviewSchedule].self, forKey: .reviews)) ?? [:]
        }
    }

    private var snapshot: Snapshot
    private let defaults: UserDefaults
    private let key = "progress.v1"
    /// Tests have their own clock.
    private let now: () -> Date

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = { .now }) {
        self.defaults = defaults
        self.now = now
        if let data = defaults.data(forKey: key),
           let saved = try? JSONDecoder().decode(Snapshot.self, from: data) {
            snapshot = saved
        } else {
            snapshot = Snapshot()
        }
        resumeRound()
    }

    // MARK: Challenges and questions

    func completeChallenge(_ index: Int, in id: ComponentID) {
        insert("\(id.rawValue).\(index)", into: \.challenges)
    }

    func isChallengeDone(_ index: Int, in id: ComponentID) -> Bool {
        snapshot.challenges.contains("\(id.rawValue).\(index)")
    }

    /// Counts the same on a page and in Practice. Any of a lesson's questions counts
    /// toward mastering it. A chapter is finished by the question on its page, because the
    /// other one can be answered without having read it.
    /// A wrong answer is kept for review until the question is answered correctly.
    /// After that it comes back on later days, with longer and longer gaps.
    func answer(_ question: Question, correct: Bool) {
        guard correct else {
            snapshot.reviews[question.id] = nil
            snapshot.missed.insert(question.id)
            return save()
        }
        switch question.source {
        case .lesson(let id, _): insert(id.rawValue, into: \.questions)
        case .chapter(let chapter, number: 0): finishChapter(chapter)
        case .chapter: break
        }
        snapshot.missed.remove(question.id)
        if snapshot.reviews[question.id] == nil {
            snapshot.reviews[question.id] = ReviewSchedule(answeredOn: now())
        } else {
            snapshot.reviews[question.id]?.answered(on: now())
        }
        save()
    }

    /// Steps finished in a lesson: each challenge counts, plus answering a question.
    func stepsDone(in lesson: Lesson) -> Int {
        challengesDone(in: lesson) + (snapshot.questions.contains(lesson.id.rawValue) ? 1 : 0)
    }

    func challengesDone(in lesson: Lesson) -> Int {
        lesson.challenges.indices.filter { isChallengeDone($0, in: lesson.id) }.count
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

    // MARK: The path

    func isFinished(_ step: PathStep) -> Bool {
        switch step {
        case .chapter(let chapter): isFinished(chapter)
        case .lesson(let id): isMastered(LessonLibrary.lesson(id))
        case .cafe: partsFound == CafePart.allCases.count
        case .build(let project): isFinished(project)
        }
    }

    /// The first step that isn't finished, however many later ones are. Opening
    /// another step doesn't change it. Nil once the whole path is finished.
    var nextStep: PathStep? {
        LearningPath.steps.first { !isFinished($0) }
    }

    /// False until the learner has done something in any kind of step.
    var hasStarted: Bool {
        !(snapshot.basics.isEmpty && snapshot.challenges.isEmpty
          && snapshot.questions.isEmpty && snapshot.inspected.isEmpty && snapshot.builds.isEmpty
          && snapshot.reviews.isEmpty)
    }

    // MARK: Practice

    var roundsFinished: Int { snapshot.roundsFinished }
    var lastRound: RoundResult? { snapshot.lastRound }
    /// The round being played, or the one whose results are showing.
    var round: QuizRound? { snapshot.round }

    /// Questions answered wrong, on a page or in Practice, and not yet answered correctly since.
    var missedQuestions: [Question] {
        Question.all.filter { snapshot.missed.contains($0.id) }
    }

    /// Questions answered correctly before, whose day to come back has arrived. The
    /// ones that have waited longest come first.
    func dueQuestions(on date: Date) -> [Question] {
        Question.all
            .compactMap { question in snapshot.reviews[question.id].map { (question, $0) } }
            .filter { $0.1.isDue(on: date) }
            .sorted { $0.1.due < $1.1.due }
            .map(\.0)
    }

    /// Everything to review: the missed questions, then the ones that are due again.
    func waitingQuestions(on date: Date) -> [Question] {
        missedQuestions + dueQuestions(on: date)
    }

    /// The next day after this one on which a question comes back.
    func nextReview(after date: Date) -> Date? {
        Question.all.compactMap { snapshot.reviews[$0.id] }.filter { !$0.isDue(on: date) }.map(\.due).min()
    }

    func startRound(with pool: [Question], count: Int) {
        snapshot.round = QuizRound(from: pool, count: count)
        save()
    }

    func answerRound(correct: Bool) {
        guard let round = snapshot.round, !round.hasAnswered, let question = round.current else { return }
        snapshot.round?.record(correct: correct)
        answer(question, correct: correct)
        save()
    }

    /// Moves on to the next question, or to the results after the last one.
    func advanceRound() {
        guard let round = snapshot.round, round.hasAnswered else { return }
        if round.isLast {
            snapshot.roundsFinished += 1
            snapshot.lastRound = RoundResult(score: round.score, total: round.questions.count)
        }
        snapshot.round?.advance()
        save()
    }

    func endRound() {
        snapshot.round = nil
        save()
    }

    /// Picks up a round that was open when the app closed. An answered question
    /// is done with, and results are only shown once.
    private func resumeRound() {
        snapshot.round?.dropRemovedQuestions()
        guard let round = snapshot.round else { return }
        if round.current == nil {
            endRound()
        } else {
            advanceRound()
        }
    }

    // MARK: Chapters

    func finishChapter(_ chapter: BasicsChapter) {
        insert(chapter.rawValue, into: \.basics)
    }

    func isFinished(_ chapter: BasicsChapter) -> Bool {
        snapshot.basics.contains(chapter.rawValue)
    }

    // MARK: Builds

    /// The learner checks these off, because the app can't see what's in Xcode.
    func setBuildStep(_ index: Int, of project: BuildProject, done: Bool) {
        let id = "\(project.rawValue).\(index)"
        if done { insert(id, into: \.builds) } else { remove(id, from: \.builds) }
    }

    func isBuildStepDone(_ index: Int, of project: BuildProject) -> Bool {
        snapshot.builds.contains("\(project.rawValue).\(index)")
    }

    func isFinished(_ project: BuildProject) -> Bool {
        project.content.steps.indices.allSatisfy { isBuildStepDone($0, of: project) }
    }

    // MARK: The café

    func markInspected(_ part: CafePart) {
        insert(part.rawValue, into: \.inspected)
    }

    func isInspected(_ part: CafePart) -> Bool {
        snapshot.inspected.contains(part.rawValue)
    }

    var partsFound: Int {
        CafePart.allCases.filter(isInspected).count
    }

    // MARK: Storage

    /// Clears progress. Saved lessons are a choice, not progress, so they stay.
    func reset() {
        let saved = snapshot.saved
        snapshot = Snapshot()
        snapshot.saved = saved
        save()
    }

    /// A file with all progress, for keeping it elsewhere.
    func backup() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(Backup(progress: snapshot))
    }

    /// Adds what's in a backup to what's here. Nothing that's here is lost, so it's safe
    /// to restore an old backup, or the same one twice.
    func restore(from data: Data) throws {
        // Every field of the progress is optional, so almost any JSON would pass for it.
        // The name and the format say whether it really is a backup.
        guard let header = try? JSONDecoder().decode(Backup<Ignored>.self, from: data),
              header.app == Backup<Ignored>.appName else { throw BackupError.notABackup }
        guard header.format <= Backup<Ignored>.currentFormat else { throw BackupError.tooNew }
        guard let backup = try? JSONDecoder().decode(Backup<Snapshot>.self, from: data)
        else { throw BackupError.notABackup }
        let other = backup.progress

        snapshot.challenges.formUnion(other.challenges)
        snapshot.questions.formUnion(other.questions)
        snapshot.inspected.formUnion(other.inspected)
        snapshot.basics.formUnion(other.basics)
        snapshot.builds.formUnion(other.builds)
        snapshot.saved.formUnion(other.saved)
        // A question is either missed or scheduled. Nobody knows when it was missed, so if
        // it's missed on only one side, what's here counts.
        let known = snapshot.missed.union(snapshot.reviews.keys)
        snapshot.missed.formUnion(other.missed.subtracting(known))
        for (id, review) in other.reviews where !snapshot.missed.contains(id) {
            // The backup can be from another device where more was reviewed. But as on one
            // device, an answer before the question was due changes nothing.
            if let here = snapshot.reviews[id], !here.isDue(on: review.lastAnswer()) { continue }
            snapshot.reviews[id] = review
        }
        snapshot.roundsFinished = max(snapshot.roundsFinished, other.roundsFinished)
        snapshot.lastRound = snapshot.lastRound ?? other.lastRound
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

enum BackupError: Error {
    case notABackup
    /// From a version of the app that saves something this one can't read.
    case tooNew
}

/// What's in a backup file, around the progress itself.
private struct Backup<Progress: Codable>: Codable {
    static var appName: String { "SomeView" }
    /// Raise it only for a change that older versions would read wrongly.
    static var currentFormat: Int { 1 }

    var app = Self.appName
    var format = Self.currentFormat
    let progress: Progress
}

/// Stands in for progress that isn't needed yet.
private struct Ignored: Codable {}
