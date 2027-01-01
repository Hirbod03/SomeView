import SwiftUI

/// Mixed questions from the chapters and lessons, so you have to recall the answers.
struct PracticeView: View {
    @Environment(ProgressStore.self) private var progress
    /// Nil means every topic.
    @AppStorage("practiceTopic") private var topic: PracticeTopic?
    @AppStorage("practiceLength") private var length = Length.standard
    @State private var isConfirmingEnd = false

    private enum Length: Int, CaseIterable {
        case short = 5, standard = 8, all = 1000

        var name: String { self == .all ? "All" : "\(rawValue)" }
    }

    private var pool: [Question] {
        topic?.questions ?? Question.all
    }

    var body: some View {
        NavigationStack {
            Group {
                if let round = progress.round {
                    if let question = round.current {
                        questionScreen(question, in: round)
                    } else {
                        results(of: round)
                    }
                } else {
                    setup
                }
            }
            .navigationTitle("Practice")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if let round = progress.round, round.current != nil {
                        Button("End round") {
                            if round.isUnderWay { isConfirmingEnd = true } else { progress.endRound() }
                        }
                    } else {
                        SettingsButton()
                    }
                }
            }
            .alert("End this round?", isPresented: $isConfirmingEnd) {
                Button("End Round", role: .destructive) { progress.endRound() }
                Button("Keep Going", role: .cancel) { }
            } message: {
                Text("It won't count as finished. Questions you missed are still kept for review.")
            }
            .navigationDestination(for: PathStep.self) { step in
                StepView(step, next: \.nextInLibrary)
            }
        }
    }

    private var setup: some View {
        let pool = pool
        let count = min(length.rawValue, pool.count)
        let missed = progress.missedQuestions
        return Form {
            Section {
                VStack(alignment: .leading, spacing: 0) {
                    SpecimenStrip(topic: topic)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Check what you know")
                            .font(.display(.title2))
                        Text("Questions about how iOS works, how screens are built and which component fits. You can start before doing any lessons.")
                            .foregroundStyle(.secondary)
                    }
                    .padding(18)
                }
                .listRowInsets(EdgeInsets())
            }
            .listRowBackground(Color.surface)
            Section {
                Picker("Topic", selection: $topic) {
                    Text("Everything").tag(PracticeTopic?.none)
                    ForEach(PracticeTopic.allCases, id: \.self) { topic in
                        Text(topic.rawValue).tag(PracticeTopic?.some(topic))
                    }
                }
                // A topic this small is always asked in full.
                if pool.count > Length.standard.rawValue {
                    LabeledContent("Questions") {
                        Picker("Questions", selection: $length) {
                            ForEach(Length.allCases, id: \.self) { Text($0.name).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        .fixedSize()
                    }
                }
                Button("Start \(count) questions") {
                    progress.startRound(with: pool, count: count)
                }
                .bold()
            }
            .listRowBackground(Color.surface)
            if !missed.isEmpty {
                Section {
                    Button("Review \(missed.count) missed \(missed.count == 1 ? "question" : "questions")") {
                        start(with: missed)
                    }
                } footer: {
                    Text("A question leaves this list once you answer it correctly.")
                }
                .listRowBackground(Color.surface)
            }
            if let last = progress.lastRound {
                Section("So far") {
                    LabeledContent("Last round", value: "\(last.score) of \(last.total)")
                    LabeledContent("Rounds finished", value: "\(progress.roundsFinished)")
                }
                .listRowBackground(Color.surface)
            }
        }
        .onBench()
    }

    private func questionScreen(_ question: Question, in current: QuizRound) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Question \(current.index + 1) of \(current.questions.count)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    // More dots than this don't fit across an iPhone.
                    if current.questions.count <= 30 {
                        DotMeter(done: current.questions.indices.map { $0 < current.index }, next: current.index)
                    } else {
                        ProgressView(value: Double(current.index), total: Double(current.questions.count))
                            .accessibilityHidden(true)
                    }
                }
                QuestionCard(question: question, allowsRetry: false) { isCorrect in
                    progress.answerRound(correct: isCorrect)
                }
                .id(question.id)
                .card()

                if current.hasAnswered {
                    Button {
                        progress.advanceRound()
                    } label: {
                        Text(current.isLast ? "See results" : "Next question")
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(.surface)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
            .page()
        }
        .background(.bench)
    }

    private func results(of finished: QuizRound) -> some View {
        let missed = finished.missedQuestions
        return List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text("\(finished.score) of \(finished.questions.count)")
                        .font(.display(.largeTitle))
                    ScoreDots(round: finished)
                    Text(missed.isEmpty
                         ? "You got every one right."
                         : "The pages below cover what you missed.")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
            }
            .listRowBackground(Color.surface)
            if !missed.isEmpty {
                Section("Worth another look") {
                    ForEach(finished.pagesToReview) { page in
                        NavigationLink(value: page) {
                            HStack(spacing: 14) {
                                picture(of: page)
                                Text(page.title)
                            }
                        }
                    }
                }
                .listRowBackground(Color.surface)
            }
            Section {
                if !missed.isEmpty {
                    Button("Retry what you missed") {
                        start(with: missed)
                    }
                }
                Button("New round") { progress.endRound() }
            }
            .listRowBackground(Color.surface)
        }
        .onBench()
    }

    /// Chapters have no drawing of their own.
    @ViewBuilder
    private func picture(of page: PathStep) -> some View {
        if case .lesson(let id) = page {
            SpecimenTile(lesson: LessonLibrary.lesson(id), size: 40)
        } else {
            Image(systemName: "book")
                .font(.headline)
                // The tile can't grow with the text.
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
                .foregroundStyle(Pigment.basics.ink)
                .frame(width: 40, height: 40)
                .background(Pigment.basics.field, in: .rect(cornerRadius: 9))
                .accessibilityHidden(true)
        }
    }

    private func start(with questions: [Question]) {
        progress.startRound(with: questions, count: questions.count)
    }
}

/// The components a round can ask about, or one from each group of lessons. For the
/// chapters, those are all in the color of the chapters.
private struct SpecimenStrip: View {
    let topic: PracticeTopic?

    private var lessons: [Lesson] {
        if case .lessons(let category) = topic {
            return Array(LessonLibrary.all.filter { $0.category == category }.prefix(5))
        }
        return LessonCategory.allCases.compactMap { category in
            LessonLibrary.all.first { $0.category == category }
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(lessons) { lesson in
                Specimen(id: lesson.id, pigment: topic == .chapters ? .basics : lesson.category.pigment)
            }
        }
        .frame(height: 84)
    }
}

/// One dot per question, in the order they were asked. Hollow means missed.
private struct ScoreDots: View {
    let round: QuizRound

    var body: some View {
        let missed = Set(round.missedQuestions.map(\.id))
        // A grid, so the dots of a long round wrap onto more lines.
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 14, maximum: 14), spacing: 6)], alignment: .leading, spacing: 6) {
            ForEach(round.questions) { question in
                let isMissed = missed.contains(question.id)
                Circle()
                    .strokeBorder(isMissed ? Color.secondary : Color.accentColor, lineWidth: 2)
                    .background(isMissed ? .clear : Color.accentColor, in: .circle)
                    .frame(width: 14, height: 14)
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    PracticeView().environment(ProgressStore())
}
