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
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    header
                    section("The big picture", chapters: BasicsChapter.bigPicture)
                    section("Into code", chapters: BasicsChapter.intoCode)
                    LessonSection(title: "Look it up") {
                        NavigationLink(value: Route.glossary) {
                            row(title: "iOS lingo", summary: "Common terms, in plain words.") {
                                Image(systemName: "text.magnifyingglass")
                                    .foregroundStyle(.tint)
                                    .accessibilityHidden(true)
                            }
                        }
                        .buttonStyle(.plain)
                        .card(padding: 0)
                    }
                }
                .page()
            }
            .background(.bench)
            .navigationTitle("Basics")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { SettingsButton() }
            }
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

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            SwitchBoard(done: BasicsChapter.allCases.map(progress.isFinished))
            Text("How iOS works")
                .font(.display(.title2))
                .accessibilityAddTraits(.isHeader)
            Text("You already know how to program. These short chapters explain how an iPhone app fits together, before you meet its components one by one.")
            Text("\(finishedCount) of \(BasicsChapter.allCases.count) chapters finished")
                .font(.subheadline.weight(.semibold))
        }
        .card(.basics)
    }

    private func section(_ title: String, chapters: [BasicsChapter]) -> some View {
        LessonSection(title: title) {
            VStack(spacing: 0) {
                ForEach(chapters) { chapter in
                    NavigationLink(value: Route.chapter(chapter)) {
                        row(title: chapter.content.title, summary: chapter.content.summary) {
                            number(of: chapter)
                        }
                        .background(alignment: .leading) {
                            track(isFirst: chapter == chapters.first, isLast: chapter == chapters.last)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .card(padding: 0)
        }
    }

    private func row(title: String, summary: String, @ViewBuilder marker: () -> some View) -> some View {
        HStack(spacing: 14) {
            marker()
                .font(.headline)
                .frame(width: Self.markerSize, height: Self.markerSize)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Self.rowPadding)
        .padding(.vertical, 14)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    private static let markerSize = 34.0
    private static let rowPadding = 16.0

    /// Filled in once the chapter is finished. The next chapter to read has the color of the point of contact.
    private func number(of chapter: BasicsChapter) -> some View {
        let isFinished = progress.isFinished(chapter)
        let isNext = chapter == BasicsChapter.allCases.first { !progress.isFinished($0) }
        return Text("\(chapter.number)")
            // The circle can't grow with the text.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .foregroundStyle(isFinished ? Color.surface : isNext ? Color(hex: 0x2B1000) : Color.secondary)
            .frame(width: Self.markerSize, height: Self.markerSize)
            .background(isFinished ? Color.accentColor : isNext ? .contact : .inset, in: .circle)
            .accessibilityLabel("Chapter \(chapter.number)\(isFinished ? ", finished" : isNext ? ", up next" : "")")
    }

    /// The line that joins the numbers of a section.
    private func track(isFirst: Bool, isLast: Bool) -> some View {
        VStack(spacing: 0) {
            Rectangle().fill(isFirst ? .clear : Color.inset)
            Rectangle().fill(isLast ? .clear : Color.inset)
        }
        .frame(width: 4)
        .padding(.leading, Self.rowPadding + Self.markerSize / 2 - 2)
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

/// One switch per chapter, turned on when it's finished.
private struct SwitchBoard: View {
    let done: [Bool]

    var body: some View {
        let next = done.firstIndex(of: false)
        LazyVGrid(columns: Array(repeating: GridItem(spacing: 10), count: 3), spacing: 10) {
            ForEach(done.indices, id: \.self) { index in
                Capsule()
                    .fill(done[index] ? Pigment.basics.tint : Pigment.basics.shade)
                    .frame(height: 40)
                    .overlay(alignment: done[index] ? .trailing : .leading) {
                        Circle()
                            .fill(done[index] || index == next ? Color.white : Pigment.basics.field)
                            .overlay {
                                if index == next {
                                    Circle().fill(Color.contact).padding(9)
                                }
                            }
                            .padding(5)
                    }
            }
        }
        .accessibilityHidden(true)
    }
}

private struct ChapterView: View {
    @Environment(ProgressStore.self) private var progress
    let chapter: BasicsChapter
    let onNext: () -> Void

    var body: some View {
        let content = chapter.content
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                Text(content.title)
                    .font(.display(.title))
                    .accessibilityAddTraits(.isHeader)
                paragraphs(content.intro)

                VStack(alignment: .leading, spacing: 12) {
                    Label(content.tryThis, systemImage: "hand.tap")
                        .font(.subheadline.weight(.semibold))
                    ChapterFigure(chapter: chapter)
                        .frame(maxWidth: .infinity)
                        .card()
                }

                paragraphs(content.details)

                if let code = content.code {
                    LessonSection(title: "In code") {
                        CodeBlock(code: code).card(padding: 0)
                    }
                }
                KeyPoint(title: "Remember", text: content.takeaway, pigment: .basics)
                LessonSection(title: "Check yourself") {
                    QuestionCard(question: content.check, allowsRetry: true) { isCorrect in
                        if isCorrect { progress.finishChapter(chapter) }
                    }
                    .card()
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(chapter.next.map { "Next: \($0.content.title)" }
                         ?? "Next: take a real screen apart in Explore")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Button(action: onNext) {
                        Text(chapter.next == nil ? "Go to Explore" : "Next chapter")
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(.surface)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
            .page()
        }
        .background(.bench)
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
