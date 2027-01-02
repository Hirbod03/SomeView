import Foundation

enum Brew: String, Codable { case espresso, filter }

struct Coffee: Codable {
    var name: String
    var brew: Brew
}
