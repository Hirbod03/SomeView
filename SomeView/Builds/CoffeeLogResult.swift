import SwiftUI

// The app as it is at the end of each build. The views are copies of the samples,
// so a change to one of them belongs in the other too.

struct CoffeeLogStartResult: View {
    var body: some View {
        FinishedApp(title: "Coffee log, part 1") {
            FirstScreen(lastCoffee: .examples[0])
        } app: {
            FirstScreen()
        }
    }
}

struct CoffeeLogResult: View {
    var body: some View {
        FinishedApp(title: "Coffee log") {
            CoffeeListPicture()
        } app: {
            CoffeeList()
        }
    }
}

/// Saves to a file inside SomeView, so it remembers coffees like the real one.
struct CoffeeLogSavingResult: View {
    var body: some View {
        FinishedApp(title: "Coffee log") {
            CoffeeListPicture()
        } app: {
            CoffeeList(file: .documentsDirectory.appending(path: "example-coffees.json"))
        }
    }
}

/// A picture of the app, and a button that opens it. The app needs a screen of its own,
/// because it scrolls, and the second one has a navigation stack.
private struct FinishedApp<Picture: View, Content: View>: View {
    private static var size: CGSize { CGSize(width: 390, height: 600) }
    private static var scale: CGFloat { 0.6 }

    let title: String
    @ViewBuilder let picture: Picture
    @ViewBuilder let app: Content
    @State private var isOpen = false

    var body: some View {
        VStack(spacing: 16) {
            // The real views, only smaller and out of reach.
            picture
                .contentMargins(.horizontal, 20, for: .scrollContent)
                .contentMargins(.top, 20, for: .scrollContent)
                .frame(width: Self.size.width, height: Self.size.height)
                .dynamicTypeSize(.large)
                .clipShape(.rect(cornerRadius: 44))
                .overlay {
                    RoundedRectangle(cornerRadius: 44).strokeBorder(Color(.separator), lineWidth: 2)
                }
                .scaleEffect(Self.scale)
                .frame(width: Self.size.width * Self.scale, height: Self.size.height * Self.scale)
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            Button("Open the app") { isOpen = true }
                .buttonStyle(.bordered)
                .buttonBorderShape(.roundedRectangle)
                .controlSize(.large)
        }
        .frame(maxWidth: .infinity)
        .card()
        .sheet(isPresented: $isOpen) {
            VStack(spacing: 0) {
                bar
                app
            }
            // New projects are blue, whatever color scheme this app has.
            .tint(.blue)
        }
    }

    /// Outside the finished app, which has no way to close itself.
    private var bar: some View {
        HStack {
            Text(title).font(.headline)
            Spacer()
            Button("Close") { isOpen = false }
                .frame(minHeight: 44)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 6)
        // Like the system's own bars, it leaves the room to the content.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .background(.surface)
        .overlay(alignment: .bottom) { Divider() }
    }
}

// MARK: The data

private struct Coffee: Identifiable, Equatable, Codable {
    var id = UUID()
    var name: String
    var rating: Int
    var brew: Brew
    var notes = ""
    var date = Date.now
    /// Only in the last build.
    var size: Size?

    static let examples = [
        Coffee(name: "Flat white", rating: 4, brew: .espresso, notes: "Nutty and sweet."),
        Coffee(name: "Kenya", rating: 5, brew: .pourOver, notes: "Tastes of berries.",
               date: .now.addingTimeInterval(-26 * 60 * 60)),
        Coffee(name: "Cold brew", rating: 2, brew: .coldBrew,
               date: .now.addingTimeInterval(-75 * 60 * 60))
    ]
}

private enum Size: String, CaseIterable, Codable {
    case small = "Small"
    case medium = "Medium"
    case large = "Large"
}

private enum Brew: String, CaseIterable, Codable {
    case espresso = "Espresso"
    case pourOver = "Pour-over"
    case frenchPress = "French press"
    case coldBrew = "Cold brew"
}

private enum Problem: String {
    case unreadable = "Your saved coffees couldn't be read. They're still on this device, in a separate file."
    case unsaved = "Your latest change isn't saved. Check if this device has storage left, then try again."
}

@Observable
private final class CoffeeStore {
    private(set) var coffees: [Coffee] = Coffee.examples
    private(set) var problem: Problem?
    /// Nil in the second build, which doesn't save.
    let file: URL?

    init(file: URL?) {
        self.file = file
        load()
    }

    func coffee(id: UUID) -> Coffee? {
        coffees.first { $0.id == id }
    }

    func add(_ coffee: Coffee) {
        coffees.insert(coffee, at: 0)
        save()
    }

