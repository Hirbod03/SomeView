import SwiftUI

struct RootView: View {
    enum Tab: String { case learn, practice, library }

    /// Remembered, so the app reopens where you left it. A tab from before 0.4
    /// that's gone opens Learn.
    @AppStorage("tab") private var selection = Tab.learn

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
    }
}

#Preview {
    RootView().environment(ProgressStore())
}
