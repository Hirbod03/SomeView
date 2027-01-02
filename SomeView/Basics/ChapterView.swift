import SwiftUI

/// One short chapter: read, try the figure, then answer a question.
struct ChapterView: View {
    @Environment(ProgressStore.self) private var progress
    let chapter: BasicsChapter
    let next: NextStep?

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
                    QuestionCard(question: chapter.question, allowsRetry: true) { isCorrect in
                        progress.answer(chapter.question, correct: isCorrect)
                    }
                    .card()
                }

                if let next { NextStepButton(next: next) }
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
    NavigationStack { ChapterView(chapter: .system, next: nil) }
        .environment(ProgressStore())
}
