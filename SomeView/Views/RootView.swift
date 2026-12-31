import SwiftUI

struct RootView: View {
    enum Tab: String { case basics, explore, components, practice }

    /// Remembered, so the app reopens where you left it.
    @AppStorage("tab") private var selection = Tab.basics

    /// Not in the app's own init: that runs before UIKit has set the accent
    /// color, and would leave every tint blue.
    init() {
        Theme.styleNavigationTitles()
        Theme.shared.tintWindows()
    }

    var body: some View {
        TabView(selection: $selection) {
            BasicsView { selection = .explore }
                .tabItem { Label("Basics", systemImage: "book") }
                .tag(Tab.basics)
            ExploreView()
                .tabItem { Label("Explore", systemImage: "hand.tap") }
                .tag(Tab.explore)
            CatalogView()
                .tabItem { Label("Components", systemImage: "square.grid.2x2") }
                .tag(Tab.components)
            PracticeView()
                .tabItem { Label("Practice", systemImage: "checkmark.seal") }
                .tag(Tab.practice)
        }
    }
}

#Preview {
    RootView().environment(ProgressStore())
}
