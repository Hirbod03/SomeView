import Foundation

struct Coffee: Decodable {
    var name: String
}

struct Snippet {
    var coffees: [Coffee] = []
    var message = ""

    mutating func load(from file: URL) {
        // Passes any error on to whoever calls it
        func readCoffees(from file: URL) throws -> [Coffee] {
            let data = try Data(contentsOf: file)
            return try JSONDecoder().decode([Coffee].self, from: data)
        }

        do {
            coffees = try readCoffees(from: file)
        } catch {
            print(error)
            message = "Your coffees couldn't be opened."
        }
    }
}
