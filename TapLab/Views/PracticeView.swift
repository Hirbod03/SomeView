import SwiftUI

/// Mixed questions, so you have to recall which component fits.
struct PracticeView: View {
    @Environment(ProgressStore.self) private var progress
    @State private var round: QuizRound?
    /// Nil means every topic.
    @State private var topic: LessonCategory?
    @State private var length = Length.standard

    private enum Length: Int, CaseIterable {
        case short = 5, standard = 8, all = 1000

        var name: String { self == .all ? "All" : "\(rawValue)" }
    }

    private var pool: [Question] {
        LessonLibrary.all.filter { topic == nil || $0.category == topic }.map(\.question)
    }

    var body: some View {
        NavigationStack {
            Group {
                if let round {
                    if let question = round.current {
                        questionScreen(question, in: round)
                    } else {
                        results(of: round)
                    }
                } else {
                    setup
                }
            }
            .navigationTitle("Practice")
            .toolbar {
                if round?.current != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("End round") { round = nil }
                    }
                }
            }
            .navigationDestination(for: ComponentID.self) { id in
                LessonView(lesson: LessonLibrary.lesson(id))
            }
        }
    }

    private var setup: some View {
        let pool = pool
        let count = min(length.rawValue, pool.count)
        let missed = progress.missedQuestions
        return Form {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Which component fits?")
                        .font(.title2.bold())
                    Text("Questions about choosing the right component. You can start before you've done any lessons.")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
            }
            Section {
                Picker("Topic", selection: $topic) {
                    Text("Everything").tag(LessonCategory?.none)
                    ForEach(LessonCategory.allCases) { category in
                        Text(category.rawValue).tag(LessonCategory?.some(category))
                    }
                }
                // A topic this small is always asked in full.
                if pool.count > Length.standard.rawValue {
                    LabeledContent("Questions") {
                        Picker("Questions", selection: $length) {
                            ForEach(Length.allCases, id: \.self) { Text($0.name).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        .fixedSize()
                    }
                }
                Button("Start \(count) questions") {
                    round = QuizRound(from: pool, count: count)
                }
                .bold()
            }
            if !missed.isEmpty {
                Section {
                    Button("Review \(missed.count) missed \(missed.count == 1 ? "question" : "questions")") {
                        start(with: missed)
                    }
                } footer: {
                    Text("A question leaves this list once you answer it correctly.")
                }
            }
            if let last = progress.lastRound {
                Section("So far") {
                    LabeledContent("Last round", value: "\(last.score) of \(last.total)")
                    LabeledContent("Rounds finished", value: "\(progress.roundsFinished)")
                }
            }
        }
    }

    private func questionScreen(_ question: Question, in current: QuizRound) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ProgressView(value: Double(current.index), total: Double(current.questions.count)) {
                    Text("Question \(current.index + 1) of \(current.questions.count)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                QuestionCard(question: question, allowsRetry: false) { isCorrect in
                    round?.record(correct: isCorrect)
                    if isCorrect {
                        progress.passQuestion(question.id)
                    } else {
                        progress.missQuestion(question.id)
                    }
                }
                .id(question.id)

                if current.hasAnswered {
                    Button {
                        if current.isLast {
                            progress.finishRound(score: current.score, total: current.questions.count)
                        }
                        round?.advance()
                    } label: {
                        Text(current.isLast ? "See results" : "Next question")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
            .frame(maxWidth: 640)
            .padding()
            .frame(maxWidth: .infinity)
        }
    }

    private func results(of finished: QuizRound) -> some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(finished.score) of \(finished.questions.count)")
                        .font(.largeTitle.bold())
                    Text(finished.missed.isEmpty
                         ? "You got every one right."
                         : "The lessons below cover what you missed.")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
            }
            if !finished.missed.isEmpty {
                Section("Worth another look") {
                    ForEach(finished.missed) { id in
                        let lesson = LessonLibrary.lesson(id)
                        NavigationLink(value: id) {
                            Label(lesson.name, systemImage: lesson.symbol)
                        }
                    }
                }
            }
            Section {
                if !finished.missed.isEmpty {
                    Button("Retry what you missed") {
                        start(with: finished.missed.map { LessonLibrary.lesson($0).question })
                    }
                }
                Button("New round") { round = nil }
            }
        }
    }

    private func start(with questions: [Question]) {
        round = QuizRound(from: questions, count: questions.count)
    }
}

#Preview {
    PracticeView().environment(ProgressStore())
}
