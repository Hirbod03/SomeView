import Foundation

/// One run through a handful of random questions. It can be saved, so closing
/// the app doesn't lose it.
struct QuizRound: Codable {
    private let ids: [Question.ID]
    private(set) var index = 0
    private(set) var score = 0
    private var missed: [Question.ID] = []
    private(set) var hasAnswered = false

    init(from pool: [Question], count: Int) {
        ids = pool.shuffled().prefix(count).map(\.id)
    }

    var questions: [Question] {
        ids.compactMap(LessonLibrary.question)
    }

    var missedQuestions: [Question] {
        questions.filter { missed.contains($0.id) }
    }

    var current: Question? {
        questions.indices.contains(index) ? questions[index] : nil
    }

    var isLast: Bool { index == questions.count - 1 }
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
