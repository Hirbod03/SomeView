import Foundation

enum Brew: String, CaseIterable {
    case espresso = "Espresso"
    case pourOver = "Pour-over"
    case frenchPress = "French press"

    var minutes: Int {
        switch self {
        case .espresso: 1
        case .pourOver: 3
        case .frenchPress: 4
        }
    }
}

struct Coffee: Identifiable {
    let id = UUID()
    var name: String
    var rating: Int
    var brew: Brew
}

let coffees = [
    Coffee(name: "Latte", rating: 4, brew: .espresso),
    Coffee(name: "Kenya", rating: 2, brew: .pourOver)
]
let good = coffees.filter { $0.rating > 3 }

// The same, without the short name
let alsoGood = coffees.filter { coffee in
    coffee.rating > 3
}
