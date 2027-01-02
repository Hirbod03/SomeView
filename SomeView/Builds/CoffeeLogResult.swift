import PhotosUI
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

/// Has a file and a folder of its own, so the two examples don't mix.
struct CoffeeLogPhotosResult: View {
    var body: some View {
        FinishedApp(title: "Coffee log") {
            CoffeeListPicture(hasPhotos: true)
        } app: {
            CoffeeList(file: .documentsDirectory.appending(path: "example-coffees-with-photos.json"), hasPhotos: true)
        }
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
    /// Since the third build.
    var size: Size?
    /// Only in the last build.
    var photo: String?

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
    case photoUnsaved = "Your coffee is saved, but its photo isn't. Check if this device has storage left, then choose it again."
}

@Observable
private final class CoffeeStore {
    private(set) var coffees: [Coffee] = Coffee.examples
    private(set) var problem: Problem?
    private var loadFailed = false
    /// Nil in the second build, which doesn't save.
    let file: URL?
    let hasPhotos: Bool

    private var photoFolder: URL? { file?.deletingLastPathComponent().appending(path: "Example photos") }

    init(file: URL?, hasPhotos: Bool) {
        self.file = file
        self.hasPhotos = hasPhotos
        load()
    }

    func coffee(id: UUID) -> Coffee? {
        coffees.first { $0.id == id }
    }

    func photoURL(of coffee: Coffee) -> URL? {
        guard let name = coffee.photo else { return nil }
        return photoFolder?.appending(path: name)
    }

    func add(_ coffee: Coffee, photo: Data? = nil) {
        coffees.insert(coffee, at: 0)
        save()
        if let photo { setPhoto(photo, at: 0) }
    }

    func update(_ coffee: Coffee, photo: Data? = nil) {
        if let index = coffees.firstIndex(where: { $0.id == coffee.id }) {
            let oldPhoto = coffees[index].photo
            coffees[index] = coffee
            save()
            if let photo { setPhoto(photo, at: index) }
            if let oldPhoto, coffees[index].photo != oldPhoto { deletePhotos([oldPhoto]) }
        }
    }

    func delete(_ ids: [UUID]) {
        let photos = coffees.filter { ids.contains($0.id) }.compactMap(\.photo)
        coffees.removeAll { ids.contains($0.id) }
        save()
        deletePhotos(photos)
    }

    private func setPhoto(_ photo: Data, at index: Int) {
        guard let photoFolder else { return }
        let name = "\(UUID().uuidString).jpg"
        do {
            try FileManager.default.createDirectory(at: photoFolder, withIntermediateDirectories: true)
            try photo.write(to: photoFolder.appending(path: name), options: .atomic)
            coffees[index].photo = name
            save()
        } catch {
            if problem != .unsaved { problem = .photoUnsaved }
        }
    }

    private func deletePhotos(_ names: [String]) {
        guard let photoFolder, problem != .unsaved else { return }
        for name in names {
            try? FileManager.default.removeItem(at: photoFolder.appending(path: name))
        }
    }

    private func load() {
        guard let file, FileManager.default.fileExists(atPath: file.path(percentEncoded: false)) else { return }
        do {
            let data = try Data(contentsOf: file)
            coffees = try JSONDecoder().decode([Coffee].self, from: data)
        } catch {
            let copy = file.deletingLastPathComponent().appending(path: "unreadable-\(UUID().uuidString).json")
            try? FileManager.default.moveItem(at: file, to: copy)
            loadFailed = true
            problem = .unreadable
        }
    }

