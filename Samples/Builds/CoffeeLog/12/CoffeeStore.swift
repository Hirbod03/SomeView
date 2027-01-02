import Foundation
import Observation

// The one place that holds the coffees. Every screen reads them here and asks it to change them.
@Observable
class CoffeeStore {
    private(set) var coffees: [Coffee] = []

    // Nil if there's no coffee with this id, for example because it was deleted.
    func coffee(id: UUID) -> Coffee? {
        coffees.first { $0.id == id }
    }

    func add(_ coffee: Coffee) {
        // At the start, so the newest coffee is on top.
        coffees.insert(coffee, at: 0)
    }

    // Replaces the coffee that has the same id.
    func update(_ coffee: Coffee) {
        if let index = coffees.firstIndex(where: { $0.id == coffee.id }) {
            coffees[index] = coffee
        }
    }

    func delete(_ ids: [UUID]) {
        coffees.removeAll { ids.contains($0.id) }
    }
}
