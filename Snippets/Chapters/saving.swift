import SwiftUI

// A stored property and statements can't be in one place, so SnippetTests compares this
// file with the chapter part by part.

struct Coffee: Identifiable, Codable {
    var id = UUID()
    var name: String
    var rating: Int
}

struct Snippet {
    // A setting, kept under the name "showsRatings"
    @AppStorage("showsRatings") private var showsRatings = true
    var coffees: [Coffee] = []

    // A file in the app's own folder
    let file = URL.documentsDirectory.appending(path: "coffees.json")

    func save() throws {
        // Save
        let data = try JSONEncoder().encode(coffees)
        try data.write(to: file, options: .atomic)
    }

    mutating func load() throws {
        // Load
        let saved = try Data(contentsOf: file)
        coffees = try JSONDecoder().decode([Coffee].self, from: saved)
    }
}
