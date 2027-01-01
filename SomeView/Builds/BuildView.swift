import SwiftUI

/// A guide to building an app in Xcode, step by step.
struct BuildView: View {
    @Environment(ProgressStore.self) private var progress
    let project: BuildProject
    let next: NextStep?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                Text(project.content.title).font(.display(.title))
                BuildResult(project: project)
                if let next { NextStepButton(next: next) }
            }
            .page()
        }
        .background(.bench)
    }
}

/// The finished app, running inside this one, so learners can see what they're making.
struct BuildResult: View {
    let project: BuildProject

    var body: some View {
        switch project {
        case .profileCard: ProfileCardResult()
        case .coffeeLogStart: CoffeeLogStartResult()
        case .coffeeLog: CoffeeLogResult()
        }
    }
}
