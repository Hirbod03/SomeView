import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            ExploreView()
                .tabItem { Label("Explore", systemImage: "hand.tap") }
            CatalogView()
                .tabItem { Label("Components", systemImage: "square.grid.2x2") }
            PracticeView()
                .tabItem { Label("Practice", systemImage: "checkmark.seal") }
        }
    }
}

#Preview {
    RootView().environment(ProgressStore())
}
