// Error: Type 'Coffee' does not conform to protocol 'Decodable'
import Foundation

enum Brew { case espresso, filter }

struct Coffee: Codable {
    var name: String
    var brew: Brew
}
