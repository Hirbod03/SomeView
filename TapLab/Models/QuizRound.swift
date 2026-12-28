import Foundation

/// One run through a handful of random questions.
struct QuizRound {
    let questions: [Question]
    private(set) var index = 0
    private(set) var score = 0
    private(set) var missed: [ComponentID] = []
    private(set) var hasAnswered = false

    init(from pool: [Question], count: Int) {
        questions = Array(pool.shuffled().prefix(count))
    }

    var current: Question? {
        questions.indices.contains(index) ? questions[index] : nil
    }

    var isLast: Bool { index == questions.count - 1 }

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
