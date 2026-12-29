import SwiftUI

/// The course on how iOS works. It comes before the components themselves.
struct BasicsView: View {
    private enum Route: Hashable {
        case chapter(BasicsChapter)
        case glossary
    }

    @Environment(ProgressStore.self) private var progress
    let onFinish: () -> Void
    @State private var path: [Route] = []

    private var finishedCount: Int {
        BasicsChapter.allCases.filter(progress.isFinished).count
    }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("How iOS works")
                            .font(.title2.bold())
                        Text("You already know how to program. These short chapters explain how an iPhone app fits together, before you meet its components one by one.")
                            .foregroundStyle(.secondary)
                        ProgressView(value: Double(finishedCount), total: Double(BasicsChapter.allCases.count)) {
                            Text("\(finishedCount) of \(BasicsChapter.allCases.count) chapters finished")
                                .font(.subheadline)
                        }
                    }
                    .padding(.vertical, 6)
                }
                section("The big picture", chapters: BasicsChapter.bigPicture)
                section("Into code", chapters: BasicsChapter.intoCode)
                Section("Look it up") {
                    NavigationLink(value: Route.glossary) {
                        row(symbol: "text.magnifyingglass", title: "iOS lingo",
                            summary: "Common terms, in plain words.")
                    }
                }
            }
            .navigationTitle("Basics")
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .chapter(let chapter):
                    ChapterView(chapter: chapter, onNext: { advance(from: chapter) })
                        .id(chapter)
                case .glossary:
                    GlossaryView()
                }
            }
        }
    }

    private func section(_ title: String, chapters: [BasicsChapter]) -> some View {
        Section(title) {
            ForEach(chapters) { chapter in
                NavigationLink(value: Route.chapter(chapter)) {
                    row(symbol: chapter.content.symbol, title: "\(chapter.number). \(chapter.content.title)",
                        summary: chapter.content.summary, isFinished: progress.isFinished(chapter))
                }
            }
        }
    }

    private func row(symbol: String, title: String, summary: String, isFinished: Bool = false) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            if isFinished {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .accessibilityLabel("Finished")
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }

    /// Swaps in the next chapter, so Back always returns to the list.
    private func advance(from chapter: BasicsChapter) {
        if let next = chapter.next {
            path = [.chapter(next)]
        } else {
            path = []
            onFinish()
        }
    }
}

private struct ChapterView: View {
    @Environment(ProgressStore.self) private var progress
    let chapter: BasicsChapter
    let onNext: () -> Void

    var body: some View {
        let content = chapter.content
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text(content.title)
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                paragraphs(content.intro)

                VStack(alignment: .leading, spacing: 12) {
                    Label(content.tryThis, systemImage: "hand.tap")
                        .font(.subheadline.weight(.semibold))
                    ChapterFigure(chapter: chapter)
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(Color(.separator))
                        }
                }

                paragraphs(content.details)

                if let code = content.code {
                    LessonSection(title: "In code") { CodeBlock(code: code) }
                }
                LessonSection(title: "Remember") { Text(content.takeaway) }
                LessonSection(title: "Check yourself") {
                    QuestionCard(question: content.check, allowsRetry: true) { isCorrect in
                        if isCorrect { progress.finishChapter(chapter) }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(chapter.next.map { "Next: \($0.content.title)" }
                         ?? "Next: take a real screen apart in Explore")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Button(action: onNext) {
                        Text(chapter.next == nil ? "Go to Explore" : "Next chapter")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
            .frame(maxWidth: 640, alignment: .leading)
            .padding()
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Chapter \(chapter.number) of \(BasicsChapter.allCases.count)")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func paragraphs(_ texts: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(texts, id: \.self) { Text($0) }
        }
    }
}

#Preview {
    BasicsView {}.environment(ProgressStore())
}
