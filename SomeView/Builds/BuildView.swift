import SwiftUI
import UIKit

/// A guide to building an app in Xcode, step by step.
///
/// The phone is beside the Mac while someone uses this, so the screen stays on.
struct BuildView: View {
    @Environment(ProgressStore.self) private var progress
    let project: BuildProject
    let next: NextStep?
    /// Steps the learner has opened or folded. Of the others, only the current one is open.
    @State private var isOpen: [Int: Bool] = [:]
    /// Moves VoiceOver along, because the button that was tapped folds away.
    @AccessibilityFocusState private var focus: Int?

    private var steps: [BuildContent.Step] { project.content.steps }
    private var done: [Bool] { steps.indices.map { progress.isBuildStepDone($0, of: project) } }
    /// The first step that isn't done, or nil once they all are.
    private var current: Int? { done.firstIndex(of: false) }

    var body: some View {
        let content = project.content
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    Text(content.title)
                        .font(.display(.title))
                        .accessibilityAddTraits(.isHeader)
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(content.brief, id: \.self) { Text($0) }
                    }

                    LessonSection(title: "What you'll make") { BuildResult(project: project) }

                    if let beforeYouStart = content.beforeYouStart {
                        KeyPoint(title: "Before you start", text: beforeYouStart, pigment: .basics)
                    }

                    LessonSection(title: "Steps") {
                        overview
                        ForEach(steps.indices, id: \.self) { index in
                            StepCard(step: steps[index], number: index + 1, isDone: done[index],
                                     isCurrent: index == current, isOpen: opening(of: index), focus: $focus) { isDone in
                                set(index, done: isDone, scroll: scroll)
                            }
                            .id(index)
                        }
                        NavigationLink { XcodeMessagesView() } label: {
                            Label("Look up a message from Xcode", systemImage: "exclamationmark.bubble")
                                .frame(minHeight: 44)
                        }
                    }

                    if !content.extras.isEmpty {
                        LessonSection(title: "Keep going") { extras(content.extras) }
                            .id(steps.count)
                    }

                    if let next { NextStepButton(next: next) }
                }
                .page()
            }
        }
        .background(.bench)
        .navigationTitle("Build \(project.number) of \(BuildProject.allCases.count)")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: done.filter { $0 }.count) { old, new in new > old }
        .modifier(StaysAwake())
    }

    private var overview: some View {
        HStack(spacing: 12) {
            DotMeter(done: done, next: current)
            Text(current == nil ? "All done" : "\(done.filter { $0 }.count) of \(done.count) done")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private func extras(_ ideas: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Once it works, change things and see what happens. Some ideas:")
            ForEach(ideas, id: \.self) { idea in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: "lightbulb")
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                    Text(idea)
                }
            }
        }
        .card()
    }

    private func opening(of index: Int) -> Binding<Bool> {
        Binding {
            isOpen[index] ?? (index == current)
        } set: {
            isOpen[index] = $0
        }
    }

    /// Folds a step that's done, and brings the next one to the top of the screen.
    private func set(_ index: Int, done isDone: Bool, scroll: ScrollViewProxy) {
        withAnimation {
            progress.setBuildStep(index, of: project, done: isDone)
            isOpen[index] = isDone ? nil : true
            guard isDone else { return }
            scroll.scrollTo(current ?? steps.count, anchor: .top)
        }
        if isDone { focus = current }
    }
}

/// One step, which folds down to its title.
private struct StepCard: View {
    let step: BuildContent.Step
    let number: Int
    let isDone: Bool
    let isCurrent: Bool
    @Binding var isOpen: Bool
    let focus: AccessibilityFocusState<Int?>.Binding
    let setDone: (Bool) -> Void

    @State private var hintsShown = 0

    private var status: String {
        isDone ? "Step \(number), done" : isCurrent ? "Step \(number), up next" : "Step \(number)"
    }

