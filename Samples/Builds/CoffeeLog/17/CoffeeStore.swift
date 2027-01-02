import Foundation
import Observation

// The one place that holds the coffees. Every screen reads them here and asks it to change them.
@Observable
class CoffeeStore {
    private(set) var coffees: [Coffee] = []
    // Nil keeps the coffees only in memory, which is enough for a preview.
    private let file: URL?

    init(file: URL?) {
        self.file = file
        load()
    }

    // Nil if there's no coffee with this id, for example because it was deleted.
    func coffee(id: UUID) -> Coffee? {
        coffees.first { $0.id == id }
    }

    func add(_ coffee: Coffee) {
        // At the start, so the newest coffee is on top.
        coffees.insert(coffee, at: 0)
        save()
    }

    // Replaces the coffee that has the same id.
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
        // The first time the app opens, there's no file yet. That isn't an error.
        guard let file, FileManager.default.fileExists(atPath: file.path(percentEncoded: false)) else { return }
        do {
            let data = try Data(contentsOf: file)
            coffees = try JSONDecoder().decode([Coffee].self, from: data)
            print("Loaded \(coffees.count) coffees")
        } catch {
            print("Couldn't load: \(error)")
        }
    }

    // Writes all the coffees, and replaces what was in the file.
    private func save() {
        guard let file else { return }
        do {
            let data = try JSONEncoder().encode(coffees)
            // Atomic means that the old file stays until the new one is complete.
            try data.write(to: file, options: .atomic)
            print("Saved \(coffees.count) coffees")
        } catch {
            print("Couldn't save: \(error)")
        }
    }
}
