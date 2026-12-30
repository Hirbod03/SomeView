import Foundation

/// One run through a handful of random questions. It can be saved, so closing
/// the app doesn't lose it.
struct QuizRound: Codable {
    private let ids: [ComponentID]
    private(set) var index = 0
    private(set) var score = 0
    private(set) var missed: [ComponentID] = []
    private(set) var hasAnswered = false

    init(from pool: [Question], count: Int) {
        ids = pool.shuffled().prefix(count).map(\.id)
    }

    var questions: [Question] {
        ids.map { LessonLibrary.lesson($0).question }
    }

    var current: Question? {
        ids.indices.contains(index) ? LessonLibrary.lesson(ids[index]).question : nil
    }

    var isLast: Bool { index == ids.count - 1 }
    /// Whether ending now would throw away an answer.
    var isUnderWay: Bool { current != nil && (index > 0 || hasAnswered) }

    mutating func record(correct: Bool) {
        guard let current, !hasAnswered else { return }
        hasAnswered = true
        if correct {
            score += 1
        } else {
            missed.append(current.id)
        }
    }

    mutating func advance() {
        guard hasAnswered else { return }
        index += 1
        hasAnswered = false
    }
}