    var body: some View {
        DisclosureGroup(isExpanded: $isOpen) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(step.instructions, id: \.self) { Text($0) }
                }
                expected
                help
                checkOff
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 18)
        } label: {
            HStack(spacing: 12) {
                marker
                VStack(alignment: .leading, spacing: 2) {
                    Text(status)
                        .font(.footnote)
                        // The label of a disclosure group is tinted, and so is its secondary style.
                        .foregroundStyle(Color.secondary)
                    Text(step.title)
                        .font(.headline)
                        .foregroundStyle(Color.primary)
                }
                .multilineTextAlignment(.leading)
            }
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
            .accessibilityElement(children: .combine)
            .accessibilityFocused(focus, equals: number - 1)
        }
        .padding(.horizontal, 16)
        .background(.surface, in: .rect(cornerRadius: 20))
    }

    /// Like the markers on the path, where the next step has the color of the point of contact.
    private var marker: some View {
        Group {
            if isDone { Image(systemName: "checkmark") } else { Text("\(number)") }
        }
        .font(.subheadline.weight(.semibold))
        // The circle can't grow with the text.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .foregroundStyle(isDone ? Color.surface : isCurrent ? Color(hex: 0x2B1000) : Color.secondary)
        .frame(width: StepMarker.size, height: StepMarker.size)
        .background(isDone ? Color.accentColor : isCurrent ? .contact : .inset, in: .circle)
        .accessibilityHidden(true)
    }

    private var expected: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("What you should see", systemImage: "eye")
                .font(.subheadline.weight(.semibold))
            Text(step.check)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.inset, in: .rect(cornerRadius: 12))
    }

    /// From a nudge to the whole file, so learners can stop at what gets them going.
    private var help: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(0..<hintsShown, id: \.self) { index in
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hint \(index + 1) of \(step.hints.count)")
                        .font(.subheadline.weight(.semibold))
                    Text(step.hints[index])
                }
                .accessibilityElement(children: .combine)
            }
            VStack(alignment: .leading, spacing: 0) {
                if hintsShown < step.hints.count {
                    Button(hintsShown == 0 ? "Show a hint" : "Show another hint", systemImage: "lightbulb") {
                        withAnimation { hintsShown += 1 }
                    }
                    .frame(minHeight: 44)
                }
                if !step.files.isEmpty {
                    WholeFileButton(files: step.files)
                        .frame(minHeight: 44)
                }
            }
        }
    }

    @ViewBuilder
    private var checkOff: some View {
        if isDone {
            Button("Mark as not done", systemImage: "arrow.uturn.backward") { setDone(false) }
                .buttonStyle(.bordered)
                .controlSize(.large)
        } else {
            Button { setDone(true) } label: {
                Text("Mark as done")
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(.surface)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }
}

/// Keeps the screen on while the view is visible.
private struct StaysAwake: ViewModifier {
    /// One build can open from another, and the new page appears before the old one is gone.
    private static var pages: Set<UUID> = [] {
        didSet { UIApplication.shared.isIdleTimerDisabled = !pages.isEmpty }
    }

    @State private var id = UUID()

    func body(content: Content) -> some View {
        content
            .onAppear { Self.pages.insert(id) }
            .onDisappear { Self.pages.remove(id) }
    }
}

/// The finished app, running inside this one, so learners can see what they're making.
struct BuildResult: View {
    let project: BuildProject

    var body: some View {
        switch project {
        case .profileCard: ProfileCardResult()
        case .coffeeLogStart: CoffeeLogStartResult()
        case .coffeeLog: CoffeeLogResult()
        case .coffeeLogSaving: CoffeeLogSavingResult()
        case .rainCheck: RainCheckResult()
        case .coffeeLogPhotos: CoffeeLogPhotosResult()
        }
    }
}

#Preview {
    NavigationStack { BuildView(project: .profileCard, next: nil) }
        .environment(ProgressStore())
}
