import Foundation

/// One thing to do on the path, whatever kind of thing it is.
///
/// The app shows every kind with `StepView`. A new kind needs a case here, and the
/// compiler points to the rest.
enum PathStep: Hashable, Identifiable {
    case chapter(BasicsChapter)
    case lesson(ComponentID)
    case cafe
    case build(BuildProject)

    enum Kind: String {
        case read = "Read"
        case play = "Play"
        case takeApart = "Take apart"
        case build = "Build"
    }

    var id: Self { self }

    var kind: Kind {
        switch self {
        case .chapter: .read
        case .lesson: .play
        case .cafe: .takeApart
        case .build: .build
        }
    }

    var title: String {
        switch self {
        case .chapter(let chapter): chapter.content.title
        case .lesson(let id): LessonLibrary.lesson(id).name
        case .cafe: "Take the café apart"
        case .build(let project): project.content.title
        }
    }

    var summary: String {
        switch self {
        case .chapter(let chapter): chapter.content.summary
        case .lesson(let id): LessonLibrary.lesson(id).summary
        case .cafe: "Find out what a real screen is made of."
        case .build(let project): project.content.summary
        }
    }

    /// The component whose drawing stands for this step.
    var picture: ComponentID {
        switch self {
        case .chapter: .toggle
        case .lesson(let id): id
        case .cafe: .gestures
        case .build(let project): project.picture
        }
    }

    /// The next step of the same kind in the Library, which has its own order.
    var nextInLibrary: PathStep? {
        switch self {
        case .chapter(let chapter): chapter.next.map(PathStep.chapter)
        case .lesson(let id): LessonLibrary.lesson(id).next.map { .lesson($0.id) }
        case .cafe: nil
        case .build(let project): project.next.map(PathStep.build)
        }
    }

    func matches(_ query: String) -> Bool {
        switch self {
        case .chapter(let chapter): Search.matches(query, in: [title, summary] + chapter.content.keywords)
        case .lesson(let id): LessonLibrary.lesson(id).matches(query)
        case .cafe: Search.matches(query, in: [title, summary, "cafe", "inspect", "explore", "order", "example"])
        case .build(let project): Search.matches(query, in: [title, summary, "Xcode"] + project.content.keywords)
        }
    }
}

struct PathStage: Identifiable {
    let title: String
    let steps: [PathStep]

    var id: String { title }
}

/// What to do, and in which order. Nothing is locked, so it's advice.
enum LearningPath {
    static let stages = [
        PathStage(title: "How iOS works", steps: [
            .chapter(.system), .chapter(.names), .chapter(.views), .chapter(.frame),
            .cafe
        ]),
        PathStage(title: "Describe a screen", steps: [
            .chapter(.describing), .chapter(.layout), .chapter(.modifiers), .chapter(.anatomy),
            .lesson(.text), .lesson(.symbol), .lesson(.photo), .lesson(.stacks), .lesson(.button),
            .build(.profileCard)
        ]),
        PathStage(title: "Make it respond", steps: [
            .chapter(.state), .chapter(.sharing), .chapter(.structs), .chapter(.optionals), .chapter(.debugging),
            .lesson(.toggle), .lesson(.textField), .lesson(.picker), .lesson(.stepper), .lesson(.slider),
            .build(.coffeeLogStart)
        ]),
        PathStage(title: "Many screens", steps: [
            .lesson(.list), .chapter(.lists), .lesson(.navigation),
            .lesson(.sheet), .chapter(.forms), .lesson(.alert),
            .chapter(.owners), .lesson(.tabs),
            .build(.coffeeLog)
        ]),
        PathStage(title: "Keep the data", steps: [
            .chapter(.errors), .chapter(.saving),
            .build(.coffeeLogSaving)
        ]),
        PathStage(title: "Use the internet", steps: [
            .chapter(.waiting), .chapter(.internet),
            .build(.rainCheck)
        ]),
        PathStage(title: "Finish it", steps: [
            .chapter(.everyone), .chapter(.movement), .chapter(.release),
            .build(.coffeeLogPhotos)
        ])
    ]

    /// Optional, so the path is finished without them.
    static let alsoUseful = PathStage(title: "Also useful", steps: [
        .lesson(.menu), .lesson(.gestures), .lesson(.scroll), .lesson(.grid), .lesson(.search),
        .lesson(.colorPicker), .lesson(.datePicker), .lesson(.progress)
    ])

    /// Every step that counts toward finishing the path.
    static let steps = stages.flatMap(\.steps)

    /// Carries on into the next stage. Nil after the last step of the path, and
    /// after the last optional one.
    static func step(after step: PathStep) -> PathStep? {
        for steps in [steps, alsoUseful.steps] {
            if let index = steps.firstIndex(of: step) {
                return steps.dropFirst(index + 1).first
            }
        }
        return nil
    }
}
