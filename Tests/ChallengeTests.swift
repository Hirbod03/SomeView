import Testing
@testable import SomeViewLogic

@Suite("Challenges and answers")
struct ChallengeTests {
    /// Finished challenges are saved by their index, so a lesson that gains or loses one
    /// would leave people with the wrong checkmarks. Only ever add to the end.
    @Test("Lessons keep their number of challenges")
    func challengeCounts() {
        let expected: [ComponentID: Int] = [
            .button: 3, .menu: 2, .gestures: 3,
            .toggle: 2, .slider: 2, .stepper: 2, .picker: 2, .datePicker: 2, .textField: 3, .colorPicker: 1,
            .text: 2, .symbol: 2, .photo: 2, .progress: 2,
            .stacks: 2, .scroll: 2, .grid: 2, .list: 2,
            .navigation: 2, .tabs: 1, .search: 2, .sheet: 2, .alert: 2
        ]
        for lesson in LessonLibrary.all {
            #expect(lesson.challenges.count == expected[lesson.id], "\(lesson.name)")
        }
    }

    /// Someone who always picks the longest choice shouldn't do much better than by guessing.
    /// The shortest would be as easy to spot.
    @Test("The length of a choice doesn't give the answer away")
    func answerLengths() {
        let onPages = LessonLibrary.all.map(\.question)
        let inPractice = LessonLibrary.all.flatMap { LessonLibrary.practiceQuestions(for: $0.id) }
        let aboutCode = LessonLibrary.all.map { LessonLibrary.codeQuestion(for: $0.id) }
        let inChapters = BasicsChapter.allCases.map(\.question)
        let aboutChapters = BasicsChapter.allCases.flatMap { $0.questions.dropFirst() }
        for (place, questions) in [("lesson pages", onPages), ("Practice", inPractice), ("questions about code", aboutCode), ("chapters", inChapters), ("Practice, about chapters", aboutChapters)] {
            let longest = questions.filter { question in
                question.distractors.allSatisfy { $0.count < question.answer.count }
            }
            let shortest = questions.filter { question in
                question.distractors.allSatisfy { $0.count > question.answer.count }
            }
            #expect(longest.count * 3 <= questions.count, "Longest on \(place): \(longest.map(\.id))")
            #expect(shortest.count * 3 <= questions.count, "Shortest on \(place): \(shortest.map(\.id))")
        }
    }
}
