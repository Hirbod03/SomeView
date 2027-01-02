import Foundation

struct Coffee: Identifiable, Equatable, Codable {
    // A var, because a saved coffee gets its old id back instead of this new one.
    var id = UUID()
    var name: String
    var rating: Int
    var brew: Brew
    // These have a default, so the code that makes a coffee can leave them out.
    var notes = ""
    var date = Date.now
    // Optional, because the coffees in older files don't have one.
    var size: Size?
    // The name of a file in the store's folder for photos. The photo itself would make the log huge.
    var photo: String?
}

enum Size: String, CaseIterable, Codable {
    case small = "Small"
    case medium = "Medium"
    case large = "Large"
}

enum Brew: String, CaseIterable, Codable {
    case espresso = "Espresso"
    case pourOver = "Pour-over"
    case frenchPress = "French press"
    case coldBrew = "Cold brew"
}