    func update(_ coffee: Coffee) {
        if let index = coffees.firstIndex(where: { $0.id == coffee.id }) {
            coffees[index] = coffee
            save()
        }
    }

    func delete(_ ids: [UUID]) {
        coffees.removeAll { ids.contains($0.id) }
        save()
    }

    private func load() {
        guard let file, FileManager.default.fileExists(atPath: file.path(percentEncoded: false)) else { return }
        do {
            let data = try Data(contentsOf: file)
            coffees = try JSONDecoder().decode([Coffee].self, from: data)
        } catch {
            let copy = file.deletingLastPathComponent().appending(path: "unreadable-\(UUID().uuidString).json")
            try? FileManager.default.moveItem(at: file, to: copy)
            problem = .unreadable
        }
    }

    func save() {
        guard let file else { return }
        do {
            let data = try JSONEncoder().encode(coffees)
            try data.write(to: file, options: .atomic)
            problem = nil
        } catch {
            problem = .unsaved
        }
    }
}

// MARK: Views in several builds

private struct RatingView: View {
    let rating: Int

    var body: some View {
        Text(String(repeating: "★", count: rating) + String(repeating: "☆", count: 5 - rating))
            .foregroundStyle(.orange)
            .accessibilityLabel("\(rating) of 5 stars")
    }
}

private struct CoffeeRow: View {
    let coffee: Coffee

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(coffee.name)
                .font(.headline)
            Text(coffee.brew.rawValue)
                .foregroundStyle(.secondary)
            RatingView(rating: coffee.rating)
        }
    }
}

/// The name, the brew, the rating and sometimes the size, as two sections of a form.
private struct CoffeeFields: View {
    @Binding var name: String
    @Binding var brew: Brew
    @Binding var rating: Int
    /// Nil leaves out the size.
    var size: Binding<Size?>?

    var body: some View {
        Section("Name (required)") {
            TextField("Name", text: $name, prompt: Text("Flat white"))
                .accessibilityLabel("Name")
        }

        Section {
            Picker("Brew", selection: $brew) {
                ForEach(Brew.allCases, id: \.self) { brew in
                    Text(brew.rawValue)
                }
            }

            if let size {
                Picker("Size", selection: size) {
                    Text("Not set").tag(nil as Size?)
                    ForEach(Size.allCases, id: \.self) { size in
                        Text(size.rawValue).tag(size as Size?)
                    }
                }
            }

            Stepper(value: $rating, in: 1...5) {
                VStack(alignment: .leading) {
                    Text("Rating")
                    RatingView(rating: rating)
                }
            }
        }
    }
}

// MARK: The first build

private struct FirstScreen: View {
    @State private var name = ""
    @State private var brew = Brew.pourOver
    @State private var rating = 3
    @State private var lastCoffee: Coffee?

    init(lastCoffee: Coffee? = nil) {
        _lastCoffee = State(initialValue: lastCoffee)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespaces)
    }

    var body: some View {
        Form {
            CoffeeFields(name: $name, brew: $brew, rating: $rating)

            Section {
                Button("Log coffee", action: logCoffee)
                    .disabled(trimmedName.isEmpty)
            }

            if let lastCoffee {
                Section("Last coffee") {
                    CoffeeRow(coffee: lastCoffee)
                }
            }
        }
    }

    private func logCoffee() {
        lastCoffee = Coffee(name: trimmedName, rating: rating, brew: brew)
        name = ""
        rating = 3
    }
}

// MARK: The second and third build

private struct CoffeeList: View {
    @State private var store: CoffeeStore
    @State private var isAdding = false
    @State private var search = ""

    init(file: URL? = nil) {
        _store = State(initialValue: CoffeeStore(file: file))
    }

    private var shown: [Coffee] {
        if search.isEmpty { return store.coffees }
        return store.coffees.filter {
            $0.name.localizedStandardContains(search) || $0.notes.localizedStandardContains(search)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if let problem = store.problem {
                    Section {
                        Label(problem.rawValue, systemImage: "exclamationmark.triangle")
                        if problem == .unsaved {
                            Button("Save again") { store.save() }
                        }
                    }
                }

                ForEach(shown) { coffee in
                    NavigationLink(value: coffee.id) {
                        CoffeeRow(coffee: coffee)
                    }
                }
                .onDelete { positions in
                    store.delete(positions.map { shown[$0].id })
                }
            }
            .overlay {
                if store.coffees.isEmpty {
                    ContentUnavailableView("No coffees yet", systemImage: "cup.and.saucer",
                                           description: Text("Tap + to log your first one."))
                } else if shown.isEmpty {
                    ContentUnavailableView.search(text: search)
                }
            }
            .navigationTitle("Coffee log")
            .searchable(text: $search, prompt: "Name or notes")
            .navigationDestination(for: UUID.self) { id in
                CoffeeDetail(store: store, id: id)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Log a coffee", systemImage: "plus") { isAdding = true }
                }
            }
            .sheet(isPresented: $isAdding) {
                CoffeeForm(title: "New coffee", coffee: Coffee(name: "", rating: 3, brew: .pourOver),
                           asksSize: store.file != nil) {
                    store.add($0)
                }
            }
        }
    }
}

