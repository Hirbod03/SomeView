import Foundation

struct Coffee: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var rating: Int
    var brew: Brew
    // These have a default, so the code that makes a coffee can leave them out.
    var notes = ""
    var date = Date.now
}

enum Brew: String, CaseIterable {
    case espresso = "Espresso"
    case pourOver = "Pour-over"
    case frenchPress = "French press"
    case coldBrew = "Cold brew"
}
