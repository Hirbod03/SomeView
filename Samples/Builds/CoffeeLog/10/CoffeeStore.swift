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
}
