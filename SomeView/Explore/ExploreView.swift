import SwiftUI

/// A real screen you can use as normal or take apart, piece by piece.
struct ExploreView: View {
    private enum Mode { case inspect, use }

    @Environment(ProgressStore.self) private var progress
    @State private var mode = Mode.inspect
    @State private var inspectedPart: CafePart?
    @State private var lessonToOpen: ComponentID?
    @State private var path: [ComponentID] = []

    private var foundCount: Int {
        CafePart.allCases.filter { progress.isInspected($0.rawValue) }.count
    }

    var body: some View {
        NavigationStack(path: $path) {
            Form {
                Section { hint }
                    .listRowBackground(Color.clear)
                    // Lines up with the rows below. Without it, the section's corners cut off the text.
                    .listRowInsets(EdgeInsets(top: 0, leading: 18, bottom: 0, trailing: 18))
                CafeView()
                    .environment(\.inspector, Inspector(isActive: mode == .inspect, inspect: inspect))
            }
            .listSectionSpacing(.compact)
            .onBench()
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("Mode", selection: $mode) {
                        Text("Inspect").tag(Mode.inspect)
                        Text("Use").tag(Mode.use)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 200)
                }
                ToolbarItem(placement: .topBarTrailing) { SettingsButton() }
            }
            .navigationDestination(for: ComponentID.self) { id in
                LessonView(lesson: LessonLibrary.lesson(id))
            }
            .sheet(item: $inspectedPart, onDismiss: openPendingLesson) { part in
                InspectorSheet(part: part) {
                    lessonToOpen = part.component
                    inspectedPart = nil
                }
                .presentationDetents([.medium, .large])
            }
        }
    }

    /// Scrolls with the page. Pinned above the tab bar, it would need a backdrop,
    /// which shows as a slab behind the bar's glass.
    private var hint: some View {
        let total = CafePart.allCases.count
        let text = switch mode {
        case .inspect where foundCount == total: "You've identified all \(total) components"
        case .inspect: "Tap any outlined part · \(foundCount) of \(total) found"
        case .use: "The screen works now. Switch to Inspect to see how it's built."
        }
        return VStack(alignment: .leading, spacing: 8) {
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if mode == .inspect {
                DotMeter(done: (0..<total).map { $0 < foundCount })
            }
        }
    }

    private func inspect(_ part: CafePart) {
        progress.markInspected(part.rawValue)
        inspectedPart = part
    }

    /// Waits for the sheet to close, because pushing while it closes can be dropped.
    private func openPendingLesson() {
        if let lessonToOpen {
            path.append(lessonToOpen)
        }
        lessonToOpen = nil
    }
}

private struct InspectorSheet: View {
    let part: CafePart
    let openLesson: () -> Void

    var body: some View {
        let lesson = LessonLibrary.lesson(part.component)
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 14) {
                    SpecimenTile(lesson: lesson, size: 64)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lesson.name).font(.display(.title2))
                        Text(lesson.summary).foregroundStyle(.secondary)
                    }
                }
                LessonSection(title: "Why it's here") {
                    Text(part.reason)
                }
                CodeBlock(code: part.code)
                Button(action: openLesson) {
                    Text("Play with this component")
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(.surface)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding(24)
        }
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    ExploreView().environment(ProgressStore())
}
