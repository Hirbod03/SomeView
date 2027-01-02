import Foundation

/// Every component the app teaches. Add a case here and the compiler will point
/// you to the other places that need it: `LessonLibrary`, `DemoView` and `Specimen`.
enum ComponentID: String, CaseIterable, Identifiable, Codable {
    case button, menu, gestures
    case toggle, slider, stepper, picker, datePicker, textField, colorPicker
    case text, symbol, photo, progress
    case stacks, scroll, grid, list
    case navigation, tabs, search, sheet, alert

    var id: String { rawValue }
}

enum LessonCategory: String, CaseIterable, Identifiable {
    case actions = "Actions"
    case input = "Input"
    case display = "Display"
    case layout = "Layout"
    case navigation = "Getting around"

    var id: String { rawValue }
}

struct Lesson: Identifiable {
    let id: ComponentID
    let name: String
    let category: LessonCategory
    /// One plain-English sentence, shown in lists and in the inspector.
    let summary: String
    /// Everyday names people might search for, such as "switch" or "dropdown".
    let keywords: [String]
    /// The idea worth remembering after the details fade.
    let keyIdea: String
    let useWhen: [String]
    let avoidWhen: [String]
    /// Things to do in the live demo. The demo reports each one by its index.
    let challenges: [String]
    /// The question on the lesson page.
    let question: Question
    /// Last path component of the page in Apple's SwiftUI documentation.
    let docPath: String

    /// Everything Practice can ask about this lesson, including the question on its page.
    var questions: [Question] {
        [question] + LessonLibrary.practiceQuestions(for: id) + [LessonLibrary.codeQuestion(for: id)]
    }

    /// The lesson after this one, in the order the Library lists them.
    var next: Lesson? {
        let all = LessonLibrary.all
        guard let index = all.firstIndex(where: { $0.id == id }) else { return nil }
        return all.indices.contains(index + 1) ? all[index + 1] : nil
    }

    /// The component in a complete file, ready for Xcode.
    var sample: Sample { Sample("Lessons/\(id.rawValue)/ContentView.swift") }

    var docURL: URL {
        URL(string: "https://developer.apple.com/documentation/swiftui/\(docPath)")!
    }

    func matches(_ query: String) -> Bool {
        Search.matches(query, in: [name, summary] + keywords)
    }
}

enum Search {
    /// Whether any of the texts contains the query. An empty query matches everything.
    static func matches(_ query: String, in texts: [String]) -> Bool {
        let query = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !query.isEmpty else { return true }
        return texts.contains { $0.lowercased().contains(query) }
    }
}

/// A multiple-choice question about a lesson or a chapter.
struct Question: Identifiable {
    enum Source: Hashable {
        /// Number zero is the question on the lesson page. The others are only asked in Practice.
        case lesson(ComponentID, number: Int)
        /// Number zero is the question at the end of the chapter, and the others are only asked in Practice.
        case chapter(BasicsChapter, number: Int)
    }

    let source: Source
    let prompt: String
    /// SwiftUI code that the prompt is about, if there is any.
    var code: String?
    let answer: String
    let distractors: [String]
    let explanation: String

    var choices: [String] { [answer] + distractors }

    /// Saved with the learner's progress, so a question has to keep its number.
    /// The first ones have none, because older versions saved just the lesson or chapter.
    var id: String {
        switch source {
        case .lesson(let lesson, number: 0): lesson.rawValue
        case .lesson(let lesson, let number): "\(lesson.rawValue).\(number)"
        case .chapter(let chapter, number: 0): "chapter.\(chapter.rawValue)"
        case .chapter(let chapter, let number): "chapter.\(chapter.rawValue).\(number)"
        }
    }

    /// The page that covers the answer.
    var step: PathStep {
        switch source {
        case .lesson(let lesson, _): .lesson(lesson)
        case .chapter(let chapter, _): .chapter(chapter)
        }
    }
}

extension Question {
    init(lesson: ComponentID, number: Int = 0, prompt: String, code: String? = nil, answer: String, distractors: [String], explanation: String) {
        self.init(source: .lesson(lesson, number: number), prompt: prompt, code: code, answer: answer,
                  distractors: distractors, explanation: explanation)
    }

    init(chapter: BasicsChapter, number: Int, prompt: String, answer: String, distractors: [String], explanation: String) {
        self.init(source: .chapter(chapter, number: number), prompt: prompt, answer: answer,
                  distractors: distractors, explanation: explanation)
    }

    /// Everything Practice can ask, chapters first.
    static let all = BasicsChapter.allCases.flatMap(\.questions) + LessonLibrary.all.flatMap(\.questions)

    private static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    /// Nil if this version of the app no longer asks it.
    static func find(_ id: ID) -> Question? { byID[id] }
}
