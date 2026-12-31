import SwiftUI

/// Shows a lesson, and swaps in the next one so Back always leaves the lessons.
struct LessonView: View {
    @State private var lesson: Lesson

    init(lesson: Lesson) {
        _lesson = State(initialValue: lesson)
    }

    var body: some View {
        LessonPage(lesson: lesson) { lesson = $0 }
            .id(lesson.id)
    }
}

/// One component: play with it, read about it, then check you understood it.
private struct LessonPage: View {
    @Environment(ProgressStore.self) private var progress
    let lesson: Lesson
    let open: (Lesson) -> Void
    /// A new value gives the demo a new identity, which resets its state.
    @State private var demoRun = 0
    @State private var isReadingDocs = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                header

                DemoView(id: lesson.id) { index in
                    withAnimation {
                        progress.completeChallenge(index, in: lesson.id)
                    }
                }
                .id(demoRun)
                .environment(\.resetDemo) { demoRun += 1 }

                challenges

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

                Button("Read Apple's documentation", systemImage: "book") { isReadingDocs = true }

                if let next = lesson.next {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Next: \(next.name)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Button { open(next) } label: {
                            Text("Next lesson")
                                .frame(maxWidth: .infinity)
                                .foregroundStyle(.surface)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }
                }
            }
            .page()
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
        .onAppear { progress.openLesson(lesson.id) }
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

    private var challenges: some View {
        LessonSection(title: "Try this") {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(lesson.challenges.indices, id: \.self) { index in
                    let isDone = progress.isChallengeDone(index, in: lesson.id)
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(isDone ? Color.green : Color.secondary)
                            .accessibilityLabel(isDone ? "Done" : "To do")
                        Text(lesson.challenges[index])
                            .foregroundStyle(isDone ? .secondary : .primary)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .card()
        }
        .sensoryFeedback(.success, trigger: progress.challengesDone(in: lesson)) { old, new in
            new > old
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
        LessonView(lesson: LessonLibrary.lesson(.button))
    }
    .environment(ProgressStore())
}