/// Looks like `CoffeeList`, without its navigation stack. The page that shows the picture is in
/// one already, and a second one inside it sends people back to where they came from.
private struct CoffeeListPicture: View {
    var body: some View {
        List {
            Section {
                ForEach(Coffee.examples) { coffee in
                    HStack {
                        CoffeeRow(coffee: coffee)
                        Spacer()
                        Image(systemName: "chevron.forward")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                }
            } header: {
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "plus")
                        .font(.title3)
                        .frame(width: 44, height: 44)
                        .background(Color(.secondarySystemGroupedBackground), in: .circle)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    Text("Coffee log").font(.largeTitle.bold())
                }
                .foregroundStyle(Color.primary)
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 16, trailing: 0))
            }
        }
    }
}

private struct CoffeeDetail: View {
    let store: CoffeeStore
    let id: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var isEditing = false
    @State private var isConfirmingDelete = false

    var body: some View {
        if let coffee = store.coffee(id: id) {
            List {
                Section {
                    LabeledContent("Brew", value: coffee.brew.rawValue)
                    if let size = coffee.size {
                        LabeledContent("Size", value: size.rawValue)
                    }
                    LabeledContent("Rating") {
                        RatingView(rating: coffee.rating)
                    }
                    LabeledContent("Logged") {
                        Text(coffee.date.formatted(date: .abbreviated, time: .shortened))
                    }
                }

                if !coffee.notes.isEmpty {
                    Section("Notes") {
                        Text(coffee.notes)
                    }
                }

                Section {
                    Button("Delete coffee", role: .destructive) { isConfirmingDelete = true }
                        .confirmationDialog("Delete this coffee?", isPresented: $isConfirmingDelete,
                                            titleVisibility: .visible) {
                            Button("Delete", role: .destructive) {
                                store.delete([id])
                                dismiss()
                            }
                        } message: {
                            Text("You can't undo this.")
                        }
                }
            }
            .navigationTitle(coffee.name)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") { isEditing = true }
                }
            }
            .sheet(isPresented: $isEditing) {
                CoffeeForm(title: "Edit coffee", coffee: coffee, asksSize: store.file != nil) { store.update($0) }
            }
        }
    }
}

private struct CoffeeForm: View {
    let title: String
    let asksSize: Bool
    let onSave: (Coffee) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: Coffee
    @State private var original: Coffee
    @State private var isConfirmingCancel = false

    init(title: String, coffee: Coffee, asksSize: Bool, onSave: @escaping (Coffee) -> Void) {
        self.title = title
        self.asksSize = asksSize
        self.onSave = onSave
        _original = State(initialValue: coffee)
        _draft = State(initialValue: coffee)
    }

    private var trimmedName: String {
        draft.name.trimmingCharacters(in: .whitespaces)
    }

    private var hasChanges: Bool { draft != original }

    var body: some View {
        NavigationStack {
            Form {
                CoffeeFields(name: $draft.name, brew: $draft.brew, rating: $draft.rating,
                             size: asksSize ? $draft.size : nil)

                Section("Notes") {
                    TextField("Notes", text: $draft.notes, prompt: Text("Nutty and sweet"), axis: .vertical)
                        .accessibilityLabel("Notes")
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: cancel)
                        .confirmationDialog("Discard your changes?", isPresented: $isConfirmingCancel,
                                            titleVisibility: .visible) {
                            Button("Discard changes", role: .destructive) { dismiss() }
                            Button("Keep editing", role: .cancel) {}
                        }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(trimmedName.isEmpty)
                }
            }
            .interactiveDismissDisabled(hasChanges)
        }
    }

    private func cancel() {
        if hasChanges {
            isConfirmingCancel = true
        } else {
            dismiss()
        }
    }

    private func save() {
        draft.name = trimmedName
        onSave(draft)
        dismiss()
    }
}

#Preview {
    ScrollView {
        CoffeeLogStartResult()
        CoffeeLogResult()
        CoffeeLogSavingResult()
    }
}
