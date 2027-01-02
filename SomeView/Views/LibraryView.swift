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

/// Everything in the app, to look up in any order.
struct LibraryView: View {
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

    private enum Guide { case chapters, builds, messages, lingo }

    private static let pages = BasicsChapter.allCases.map(PathStep.chapter) + [.cafe]
        + BuildProject.allCases.map(PathStep.build)

    private var isBrowsing: Bool {
        filter == .all && query.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// Everything that isn't about one component.
    private var guides: some View {
        VStack(spacing: 0) {
            NavigationLink(value: Guide.chapters) {
                StepRow(title: "Chapters", summary: "How iOS and SwiftUI work, in \(BasicsChapter.allCases.count) short reads.") { guideSymbol("book") }
            }
            NavigationLink(value: PathStep.cafe) {
                StepRow(title: "The café", summary: PathStep.cafe.summary) { guideSymbol("square.dashed") }
            }
            NavigationLink(value: Guide.builds) {
                StepRow(title: "Builds", summary: "Apps to make yourself, in Xcode.") { guideSymbol("hammer") }
            }
            NavigationLink(value: Guide.messages) {
                StepRow(title: "Xcode's messages", summary: "What they mean, and what to do.") { guideSymbol("exclamationmark.bubble") }
            }
            NavigationLink(value: Guide.lingo) {
                StepRow(title: "iOS lingo", summary: "Common terms, in plain words.") { guideSymbol("text.magnifyingglass") }
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .card(padding: 0)
    }

    private func guideSymbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.headline)
            // The space for it can't grow with the text.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .foregroundStyle(.tint)
            .accessibilityHidden(true)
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
        // The filters are about lessons, and without a search these have their own pages.
        let searchesAll = filter == .all && !isBrowsing
        let pages = searchesAll ? Self.pages.filter { $0.matches(query) } : []
        let messages = searchesAll ? XcodeMessages.groups(matching: query).flatMap(\.messages) : []
        let terms = searchesAll ? Glossary.groups(matching: query).flatMap(\.terms) : []
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    if isBrowsing { guides }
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
                    if !pages.isEmpty {
                        LessonSection(title: "Chapters, the café and builds") { StepList(steps: pages) }
                    }
                    if !messages.isEmpty {
                        LessonSection(title: "Xcode's messages") { MessageList(messages: messages) }
                    }
                    if !terms.isEmpty {
                        LessonSection(title: "iOS lingo") { TermList(terms: terms) }
                    }
                }
                .page(maxWidth: 1000)
            }
            .background(.bench)
            .overlay {
                if results.isEmpty && pages.isEmpty && messages.isEmpty && terms.isEmpty {
                    if filter == .all {
                        ContentUnavailableView.search(text: query)
                    } else {
                        nothingInFilter
                    }
                }
            }
            .navigationTitle(filter == .all ? "Library" : filter.rawValue)
            .navigationDestination(for: PathStep.self) { step in
                StepView(step, next: \.nextInLibrary)
            }
            .navigationDestination(for: Guide.self) { guide in
                switch guide {
                case .chapters: StepListPage(title: "Chapters", steps: BasicsChapter.allCases.map(PathStep.chapter))
                case .builds: StepListPage(title: "Builds", steps: BuildProject.allCases.map(PathStep.build))
                case .messages: XcodeMessagesView()
                case .lingo: GlossaryView()
                }
            }
            .navigationDestination(for: XcodeMessage.self) { XcodeMessageView(message: $0) }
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

/// Every step of one kind, in the order of the path.
private struct StepListPage: View {
    let title: String
    let steps: [PathStep]

    var body: some View {
        ScrollView {
            StepList(steps: steps).page()
        }
        .background(.bench)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct StepList: View {
    @Environment(ProgressStore.self) private var progress
    let steps: [PathStep]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(steps) { step in
                NavigationLink(value: step) {
                    StepRow(title: step.title, summary: step.summary) {
                        StepMarker(step: step, isFinished: progress.isFinished(step))
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .card(padding: 0)
    }
}

private struct LessonCard: View {
    @Environment(ProgressStore.self) private var progress
    let lesson: Lesson

    var body: some View {
        NavigationLink(value: PathStep.lesson(lesson.id)) {
            VStack(alignment: .leading, spacing: 0) {
                Specimen(id: lesson.id, pigment: lesson.category.pigment)
                    .aspectRatio(4 / 3, contentMode: .fit)
                    // Or a taller neighbor makes it shrink away from the card's edge.
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 4) {
                    Group {
                        Text(lesson.name)
                            .font(.headline)
                        Text(lesson.summary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .multilineTextAlignment(.leading)
                    // Or the spacer takes some of its room, and the last words are cut off.
                    .fixedSize(horizontal: false, vertical: true)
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

private struct TermList: View {
    let terms: [GlossaryTerm]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(terms) { TermText(term: $0) }
        }
        .card()
    }
}

#Preview {
    LibraryView().environment(ProgressStore())
}
