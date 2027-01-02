import Foundation
import Observation

// What can go wrong with the file, in words for the people who use the app.
enum Problem: String {
    case unreadable = "Your saved coffees couldn't be read. They're still on this device, in a separate file."
    case unsaved = "Your latest change isn't saved. Check if this device has storage left, then try again."
    case photoUnsaved = "Your coffee is saved, but its photo isn't. Check if this device has storage left, then choose it again."
}

// The one place that holds the coffees. Every screen reads them here and asks it to change them.
@Observable
class CoffeeStore {
    private(set) var coffees: [Coffee] = []
    // Nil while all is well.
    private(set) var problem: Problem?
    private var loadFailed = false
    // Nil keeps the coffees only in memory, which is enough for a preview.
    private let file: URL?
    // Next to the file with the coffees.
    private var photoFolder: URL? { file?.deletingLastPathComponent().appending(path: "Photos") }

    init(file: URL?) {
        self.file = file
        load()
    }

    // Nil if there's no coffee with this id, for example because it was deleted.
    func coffee(id: UUID) -> Coffee? {
        coffees.first { $0.id == id }
    }

    // Nil if the coffee has no photo.
    func photoURL(of coffee: Coffee) -> URL? {
        guard let name = coffee.photo else { return nil }
        return photoFolder?.appending(path: name)
    }

    func add(_ coffee: Coffee, photo: Data? = nil) {
        // At the start, so the newest coffee is on top.
        coffees.insert(coffee, at: 0)
        save()
        if let photo { setPhoto(photo, at: 0) }
    }

    // Replaces the coffee that has the same id.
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

    // The photo gets a file of its own, and the coffee only remembers the file's name.
    private func setPhoto(_ photo: Data, at index: Int) {
        guard let photoFolder else { return }
        // A new name for each photo, so nothing on the screen can mix up the old and the new one.
        let name = "\(UUID().uuidString).jpg"
        do {
            // Does nothing if the folder is there already.
            try FileManager.default.createDirectory(at: photoFolder, withIntermediateDirectories: true)
            try photo.write(to: photoFolder.appending(path: name), options: .atomic)
            coffees[index].photo = name
            save()
        } catch {
            // If the coffee isn't saved either, that matters more.
            if problem != .unsaved { problem = .photoUnsaved }
        }
    }

    // Only ever the photos of a coffee that has just changed or gone. Deleting every photo that no
    // coffee uses sounds simpler, but if the log couldn't be read, that would be all of them.
    private func deletePhotos(_ names: [String]) {
        // If saving failed, the file still has the old coffees, and they need their photos.
        guard let photoFolder, problem != .unsaved else { return }
        for name in names {
            try? FileManager.default.removeItem(at: photoFolder.appending(path: name))
        }
    }

    private func load() {
        // The first time the app opens, there's no file yet. That isn't an error.
        guard let file, FileManager.default.fileExists(atPath: file.path(percentEncoded: false)) else { return }
        do {
            let data = try Data(contentsOf: file)
            coffees = try JSONDecoder().decode([Coffee].self, from: data)
        } catch {
            // Move the file out of the way, or the next save would replace it for good.
            let copy = file.deletingLastPathComponent().appending(path: "unreadable-\(UUID().uuidString).json")
            try? FileManager.default.moveItem(at: file, to: copy)
            loadFailed = true
            problem = .unreadable
        }
    }

    // Writes all the coffees, and replaces what was in the file. The list calls it to try again.
    func save() {
        guard let file else { return }
        do {
            let data = try JSONEncoder().encode(coffees)
            // Atomic means that the old file stays until the new one is complete.
            try data.write(to: file, options: .atomic)
            // Coffees that couldn't be read are still missing, so that message comes back.
            problem = loadFailed ? .unreadable : nil
        } catch {
            problem = .unsaved
        }
    }
}
