import SwiftUI

/// The browsable list of every lesson.
struct CatalogView: View {
    @Environment(ProgressStore.self) private var progress
    @State private var query = ""
    @State private var isConfirmingReset = false

    private var hasResults: Bool {
        LessonLibrary.all.contains { $0.matches(query) }
    }

    private var masteredCount: Int {
        LessonLibrary.all.filter(progress.isMastered).count
    }

    var body: some View {
        NavigationStack {
            List {
                if query.isEmpty {
                    Section {
                        ProgressView(value: Double(masteredCount), total: Double(LessonLibrary.all.count)) {
                            Text("\(masteredCount) of \(LessonLibrary.all.count) mastered")
                                .font(.subheadline)
                        }
                        .padding(.vertical, 4)
                    }
                }
                ForEach(LessonCategory.allCases) { category in
                    let lessons = LessonLibrary.lessons(in: category, matching: query)
                    if !lessons.isEmpty {
                        Section(category.rawValue) {
                            ForEach(lessons) { lesson in
                                NavigationLink(value: lesson.id) {
                                    LessonRow(lesson: lesson)
                                }
                            }
                        }
                    }
                }
            }
            .overlay {
                if !hasResults {
                    ContentUnavailableView.search(text: query)
                }
            }
            .navigationTitle("Components")
            .navigationDestination(for: ComponentID.self) { id in
                LessonView(lesson: LessonLibrary.lesson(id))
            }
            .searchable(text: $query, prompt: "Try “switch” or “dropdown”")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Reset Progress", systemImage: "arrow.counterclockwise", role: .destructive) {
                            isConfirmingReset = true
                        }
                    } label: {
                        Label("More", systemImage: "ellipsis.circle")
                    }
                }
            }
            .alert("Reset all progress?", isPresented: $isConfirmingReset) {
                Button("Reset", role: .destructive) { progress.reset() }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Your finished chapters, challenges, answers and discoveries will be cleared.")
            }
        }
    }
}

private struct LessonRow: View {
    @Environment(ProgressStore.self) private var progress
    let lesson: Lesson

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: lesson.symbol)
                .font(.title3)
                .foregroundStyle(lesson.category.color)
                .frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(lesson.name).font(.headline)
                Text(lesson.summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            status
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var status: some View {
        let done = progress.stepsDone(in: lesson)
        let total = progress.stepsTotal(in: lesson)
        if done == total {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .accessibilityLabel("Mastered")
        } else if done > 0 {
            Text("\(done)/\(total)")
                .font(.footnote.monospacedDigit())
                .foregroundStyle(.secondary)
                .accessibilityLabel("\(done) of \(total) steps done")
        }
    }
}

extension LessonCategory {
    var color: Color {
        switch self {
        case .actions: .orange
        case .input: .teal
        case .display: .pink
        case .layout: .blue
        case .navigation: .green
        }
    }
}

#Preview {
    CatalogView().environment(ProgressStore())
}
