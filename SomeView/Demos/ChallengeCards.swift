import SwiftUI

// Shared pieces for the challenges that need some thought: a picture to match,
// and a question to answer before trying something.

extension View {
    /// Puts a challenge above the live component, so nothing comes between the component, its code
    /// and its settings. They're used together, and have to fit on the screen together.
    func challenge<Challenge: View>(@ViewBuilder _ challenge: () -> Challenge) -> some View {
        VStack(spacing: 16) {
            challenge()
            Divider()
            self
                .frame(maxWidth: .infinity, minHeight: 76)
        }
    }
}

/// A small picture of how the live component should end up looking.
/// Draw it with the same views, as wide as the live component.
struct TargetPicture<Picture: View>: View {
    private let scale = 0.6

    /// What the picture shows, for people who can't see it.
    let description: String
    let isMatched: Bool
    /// Shown once it matches: what made the difference.
    let explanation: String
    @ViewBuilder let picture: Picture

    var body: some View {
        VStack(spacing: 20) {
            ChallengeText(title: isMatched ? "It matches" : "Match this picture",
                          text: isMatched ? explanation : "Change the settings until the demo below looks the same.")
            Miniature(scale: scale) {
                picture
                    .scaleEffect(scale, anchor: .topLeading)
            }
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.inset)
                    .padding(-10)
            }
            .padding(.bottom, 10)
            .accessibilityElement()
            .accessibilityLabel("Picture: \(description)")
        }
        .onChange(of: isMatched) {
            if isMatched { announce("It matches. \(explanation)") }
        }
    }
}

/// Lets its content use the full width, and takes up only the space it needs at a smaller scale.
/// That way a line of text breaks at the same word as in the original.
private struct Miniature: Layout {
    let scale: Double

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let size = contentSize(proposal.width, subviews)
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let size = contentSize(proposal.width, subviews)
        for subview in subviews {
            subview.place(at: bounds.origin, proposal: ProposedViewSize(size))
        }
    }

    private func contentSize(_ width: CGFloat?, _ subviews: Subviews) -> CGSize {
        subviews.first?.sizeThatFits(ProposedViewSize(width: width, height: nil)) ?? .zero
    }
}

/// Asks what will happen, and shows how to find out once someone has committed to an answer.
/// A wrong answer is fine, because trying it is what completes the challenge.
struct Prediction<Tool: View>: View {
    let question: String
    let choices: [String]
    let answer: String
    /// What they chose. It can't be changed afterwards, except by resetting the demo.
    @Binding var choice: String?
    /// How to try it. It can change along the way, one step at a time.
    let instruction: String
    /// What happened, once they've tried it.
    let outcome: String?
    /// Something needed to try it, if the demo doesn't have it already.
    @ViewBuilder let tool: Tool

    private var title: String {
        guard outcome != nil else { return "Now try it" }
        return choice == answer ? "You were right" : "Not what you predicted"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let choice {
                ChallengeText(title: title, text: outcome ?? instruction)
                tool
                Caption("You predicted: \(choice)")
            } else {
                ChallengeText(title: "Predict first", text: question)
                ForEach(choices, id: \.self) { option in
                    Button {
                        choice = option
                    } label: {
                        Text(option)
                            .multilineTextAlignment(.leading)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .background(.inset, in: .rect(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        // The answers go away once one is chosen, so say what comes next.
        .onChange(of: choice) {
            if choice != nil { announce(instruction) }
        }
        .onChange(of: outcome) {
            if let outcome { announce("\(title). \(outcome)") }
        }
    }
}

extension Prediction where Tool == EmptyView {
    init(question: String, choices: [String], answer: String, choice: Binding<String?>, instruction: String, outcome: String?) {
        self.init(question: question, choices: choices, answer: answer, choice: choice,
                  instruction: instruction, outcome: outcome) { EmptyView() }
    }
}

private struct ChallengeText: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Has VoiceOver read something that appeared away from where the person is.
private func announce(_ text: String) {
    AccessibilityNotification.Announcement(text).post()
}
