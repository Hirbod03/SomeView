import SwiftUI

/// One component: play with it, read about it, then check you understood it.
struct LessonView: View {
    /// Where the end of the page can send you back to.
    private enum Part { case challenges, question }

    @Environment(ProgressStore.self) private var progress
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let lesson: Lesson
    let next: NextStep?
    /// A new value gives the demo a new identity, which resets its state.
    @State private var demoRun = 0
    @State private var isReadingDocs = false

    var body: some View {
        ScrollViewReader { page in
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    header

                    VStack(spacing: 12) {
                        challenges
                            .id(Part.challenges)
                        DemoView(id: lesson.id) { index in
                            withAnimation {
                                progress.completeChallenge(index, in: lesson.id)
                            }
                        }
                        .id(demoRun)
                        .environment(\.resetDemo) { demoRun += 1 }
                        .environment(\.demoFiles, [lesson.sample])
                    }

                    KeyPoint(title: "The key idea", text: lesson.keyIdea, pigment: lesson.category.pigment)
                    LessonSection(title: "Use it when") {
                        BulletList(items: lesson.useWhen, symbol: "checkmark", color: .green)
                            .card()
                    }
                    LessonSection(title: "Watch out when") {
                        BulletList(items: lesson.avoidWhen, symbol: "exclamationmark.triangle", color: .orange)
                            .card()
                    }
                    LessonSection(title: "Check yourself") {
                        QuestionCard(question: lesson.question, allowsRetry: true) { isCorrect in
                            if isCorrect { progress.passQuestion(lesson.question) }
                        }
                        .card()
                    }
                    .id(Part.question)

                    Button("Read Apple's documentation", systemImage: "book") { isReadingDocs = true }

                    if let next { NextStepButton(next: next, unfinished: unfinished(page)) }
                }
                .page()
            }
        }
        .background(.bench)
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(lesson.category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                SaveButton(id: lesson.id)
            }
        }
        .fullScreenCover(isPresented: $isReadingDocs) {
            SafariView(url: lesson.docURL).ignoresSafeArea()
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            SpecimenTile(lesson: lesson, size: 88)
            VStack(alignment: .leading, spacing: 4) {
                Text(lesson.name)
                    .font(.display(.title))
                    // Shrinks a name like NavigationStack instead of breaking the word.
                    .lineLimit(lesson.name.contains(" ") ? 2 : 1)
                    .minimumScaleFactor(0.5)
                    .accessibilityAddTraits(.isHeader)
                Text(lesson.summary)
                    .foregroundStyle(.secondary)
            }
            .frame(minHeight: 88)
        }
    }

    /// Small, because the demo they're about comes right after them.
    private var challenges: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Try this", systemImage: "hand.tap")
                .font(.subheadline.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            ForEach(lesson.challenges.indices, id: \.self) { index in
                let isDone = progress.isChallengeDone(index, in: lesson.id)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isDone ? Color.green : Color.secondary)
                        .accessibilityLabel(isDone ? "Done" : "To do")
                    Text(lesson.challenges[index])
                        .foregroundStyle(isDone ? .secondary : .primary)
                }
                .font(.subheadline)
                .accessibilityElement(children: .combine)
            }
        }
        .card(padding: 14)
        .sensoryFeedback(.success, trigger: progress.challengesDone(in: lesson)) { old, new in
            new > old
        }
    }

    private func unfinished(_ page: ScrollViewProxy) -> Unfinished? {
        let done = progress.challengesDone(in: lesson)
        let open = lesson.challenges.count - done
        let isQuestionOpen = progress.stepsDone(in: lesson) == done
        let parts = [open > 0 ? "\(open) \(open == 1 ? "challenge" : "challenges")" : nil,
                     isQuestionOpen ? "the question" : nil].compactMap { $0 }
        if parts.isEmpty { return nil }
        let goal = open > 0 ? Part.challenges : .question
        return Unfinished(text: parts.joined(separator: " and "),
                          button: open > 0 ? "Go to the challenges" : "Go to the question") {
            withAnimation(reduceMotion ? nil : .default) { page.scrollTo(goal, anchor: .top) }
        }
    }
}

/// Adds a lesson to the saved ones, or takes it out again.
struct SaveButton: View {
    @Environment(ProgressStore.self) private var progress
    let id: ComponentID

    var body: some View {
        let isSaved = progress.isSaved(id)
        Button(isSaved ? "Remove from Saved" : "Save lesson",
               systemImage: isSaved ? "bookmark.fill" : "bookmark") {
            progress.toggleSaved(id)
        }
    }
}

struct LessonSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.display(.title3))
                .accessibilityAddTraits(.isHeader)
            content
        }
    }
}

/// The one idea to take away from a page.
struct KeyPoint: View {
    let title: String
    let text: String
    let pigment: Pigment

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.display(.title3))
                .accessibilityAddTraits(.isHeader)
            Text(text)
                .font(.title3)
        }
        .card(pigment)
    }
}

private struct BulletList: View {
    let items: [String]
    let symbol: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: symbol)
                        .foregroundStyle(color)
                        .frame(width: 22)
                        .accessibilityHidden(true)
                    Text(item)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        LessonView(lesson: LessonLibrary.lesson(.button), next: nil)
    }
    .environment(ProgressStore())
}
