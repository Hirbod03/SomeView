import Foundation

extension BasicsContent {
    static let internet = BasicsContent(
        title: "Data from the internet",
        summary: "Asking a server, and everything that can come back.",
        keywords: ["network", "internet", "server", "API", "URL", "URLSession", "request", "download", "JSON", "Decodable", "HTTP", "status code", "404", "offline", "loading", "REST", "fetch"],
        intro: ["Apps get weather, messages and menus from a server. Your app asks for a URL, as a browser does, but the answer is data instead of a page. Most often it's JSON.",
                "On your desk, the answer comes at once. On a train it's slow, or never comes. So a screen with data from the internet has to show three things: that it's loading, what it got, and that it failed."],
        tryThis: "Choose what the server does, then load the menu.",
        details: ["URLSession does the asking. You get two things back: the data, and a response that says how it went.",
                  "Look at the response. When a server answers “404, not found”, that's an answer like any other for URLSession, and it doesn't throw an error. It only throws if there was no answer, such as without a connection.",
                  "Describe only the parts of the JSON that you need. Your type is Decodable, which is the half of Codable that reads. Names have to match the ones in the JSON, and anything you leave out is ignored.",
                  "Keep the three situations in one enum instead of in separate properties. Then the screen can't be loading and failed at once, and Swift reminds you to show each of them.",
                  "When it fails, offer a way to try again. The connection is often back a moment later."],
        code: """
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
        """,
        takeaway: "Loading, loaded, failed. Design all three, because people will see all three.",
        check: .init(
            prompt: "The server answers with “404, not found”. What does URLSession do?",
            answer: "It returns the answer, and your code has to check the status",
            distractors: ["It throws an error", "It asks again until it works", "It returns nil instead of data"],
            explanation: "For URLSession, any answer from the server is a success. It throws only if it couldn't get one."))
}
