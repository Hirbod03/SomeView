import SwiftUI

struct NavigationDemo: View {
    let complete: (Int) -> Void
    private let planets = ["Mercury", "Venus", "Earth", "Mars"]
    @State private var isPresented = false
    @State private var path: [String] = []

    var body: some View {
        DemoScaffold(state: "path = \(path)", code: code) {
            Button("Open the demo") { isPresented = true }
                .buttonStyle(.borderedProminent)
                .foregroundStyle(.surface)
        } settings: {
            EmptyView()
        }
        .onChange(of: path) { old, new in
            // Resetting the path after the sheet closes isn't going back.
            guard isPresented else { return }
            if new.count > old.count { complete(0) }
            if new.count < old.count { complete(1) }
        }
        .sheet(isPresented: $isPresented) {
            path = []
        } content: {
            demo
        }
    }

    private var demo: some View {
        NavigationStack(path: $path) {
            List(planets, id: \.self) { planet in
                NavigationLink(planet, value: planet)
            }
            .navigationTitle("Planets")
            .navigationDestination(for: String.self) { planet in
                VStack(spacing: 12) {
                    Text(verbatim: "path = \(path)")
                        .font(.footnote.monospaced())
                    Text("Tap Back, or swipe right.")
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .padding()
                .navigationTitle(planet)
                .toolbar { doneButton }
            }
            .toolbar { doneButton }
        }
    }

    private var doneButton: some ToolbarContent {
        ToolbarItem(placement: .confirmationAction) {
            Button("Done") { isPresented = false }
        }
    }

    private var code: String {
        """
        @State private var path: [String] = []

        NavigationStack(path: $path) {
            List(planets, id: \\.self) { planet in
                NavigationLink(planet, value: planet)
            }
            .navigationTitle("Planets")
            .navigationDestination(for: String.self) { planet in
                PlanetView(planet)
            }
        }
        """
    }
}

struct TabsDemo: View {
    private enum Section: String { case home, inbox, profile }

    let complete: (Int) -> Void
    @State private var isPresented = false
    @State private var selection = Section.home
    @State private var visited: Set<Section> = [.home]
    @State private var showsBadge = true

    var body: some View {
        DemoScaffold(state: "selection = .\(selection.rawValue)", code: code) {
            Button("Open the demo") { isPresented = true }
                .buttonStyle(.borderedProminent)
                .foregroundStyle(.surface)
        } settings: {
            Toggle("Show a badge on Inbox", isOn: $showsBadge)
            Text("Tab needs iOS 18. For iOS 17, give each view .tabItem and .tag instead.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onChange(of: selection) {
            visited.insert(selection)
            if visited.count == 3 { complete(0) }
        }
        .sheet(isPresented: $isPresented) { demo }
    }

    /// Uses .tabItem, because the app runs on iOS 17. The code shows Tab, which replaces it.
    private var demo: some View {
        TabView(selection: $selection) {
            page("Home", symbol: "house", note: "Each tab is a place in the app.")
                .tag(Section.home)
            page("Inbox", symbol: "tray", note: "A badge says something is waiting.")
                .badge(showsBadge ? 3 : 0)
                .tag(Section.inbox)
            page("Profile", symbol: "person", note: "Tabs can be visited in any order.")
                .tag(Section.profile)
        }
    }

    private func page(_ title: String, symbol: String, note: String) -> some View {
        ContentUnavailableView {
            Label(title, systemImage: symbol)
        } description: {
            Text(note)
        } actions: {
            Button("Close the demo") { isPresented = false }
        }
        .tabItem { Label(title, systemImage: symbol) }
    }

    private var code: String {
        """
        TabView(selection: $selection) {
            Tab("Home", systemImage: "house",
                value: Section.home) {
                HomeView()
            }
            Tab("Inbox", systemImage: "tray",
                value: Section.inbox) {
                InboxView()
            }\(showsBadge ? "\n    .badge(3)" : "")
            Tab("Profile", systemImage: "person",
                value: Section.profile) {
                ProfileView()
            }
        }
        """
    }
}

struct SheetDemo: View {
    private enum Height { case full, half, both }

