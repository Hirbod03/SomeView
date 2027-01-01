import SwiftUI

/// Shows a step of any kind, and swaps in the next one so Back always returns to
/// where the learner came from.
struct StepView: View {
    @State private var step: PathStep
    private let next: (PathStep) -> PathStep?

    /// Without `next`, the page doesn't offer another step.
    init(_ step: PathStep, next: @escaping (PathStep) -> PathStep? = { _ in nil }) {
        _step = State(initialValue: step)
        self.next = next
    }

    var body: some View {
        let next = next(step).map { following in
            NextStep(step: following) { step = following }
        }
        Group {
            switch step {
            case .chapter(let chapter): ChapterView(chapter: chapter, next: next)
            case .lesson(let id): LessonView(lesson: LessonLibrary.lesson(id), next: next)
            case .cafe: CafeStepView(next: next)
            case .build(let project): BuildView(project: project, next: next)
            }
        }
        // A new page, which starts at the top.
        .id(step)
    }
}

/// The step after the one on screen, and how to open it.
struct NextStep {
    let step: PathStep
    let open: () -> Void
}

/// Ends a step's page.
struct NextStepButton: View {
    let next: NextStep

    private var title: String {
        switch next.step.kind {
        case .read: "Next chapter"
        case .play: "Next lesson"
        case .takeApart: "Open the café"
        case .build: "Start building"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Next: \(next.step.title)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Button(action: next.open) {
                Text(title)
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(.surface)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }
}
