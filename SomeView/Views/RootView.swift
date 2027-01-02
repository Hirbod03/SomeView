import SwiftUI

struct RootView: View {
    enum Tab: String { case learn, practice, library }
    static let tabKey = "tab"

    @Environment(ProgressStore.self) private var progress
    @Environment(\.scenePhase) private var scenePhase

    /// Remembered, so the app reopens where you left it. A tab from before 0.4
    /// that's gone opens Learn.
    @AppStorage(RootView.tabKey) private var selection = Tab.learn

    /// Not in the app's own init: that runs before UIKit has set the accent
    /// color, and would leave every tint blue.
    init() {
        Theme.styleNavigationTitles()
        Theme.shared.tintWindows()
    }

    var body: some View {
        TabView(selection: $selection) {
            LearnView()
                .tabItem { Label("Learn", systemImage: "book") }
                .tag(Tab.learn)
            PracticeView()
                .tabItem { Label("Practice", systemImage: "checkmark.seal") }
                .tag(Tab.practice)
            LibraryView()
                .tabItem { Label("Library", systemImage: "square.grid.2x2") }
                .tag(Tab.library)
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active: Reminders.shared.clearDelivered()
            case .background: Reminders.shared.update(for: progress)
            default: break
            }
        }
    }
}

#Preview {
    RootView().environment(ProgressStore())
}
