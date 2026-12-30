import SwiftUI

private enum LessonFilter: String, CaseIterable, Identifiable {
    case all = "All lessons"
    case saved = "Saved"
    case toDo = "Not mastered yet"
    case mastered = "Mastered"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .all: "square.grid.2x2"
        case .saved: "bookmark"
        case .toDo: "circle.dashed"
        case .mastered: "checkmark.circle"
        }
    }

    /// Shown when the filter leaves nothing to list.
    var emptyMessage: String {
        switch self {
        case .all: ""
        case .saved: "Swipe a lesson in the list, or tap the bookmark at the top of its page, to save it."
        case .toDo: "You've mastered every lesson."
        case .mastered: "Finish a lesson's challenges and answer its question to master it."
        }
    }
}

/// The browsable list of every lesson.
struct CatalogView: View {
    @Environment(ProgressStore.self) private var progress
    @State private var query = ""
    @State private var filter = LessonFilter.all

    private func isIncluded(_ lesson: Lesson) -> Bool {
        switch filter {
        case .all: true
        case .saved: progress.isSaved(lesson.id)
        case .toDo: !progress.isMastered(lesson)
        case .mastered: progress.isMastered(lesson)
        }
    }

    private var masteredCount: Int {
        LessonLibrary.all.filter(progress.isMastered).count
    }

    var body: some View {
        let results = LessonLibrary.all.filter { isIncluded($0) && $0.matches(query) }
        NavigationStack {
            List {
                if query.isEmpty && filter == .all {
                    Section {
                        ProgressView(value: Double(masteredCount), total: Double(LessonLibrary.all.count)) {
                            Text("\(masteredCount) of \(LessonLibrary.all.count) mastered")
                                .font(.subheadline)
                        }
                        .padding(.vertical, 4)
                        if let lesson = progress.suggestedLesson {
                            NavigationLink(value: lesson.id) {
                                Label {
                                    Text("\(progress.stepsDone(in: lesson) > 0 ? "Continue with" : "Start with") \(lesson.name)")
                                } icon: {
                                    Image(systemName: "play.circle.fill")
                                }
                            }
                        }
                    }
                }
                ForEach(LessonCategory.allCases) { category in
                    let lessons = results.filter { $0.category == category }
                    if !lessons.isEmpty {
                        Section(category.rawValue) {
                            ForEach(lessons) { lesson in
                                NavigationLink(value: lesson.id) {
                                    LessonRow(lesson: lesson)
                                }
                                .swipeActions {
                                    SaveButton(id: lesson.id)
                                        .tint(.accentColor)
                                }
                            }
                        }
                    }
                }
            }
            .overlay {
                if results.isEmpty {
                    if query.isEmpty {
                        ContentUnavailableView(filter == .toDo ? "All done" : "No \(filter.rawValue.lowercased()) lessons",
                                               systemImage: filter.symbol,
                                               description: Text(filter.emptyMessage))
                    } else {
                        ContentUnavailableView.search(text: query)
                    }
                }
            }
            .navigationTitle(filter == .all ? "Components" : filter.rawValue)
            .navigationDestination(for: ComponentID.self) { id in
                LessonView(lesson: LessonLibrary.lesson(id))
            }
            .searchable(text: $query, prompt: "Try “switch” or “dropdown”")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Menu {
                        Picker("Show", selection: $filter) {
                            ForEach(LessonFilter.allCases) { filter in
                                Label(filter.rawValue, systemImage: filter.symbol).tag(filter)
                            }
                        }
                    } label: {
                        Label("Filter", systemImage: filter == .all
                              ? "line.3.horizontal.decrease.circle"
                              : "line.3.horizontal.decrease.circle.fill")
                    }
                    .accessibilityValue(filter.rawValue)
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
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
            if progress.isSaved(lesson.id) {
                Image(systemName: "bookmark.fill")
                    .font(.footnote)
                    .foregroundStyle(.tint)
                    .accessibilityLabel("Saved")
            }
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
