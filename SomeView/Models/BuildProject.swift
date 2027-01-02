import Foundation

/// Apps to build in Xcode, with this app beside it as the guide.
enum BuildProject: String, CaseIterable, Identifiable {
    case profileCard, coffeeLogStart, coffeeLog, coffeeLogSaving, rainCheck, coffeeLogPhotos

    var id: String { rawValue }

    var number: Int { Self.allCases.firstIndex(of: self)! + 1 }

    var next: BuildProject? {
        Self.allCases.indices.contains(number) ? Self.allCases[number] : nil
    }

    /// The component whose drawing stands for this build.
    var picture: ComponentID {
        switch self {
        case .profileCard: .stacks
        case .coffeeLogStart: .textField
        case .coffeeLog, .coffeeLogSaving: .list
        case .rainCheck: .progress
        case .coffeeLogPhotos: .photo
        }
    }

    var content: BuildContent {
        switch self {
        case .profileCard: .profileCard
        case .coffeeLogStart: .coffeeLogStart
        case .coffeeLog: .coffeeLog
        case .coffeeLogSaving: .coffeeLogSaving
        case .rainCheck: .rainCheck
        case .coffeeLogPhotos: .coffeeLogPhotos
        }
    }
}

struct BuildContent {
    /// A part that leaves the learner with something that runs.
    struct Step {
        let title: String
        /// What to make, and not the code for it.
        let instructions: [String]
        /// Opened by learners who are stuck, from a nudge to nearly the answer.
        let hints: [String]
        /// What to see in Xcode's preview or the Simulator before checking it off.
        let check: String
        /// The files that this step adds or changes, as they should be after it.
        ///
        /// They're in Samples/Builds/<app>/<step number>. Files that a step leaves
        /// alone aren't repeated, and `Tools/check-samples.sh` compiles each step
        /// together with the ones before it.
        let files: [Sample]
    }

    let title: String
    let summary: String
    /// Words that people might search for.
    let keywords: [String]
    /// What the learner is going to make, and what it's for.
    let brief: [String]
    /// What to have ready. Only the first build needs it.
    var beforeYouStart: String?
    /// Saved progress refers to these by index, so add new ones at the end.
    let steps: [Step]
    /// Ideas to go on with, for after the last step.
    let extras: [String]
}
