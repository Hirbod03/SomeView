import SwiftUI

struct NavigationDemo: View {
    private struct Coffee: Identifiable, Hashable {
        let id = UUID()
        let name: String
        let rating: Int
    }

    let complete: (Int) -> Void
    @State private var coffees = [
        Coffee(name: "Latte", rating: 4),
        Coffee(name: "Mocha", rating: 5),
        Coffee(name: "Cortado", rating: 3)
    ]
    @State private var isPresented = false
    @State private var path: [Coffee] = []

    var body: some View {
        DemoScaffold(state: pathText, code: code) {
            Button("Open the demo") { isPresented = true }
                .buttonStyle(.borderedProminent)
                .foregroundStyle(.surface)
        } settings: {
            Text("A link carries a value, here a whole coffee. navigationDestination says which screen to show for it. The path holds the coffees that are open, and for that they have to be Hashable. Swift does the work if every property is Hashable too.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onChange(of: path) { old, new in
            // Resetting the path after the sheet closes isn't going back.
            guard isPresented else { return }
            if new.count > old.count { complete(0) }
            if new.isEmpty { complete(1) }
        }
        .sheet(isPresented: $isPresented) {
            path = []
        } content: {
            demo
        }
    }

    private var demo: some View {
        NavigationStack(path: $path) {
            List(coffees) { coffee in
                NavigationLink(coffee.name, value: coffee)
            }
            .navigationTitle("Coffees")
            .navigationDestination(for: Coffee.self) { coffee in
                detail(of: coffee)
            }
            .toolbar { doneButton }
        }
        // Outside the stack, so it stays put while the screens change.
        .safeAreaInset(edge: .bottom, spacing: 0) { pathPanel }
    }

    private func detail(of coffee: Coffee) -> some View {
        // Without the ones underneath, because a List highlights links that are in the path.
        let below = path.prefix { $0 != coffee }
        let others = coffees.filter { $0 != coffee && !below.contains($0) }
        return List {
            LabeledContent("Rating", value: "\(coffee.rating) of 5")
            if !others.isEmpty {
                Section("Open another on top") {
                    ForEach(others) { other in
                        NavigationLink(other.name, value: other)
                    }
                }
            }
        }
        .navigationTitle(coffee.name)
        .toolbar { doneButton }
    }

    private var pathPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(pathText)
                .font(.footnote.monospaced())
            ViewThatFits {
                HStack { pathButtons }
                VStack(alignment: .leading) { pathButtons }
            }
            .buttonStyle(.bordered)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        // Like the system's own bars, it stops growing before it covers the screen.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    @ViewBuilder
    private var pathButtons: some View {
        Button("Open two") { path = [coffees[0], coffees[1]] }
        Button("Empty the path") { path = [] }
            .disabled(path.isEmpty)
    }

    private var doneButton: some ToolbarContent {
        ToolbarItem(placement: .confirmationAction) {
            Button("Done") { isPresented = false }
        }
    }

    private var pathText: String {
        "path = [\(path.map(\.name).joined(separator: ", "))]"
    }

    private var code: String {
        """
        struct Coffee: Identifiable, Hashable {
            let id = UUID()
            var name: String
            var rating: Int
        }

        @State private var path: [Coffee] = []

        NavigationStack(path: $path) {
            List(coffees) { coffee in
                NavigationLink(coffee.name, value: coffee)
            }
            .navigationTitle("Coffees")
            .navigationDestination(for: Coffee.self) { coffee in
                CoffeeDetail(coffee: coffee)
            }
        }

        // Your code can change the path too:
        path.append(coffees[0])  // opens a coffee
        path = []                // back to the list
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

struct SearchDemo: View {
    private static let drinks = ["Café au lait", "Cocoa", "Cortado", "Espresso", "Green tea", "Iced tea", "Latte", "Mocha"]

    let complete: (Int) -> Void
    @State private var isPresented = false
    @State private var query = ""

    private var results: [String] {
        query.isEmpty ? Self.drinks : Self.drinks.filter { $0.localizedStandardContains(query) }
    }

    var body: some View {
        DemoScaffold(state: "query = \"\(query)\"", code: code) {
            Button("Open the demo") { isPresented = true }
                .buttonStyle(.borderedProminent)
                .foregroundStyle(.surface)
        } settings: {
            Text("The field only changes query. The list is worked out from it each time, so there's no second array to keep up to date. Try “cafe” without the accent.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onChange(of: query) {
            if results == ["Green tea", "Iced tea"] { complete(0) }
            if results.isEmpty { complete(1) }
        }
        .sheet(isPresented: $isPresented) {
            query = ""
        } content: {
            demo
        }
    }

    private var demo: some View {
        NavigationStack {
            List(results, id: \.self) { Text($0) }
                .overlay {
                    if results.isEmpty { ContentUnavailableView.search(text: query) }
                }
                .navigationTitle("Drinks")
                .searchable(text: $query, prompt: "Find a drink")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { isPresented = false }
                    }
                }
        }
    }

    private var code: String {
        """
        @State private var query = ""

        var results: [String] {
            if query.isEmpty { return drinks }
            // Ignores capitals and accents
            return drinks.filter { $0.localizedStandardContains(query) }
        }

        NavigationStack {
            List(results, id: \\.self) { Text($0) }
                .overlay {
                    if results.isEmpty {
                        ContentUnavailableView.search(text: query)
                    }
                }
                .navigationTitle("Drinks")
                .searchable(text: $query, prompt: "Find a drink")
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
