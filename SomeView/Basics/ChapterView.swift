import SwiftUI

/// One short chapter: read, try the figure, then answer a question.
struct ChapterView: View {
    @Environment(ProgressStore.self) private var progress
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let question = "question"
    let chapter: BasicsChapter
    let next: NextStep?

    var body: some View {
        let content = chapter.content
        ScrollViewReader { page in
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
                        QuestionCard(question: chapter.question, allowsRetry: true) { isCorrect in
                            progress.answer(chapter.question, correct: isCorrect)
                        }
                        .card()
                    }
                    .id(question)

                    if let next { NextStepButton(next: next, unfinished: unfinished(page)) }
                }
                .page()
            }
        }
        .background(.bench)
        .navigationTitle("Chapter \(chapter.number) of \(BasicsChapter.allCases.count)")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// The next chapter is one tap away, and it's easy to miss that this one isn't finished.
    private func unfinished(_ page: ScrollViewProxy) -> Unfinished? {
        if progress.isFinished(chapter) { return nil }
        return Unfinished(text: "the question", button: "Go to the question") {
            withAnimation(reduceMotion ? nil : .default) { page.scrollTo(question, anchor: .top) }
        }
    }

    private func paragraphs(_ texts: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(texts, id: \.self) { Text($0) }
        }
    }
}

#Preview {
    NavigationStack { ChapterView(chapter: .system, next: nil) }
        .environment(ProgressStore())
}
