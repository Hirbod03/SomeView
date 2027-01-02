import Foundation

struct Coffee: Identifiable {
    let id = UUID()
    var name: String
    var rating: Int
    var brew: Brew
}

enum Brew: String, CaseIterable {
    case espresso = "Espresso"
    case pourOver = "Pour-over"
    case frenchPress = "French press"
    case coldBrew = "Cold brew"
}
