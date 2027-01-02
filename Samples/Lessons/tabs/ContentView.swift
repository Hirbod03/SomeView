// Needs iOS 18, because of Tab. For iOS 17, give each view .tabItem and .tag instead.
import SwiftUI

struct ContentView: View {
    enum Section {
        case home, inbox, profile
    }

    @State private var selection = Section.home
    @State private var unread = 3

    var body: some View {
        TabView(selection: $selection) {
            Tab("Home", systemImage: "house", value: Section.home) {
                VStack(spacing: 16) {
                    Text("Unread messages: \(unread)")
                    // The selection is ordinary state, so code can switch tabs too.
                    Button("Open the inbox") { selection = .inbox }
                }
            }

            Tab("Inbox", systemImage: "tray", value: Section.inbox) {
                InboxView(unread: $unread)
            }
            .badge(unread)  // 0 hides it

            Tab("Profile", systemImage: "person", value: Section.profile) {
                Text("Your profile")
            }
        }
    }
}

struct InboxView: View {
    // The count belongs to ContentView, which shows it on the tab.
    @Binding var unread: Int

    var body: some View {
        Button("Mark all as read") { unread = 0 }
            .disabled(unread == 0)
    }
}

#Preview {
    ContentView()
}
