import SwiftUI

/// A multiple-choice question that explains the answer once you've chosen.
/// Give it `.id(question.id)` when the question can change, so its state resets.
struct QuestionCard: View {
    let question: Question
    let allowsRetry: Bool
    let onAnswer: (Bool) -> Void

    @State private var choices: [String]
    @State private var selection: String?

    init(question: Question, allowsRetry: Bool, onAnswer: @escaping (Bool) -> Void) {
        self.question = question
        self.allowsRetry = allowsRetry
        self.onAnswer = onAnswer
        _choices = State(initialValue: question.choices.shuffled())
    }

    private var isCorrect: Bool { selection == question.answer }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question.prompt)
                .fixedSize(horizontal: false, vertical: true)

            if let code = question.code {
                CodeBlock(code: code)
            }

            ForEach(choices, id: \.self) { choice in
                Button {
                    selection = choice
                    onAnswer(choice == question.answer)
                } label: {
                    HStack {
                        Text(choice)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        mark(for: choice)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity)
                    .background(.inset, in: .rect(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(borderColor(for: choice), lineWidth: 2)
                    }
                }
                .buttonStyle(.plain)
                .allowsHitTesting(selection == nil)
            }

            if selection != nil {
                VStack(alignment: .leading, spacing: 6) {
                    Text(isCorrect ? "Correct" : "Not quite")
                        .font(.headline)
                    if isCorrect || !allowsRetry {
                        Text(question.explanation)
                            .foregroundStyle(.secondary)
                    }
                    if !isCorrect && allowsRetry {
                        // Bordered, because an accent color can be as gray as the text around it.
                        Button("Try again") { selection = nil }
                            .buttonStyle(.bordered)
                    }
                }
                .padding(.top, 4)
            }
        }
        .animation(.default, value: selection)
        .sensoryFeedback(trigger: selection) { _, new in
            new == nil ? nil : isCorrect ? .success : .error
        }
    }

    /// When a retry is possible, don't give the right answer away.
    private func revealsAnswer(_ choice: String) -> Bool {
        choice == question.answer && selection != nil && (isCorrect || !allowsRetry)
    }

    @ViewBuilder
    private func mark(for choice: String) -> some View {
        if revealsAnswer(choice) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .accessibilityLabel("Correct answer")
        } else if choice == selection {
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(.red)
                .accessibilityLabel("Your answer, incorrect")
        }
    }

    private func borderColor(for choice: String) -> Color {
        if revealsAnswer(choice) { return .green }
        return choice == selection ? .red : .clear
    }
}
