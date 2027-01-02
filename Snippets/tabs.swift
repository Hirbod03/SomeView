import SwiftUI

struct Snippet: View {
    @State private var tab = "search"

    var body: some View {
        TabView(selection: $tab) {
            Text("Your feed")
                .tabItem { Label("Home", systemImage: "house") }
                .tag("home")
            Text("Find something")
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag("search")
        }
    }
}