    func save() {
        guard let file else { return }
        do {
            let data = try JSONEncoder().encode(coffees)
            try data.write(to: file, options: .atomic)
            problem = loadFailed ? .unreadable : nil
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
    var photo: URL?

    var body: some View {
        HStack(spacing: 12) {
            if let photo {
                AsyncImage(url: photo) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color(.secondarySystemFill)
                }
                .frame(width: 64, height: 64)
                .clipShape(.rect(cornerRadius: 10))
                .accessibilityHidden(true)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(coffee.name)
                    .font(.headline)
                Text(coffee.brew.rawValue)
                    .foregroundStyle(.secondary)
                RatingView(rating: coffee.rating)
            }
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

// MARK: The builds with a list

private struct CoffeeList: View {
    @State private var store: CoffeeStore
    @State private var isAdding = false
    @State private var search = ""

    init(file: URL? = nil, hasPhotos: Bool = false) {
        _store = State(initialValue: CoffeeStore(file: file, hasPhotos: hasPhotos))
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
                        CoffeeRow(coffee: coffee, photo: store.photoURL(of: coffee))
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
                CoffeeForm(title: "New coffee", coffee: Coffee(name: "", rating: 3, brew: .pourOver), store: store) {
                    store.add($0, photo: $1)
                }
            }
        }
    }
}

/// Looks like `CoffeeList`, without its navigation stack. The page that shows the picture is in
/// one already, and a second one inside it sends people back to where they came from.
private struct CoffeeListPicture: View {
    var hasPhotos = false

    var body: some View {
        List {
            Section {
                ForEach(Coffee.examples) { coffee in
                    HStack {
                        if hasPhotos {
                            Image(systemName: "cup.and.saucer.fill")
                                .font(.title)
                                .foregroundStyle(.white)
                                .frame(width: 64, height: 64)
                                .background(.brown.gradient, in: .rect(cornerRadius: 10))
                                .padding(.trailing, 4)
                        }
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
                if let photo = store.photoURL(of: coffee) {
                    SavedPhoto(url: photo)
                }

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
                CoffeeForm(title: "Edit coffee", coffee: coffee, store: store) { store.update($0, photo: $1) }
            }
        }
    }
}

private struct CoffeeForm: View {
    let title: String
    /// Nil leaves out the photo.
    let photos: CoffeeStore?
    let asksSize: Bool
    let onSave: (Coffee, Data?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: Coffee
    @State private var original: Coffee
    @State private var newPhoto: UIImage?
    @State private var isLoadingPhoto = false
    @State private var isConfirmingCancel = false

    init(title: String, coffee: Coffee, store: CoffeeStore, onSave: @escaping (Coffee, Data?) -> Void) {
        self.title = title
        photos = store.hasPhotos ? store : nil
        asksSize = store.file != nil
        self.onSave = onSave
        _original = State(initialValue: coffee)
        _draft = State(initialValue: coffee)
    }

    private var trimmedName: String {
        draft.name.trimmingCharacters(in: .whitespaces)
    }

    private var hasChanges: Bool { draft != original || newPhoto != nil }

    var body: some View {
        NavigationStack {
            Form {
                CoffeeFields(name: $draft.name, brew: $draft.brew, rating: $draft.rating,
                             size: asksSize ? $draft.size : nil)

                if let photos {
                    PhotoSection(photo: $newPhoto, isLoading: $isLoadingPhoto, savedPhoto: photos.photoURL(of: draft)) {
                        newPhoto = nil
                        draft.photo = nil
                    }
                }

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
                        .disabled(trimmedName.isEmpty || isLoadingPhoto)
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
        onSave(draft, newPhoto?.jpegData(compressionQuality: 0.8))
        dismiss()
    }
}

// MARK: The last build

private struct SavedPhoto: View {
    let url: URL

    var body: some View {
        AsyncImage(url: url) { image in
            image
                .resizable()
                .scaledToFit()
        } placeholder: {
            ProgressView()
        }
        .frame(maxWidth: .infinity, minHeight: 120, maxHeight: 240)
        .accessibilityLabel("Photo of this coffee")
    }
}

private struct PhotoSection: View {
    @Binding var photo: UIImage?
    // The form can't be saved in the meantime, or the photo would be missing.
    @Binding var isLoading: Bool
    // Where the photo is that the coffee already has.
    let savedPhoto: URL?
    let onRemove: () -> Void
    // What was chosen in the picker. The photo itself has to be loaded first.
    @State private var choice: PhotosPickerItem?
    @State private var hasFailed = false

    var body: some View {
        Section("Photo") {
            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 240)
                    .accessibilityLabel("Photo of this coffee")
            } else if let savedPhoto {
                SavedPhoto(url: savedPhoto)
            }

            if isLoading {
                // A photo that's only in iCloud has to be downloaded first.
                ProgressView("Loading the photo…")
            } else if hasFailed {
                Label("This photo can't be opened. Try another one.", systemImage: "exclamationmark.triangle")
            }

            // Runs outside your app, so it needs no permission. You only get what was chosen.
            PhotosPicker(photo == nil && savedPhoto == nil ? "Choose a photo" : "Choose another photo",
                         selection: $choice, matching: .images)
                .onChange(of: choice) { _, item in
                    guard let item else { return }
                    Task { await load(item) }
                }

            if photo != nil || savedPhoto != nil {
                Button("Remove the photo", role: .destructive) {
                    // So that the same photo can be chosen again.
                    choice = nil
                    isLoading = false
                    onRemove()
                }
            }
        }
    }

    private func load(_ item: PhotosPickerItem) async {
        isLoading = true
        let data = try? await item.loadTransferable(type: Data.self)
        let loaded = await data.flatMap(UIImage.init(data:))?.shrunk()
        // Something else was chosen in the meantime.
        guard item == choice else { return }
        isLoading = false
        hasFailed = loaded == nil
        if let loaded { photo = loaded }
    }
}

private extension UIImage {
    // Large enough to fill an iPhone's screen, and much smaller than what the camera takes.
    func shrunk() async -> UIImage? {
        // Never more than 1, because enlarging a small picture only makes its file larger.
        let scale = min(1, 1200 / max(size.width, size.height))
        return await byPreparingThumbnail(ofSize: CGSize(width: size.width * scale, height: size.height * scale))
    }
}

#Preview {
    ScrollView {
        CoffeeLogStartResult()
        CoffeeLogResult()
        CoffeeLogSavingResult()
        CoffeeLogPhotosResult()
    }
}
