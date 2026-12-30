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
        case .saved: "Touch and hold a lesson, or tap the bookmark at the top of its page, to save it."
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
    /// Grows with the text, so large text gets one wide column.
    @ScaledMetric private var cardWidth = 150.0

    /// Offers a way out, because it's easy to forget that a filter is on.
    private var nothingInFilter: some View {
        ContentUnavailableView {
            if query.isEmpty {
                Label(filter == .toDo ? "All done" : "No \(filter.rawValue.lowercased()) lessons",
                      systemImage: filter.symbol)
            } else {
                Label("No results in “\(filter.rawValue)”", systemImage: "magnifyingglass")
            }
        } description: {
            Text(query.isEmpty ? filter.emptyMessage : "Nothing here matches “\(query)”.")
        } actions: {
            Button(query.isEmpty ? "Show all lessons" : "Search all lessons") { filter = .all }
        }
    }

    private func isIncluded(_ lesson: Lesson) -> Bool {
        switch filter {
        case .all: true
        case .saved: progress.isSaved(lesson.id)
        case .toDo: !progress.isMastered(lesson)
        case .mastered: progress.isMastered(lesson)
        }
    }

    var body: some View {
        let results = LessonLibrary.all.filter { isIncluded($0) && $0.matches(query) }
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    if query.isEmpty && filter == .all {
                        CatalogHeader()
                    }
                    ForEach(LessonCategory.allCases) { category in
                        let lessons = results.filter { $0.category == category }
                        if !lessons.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(category.rawValue)
                                    .font(.display(.title3))
                                    .accessibilityAddTraits(.isHeader)
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: cardWidth), spacing: 12)], spacing: 12) {
                                    ForEach(lessons) { LessonCard(lesson: $0) }
                                }
                            }
                        }
                    }
                }
                .page(maxWidth: 1000)
            }
            .background(.bench)
            .overlay {
                if results.isEmpty {
                    if filter == .all {
                        ContentUnavailableView.search(text: query)
                    } else {
                        nothingInFilter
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
                    SettingsButton()
                }
            }
        }
    }
}

/// Overall progress, and the lesson to open next.
private struct CatalogHeader: View {
    @Environment(ProgressStore.self) private var progress

    var body: some View {
        let mastered = LessonLibrary.all.map(progress.isMastered)
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text("\(mastered.filter { $0 }.count) of \(mastered.count) mastered")
                    .font(.subheadline)
                DotMeter(done: mastered, next: LessonLibrary.all.firstIndex { $0.id == progress.suggestedLesson?.id })
            }
            if let lesson = progress.suggestedLesson {
                NavigationLink(value: lesson.id) {
                    suggestion(lesson)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func suggestion(_ lesson: Lesson) -> some View {
        VStack(spacing: 0) {
            Specimen(id: lesson.id, pigment: lesson.category.pigment)
                .frame(height: 190)
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(progress.stepsDone(in: lesson) > 0 ? "Continue with" : "Start with")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(lesson.name)
                        .font(.display(.title2))
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.title3.bold())
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
            }
            .padding(18)
        }
        .background(.surface)
        .clipShape(.rect(cornerRadius: 24))
        .accessibilityElement(children: .combine)
    }
}

private struct LessonCard: View {
    @Environment(ProgressStore.self) private var progress
    let lesson: Lesson

    var body: some View {
        NavigationLink(value: lesson.id) {
            VStack(alignment: .leading, spacing: 0) {
                Specimen(id: lesson.id, pigment: lesson.category.pigment)
                    .aspectRatio(4 / 3, contentMode: .fit)
                    // Or a taller neighbor makes it shrink away from the card's edge.
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(lesson.name)
                        .font(.headline)
                    Text(lesson.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    status
                }
                .padding(12)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(.surface)
            .clipShape(.rect(cornerRadius: 20))
            .contentShape(.contextMenuPreview, .rect(cornerRadius: 20))
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .contextMenu { SaveButton(id: lesson.id) }
        .accessibilityAction(named: progress.isSaved(lesson.id) ? "Remove from Saved" : "Save lesson") {
            progress.toggleSaved(lesson.id)
        }
    }

    private var status: some View {
        let done = progress.stepsDone(in: lesson)
        let total = progress.stepsTotal(in: lesson)
        return HStack(spacing: 6) {
            if done == total {
                Label("Mastered", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.tint)
            } else {
                HStack(spacing: 5) {
                    ForEach(0..<total, id: \.self) { step in
                        Circle()
                            .fill(step < done ? Color.accentColor : Color(.systemFill))
                            .frame(width: 8, height: 8)
                    }
                }
                .accessibilityElement()
                .accessibilityLabel(done > 0 ? "\(done) of \(total) steps done" : "Not started")
            }
            Spacer(minLength: 0)
            if progress.isSaved(lesson.id) {
                Image(systemName: "bookmark.fill")
                    .foregroundStyle(.tint)
                    .accessibilityLabel("Saved")
            }
        }
        .font(.footnote.weight(.medium))
        .frame(minHeight: 18)
    }
}

#Preview {
    CatalogView().environment(ProgressStore())
}