    let complete: (Int) -> Void
    @State private var isPresented = false
    @State private var height = Height.full
    @State private var closedWithButton = false

    private var detents: Set<PresentationDetent> {
        switch height {
        case .full: [.large]
        case .half: [.medium]
        case .both: [.medium, .large]
        }
    }

    var body: some View {
        DemoScaffold(state: "isPresented = \(isPresented)", code: code) {
            Button("Show the sheet") {
                closedWithButton = false
                isPresented = true
                if height == .half { complete(1) }
            }
            .buttonStyle(.borderedProminent)
            .foregroundStyle(.surface)
        } settings: {
            SettingPicker(title: "Height", selection: $height, options: [
                ("Full", .full), ("Half", .half), ("Resizable", .both)
            ])
        }
        .sheet(isPresented: $isPresented) {
            if !closedWithButton { complete(0) }
        } content: {
            NavigationStack {
                VStack(spacing: 16) {
                    Text("This is a sheet").font(.title2.bold())
                    Text(height == .both
                         ? "Drag the handle to resize it, or swipe down to close."
                         : "Swipe down to close.")
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .padding()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", action: close)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", action: close)
                    }
                }
            }
            .presentationDetents(detents)
            .presentationDragIndicator(.visible)
        }
    }

    private func close() {
        closedWithButton = true
        isPresented = false
    }

    private var code: String {
        let detentsCode = switch height {
        case .full: ".large"
        case .half: ".medium"
        case .both: ".medium,\n                              .large"
        }
        return """
        @State private var isPresented = false

        Button("Show the sheet") { isPresented = true }
            .sheet(isPresented: $isPresented) {
                NavigationStack {
                    DetailView()
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") { isPresented = false }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") {
                                    save()
                                    isPresented = false
                                }
                            }
                        }
                }
                .presentationDetents([\(detentsCode)])
            }
        """
    }
}

struct AlertDemo: View {
    let complete: (Int) -> Void
    @State private var isDialog = false
    @State private var isPresented = false
    @State private var answer = "none"

    private let title = "Delete this photo?"

    var body: some View {
        DemoScaffold(state: "answer = \(answer)", code: code) {
            // Each button owns its own presentation, so only one can appear.
            if isDialog {
                Button("Show the dialog") { isPresented = true }
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(.surface)
                    .confirmationDialog(title, isPresented: $isPresented, titleVisibility: .visible) {
                        choices
                    }
            } else {
                Button("Show the alert") { isPresented = true }
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(.surface)
                    .alert(title, isPresented: $isPresented) {
                        choices
                    } message: {
                        Text("You can't undo this.")
                    }
            }
        } settings: {
            SettingPicker(title: "Kind", selection: $isDialog, options: [("Alert", false), ("Dialog", true)])
        }
    }

    @ViewBuilder
    private var choices: some View {
        Button("Delete", role: .destructive) { record("Delete") }
        Button("Cancel", role: .cancel) { record("Cancel") }
    }

    private func record(_ choice: String) {
        answer = choice
        complete(isDialog ? 1 : 0)
    }

    private var code: String {
        isDialog
            ? """
            Button("Show the dialog") { isPresented = true }
                .confirmationDialog("Delete this photo?",
                                    isPresented: $isPresented,
                                    titleVisibility: .visible) {
                    Button("Delete", role: .destructive) { delete() }
                    Button("Cancel", role: .cancel) { }
                }
            """
            : """
            Button("Show the alert") { isPresented = true }
                .alert("Delete this photo?",
                       isPresented: $isPresented) {
                    Button("Delete", role: .destructive) { delete() }
                    Button("Cancel", role: .cancel) { }
                } message: {
                    Text("You can't undo this.")
                }
            """
    }
}
