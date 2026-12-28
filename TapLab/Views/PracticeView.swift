import SwiftUI

/// Mixed questions, so you have to recall which component fits.
struct PracticeView: View {
    @Environment(ProgressStore.self) private var progress
    @State private var round: QuizRound?

    private let roundLength = 8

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
                    intro
                }
            }
            .navigationTitle("Practice")
            .navigationDestination(for: ComponentID.self) { id in
                LessonView(lesson: LessonLibrary.lesson(id))
            }
        }
    }

    private var intro: some View {
        ContentUnavailableView {
            Label("Which component fits?", systemImage: "checkmark.seal")
        } description: {
            Text("\(roundLength) questions about choosing the right component. You can start before you've done any lessons.")
        } actions: {
            Button("Start", action: start)
                .buttonStyle(.borderedProminent)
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
                    if isCorrect { progress.passQuestion(question.id) }
                }
                .id(question.id)

                if current.hasAnswered {
                    Button {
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
                Button("Practice again", action: start)
            }
        }
    }

    private func start() {
        round = QuizRound(from: LessonLibrary.all.map(\.question), count: roundLength)
    }
}

#Preview {
    PracticeView().environment(ProgressStore())
}
