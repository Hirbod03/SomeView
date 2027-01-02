import Foundation

struct Drink: Decodable {
    let name: String
    let price: Double
}

enum MenuState {
    case loading
    case loaded([Drink])
    case failed
}

func loadMenu(from url: URL) async throws -> [Drink] {
    let (data, response) = try await URLSession.shared.data(from: url)
    guard let response = response as? HTTPURLResponse,
          response.statusCode == 200 else {
        throw URLError(.badServerResponse)
    }
    return try JSONDecoder().decode([Drink].self, from: data)
}
