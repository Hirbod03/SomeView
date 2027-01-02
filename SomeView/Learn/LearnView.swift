import SwiftUI

/// The first screen: what to do next, and the whole path below it.
struct LearnView: View {
    @Environment(ProgressStore.self) private var progress
    /// Stages the learner has opened or folded. The others follow their progress.
    @State private var isOpen: [PathStage.ID: Bool] = [:]

    var body: some View {
        let next = progress.nextStep
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if let next {
                        NextUpCard(step: next)
                    } else {
                        finished
                    }
                    ForEach(Array(LearningPath.stages.enumerated()), id: \.element.id) { index, stage in
                        StageCard(stage: stage, number: index + 1, next: next, isOpen: opening(of: stage, next: next))
                    }
                    StageCard(stage: LearningPath.alsoUseful, number: nil, next: nil,
                              isOpen: opening(of: LearningPath.alsoUseful, next: next))
                }
                .page()
            }
            .background(.bench)
            .navigationTitle("Learn")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { SettingsButton() }
            }
            .navigationDestination(for: PathStep.self) { step in
                StepView(step, next: LearningPath.step(after:))
            }
        }
    }

    private var finished: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("You've finished the path")
                .font(.display(.title2))
                .accessibilityAddTraits(.isHeader)
            Text("Practice mixes questions from every chapter and lesson. The lessons under Also useful are optional.")
        }
        .card(.basics)
    }

    /// The stage with the next step is open, until the learner decides otherwise.
    private func opening(of stage: PathStage, next: PathStep?) -> Binding<Bool> {
        Binding {
            isOpen[stage.id] ?? next.map(stage.steps.contains) ?? false
        } set: {
            isOpen[stage.id] = $0
        }
    }
}

/// The next step, with a button to start it.
private struct NextUpCard: View {
    @Environment(ProgressStore.self) private var progress
    let step: PathStep

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Specimen(id: step.picture, pigment: LessonLibrary.lesson(step.picture).category.pigment)
                .frame(height: 150)
            VStack(alignment: .leading, spacing: 14) {
                if !progress.hasStarted {
                    Text("For people who can already program, but are new to iOS. Start with how an app fits together, then build up to apps with many screens.")
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(progress.hasStarted ? "Up next" : "First step")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(step.title)
                        .font(.display(.title2))
                        .accessibilityAddTraits(.isHeader)
                    Text(step.summary)
                        .foregroundStyle(.secondary)
                }
                NavigationLink(value: step) {
                    Text(progress.hasStarted ? "Continue" : "Start")
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(.surface)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding(18)
        }
        .background(.surface)
        .clipShape(.rect(cornerRadius: 24))
    }
}

/// A stage that folds down to its title and one dot for each step.
private struct StageCard: View {
    @Environment(ProgressStore.self) private var progress
    let stage: PathStage
    /// Nil for the optional steps, which aren't a stage of the path.
    let number: Int?
    let next: PathStep?
    @Binding var isOpen: Bool

    var body: some View {
        let done = stage.steps.map(progress.isFinished)
        DisclosureGroup(isExpanded: $isOpen) {
            VStack(spacing: 0) {
                ForEach(stage.steps) { step in
                    NavigationLink(value: step) {
                        StepRow(title: step.title, summary: step.summary) {
                            StepMarker(step: step, isFinished: progress.isFinished(step), isNext: step == next)
                        }
                        .background(alignment: .leading) {
                            track(isFirst: step == stage.steps.first, isLast: step == stage.steps.last)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Text(number.map { "\($0). \(stage.title)" } ?? stage.title)
                    .font(.display(.title3))
                    .multilineTextAlignment(.leading)
                DotMeter(done: done, next: stage.steps.firstIndex { $0 == next })
            }
            .foregroundStyle(Color.primary)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityValue("\(done.filter { $0 }.count) of \(done.count) steps finished")
        }
        .padding(.horizontal, 16)
        .background(.surface, in: .rect(cornerRadius: 20))
    }

    /// The line that joins the markers.
    private func track(isFirst: Bool, isLast: Bool) -> some View {
        VStack(spacing: 0) {
            Rectangle().fill(isFirst ? .clear : Color.inset)
            Rectangle().fill(isLast ? .clear : Color.inset)
        }
        .frame(width: 4)
        .padding(.leading, StepMarker.size / 2 - 2)
    }
}

/// Shows the kind of step, or a checkmark once it's finished. The next step has
/// the color of the point of contact.
struct StepMarker: View {
    static let size = 34.0

    let step: PathStep
    let isFinished: Bool
    var isNext = false

    private var symbol: String {
        switch step.kind {
        case .read: "book"
        case .play: "hand.tap"
        case .takeApart: "square.dashed"
        case .build: "hammer"
        }
    }

    var body: some View {
        Image(systemName: isFinished ? "checkmark" : symbol)
            .font(.subheadline.weight(.semibold))
            // The circle can't grow with the text.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .foregroundStyle(isFinished ? Color.surface : isNext ? Color(hex: 0x2B1000) : Color.secondary)
            .frame(width: Self.size, height: Self.size)
            .background(isFinished ? Color.accentColor : isNext ? .contact : .inset, in: .circle)
            .accessibilityLabel("\(step.kind.rawValue)\(isFinished ? ", finished" : isNext ? ", up next" : "")")
    }
}

/// A row that leads to a page, with a marker in front.
struct StepRow<Marker: View>: View {
    let title: String
    let summary: String
    @ViewBuilder let marker: Marker

    var body: some View {
        HStack(spacing: 14) {
            marker
                .frame(width: StepMarker.size, height: StepMarker.size)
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
                // Large text needs the room more than the arrow does.
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 14)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    LearnView().environment(ProgressStore())
}
