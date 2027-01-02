import Foundation

extension BasicsContent {
    static let saving = BasicsContent(
        title: "Saving data",
        summary: "What's left when your app closes.",
        keywords: ["save", "load", "store", "persistence", "file", "Codable", "JSON", "@AppStorage", "UserDefaults", "SwiftData", "Core Data", "database", "Keychain"],
        intro: ["Everything in @State and in your classes is in memory. It's gone when the app closes, and that isn't only up to the person using it. iOS also closes apps in the background when it needs their memory, and it doesn't always tell them first.",
                "So an app has two jobs: save when something changes, and load when it opens."],
        tryThis: "Add coffees, then close the app and open it again. Try it with and without saving.",
        details: ["For a setting, such as whether to show ratings, use @AppStorage. It works like @State, but the value is kept under a name you choose. It's meant for small, simple values.",
                  "For a list of your own things, write them to a file. Add the word Codable to your type, and Swift can turn it into JSON and back. That works if the types of all its properties are Codable too, and the common ones, like String, Int and Date, already are.",
                  "For thousands of things, or things that refer to each other, look at SwiftData, Apple's framework for storing data. It loads only what you need, where a file is always read and written as a whole.",
                  "None of these is a place for passwords. iOS has the Keychain for those.",
                  "Think ahead when you change a type. If you give Coffee a new property, the files that people already have don't contain it, and decoding them fails. If the property is an optional, it's nil for those coffees, and everything still loads."],
        code: """
        struct Coffee: Identifiable, Codable {
            var id = UUID()
            var name: String
            var rating: Int
        }

        // A setting, kept under the name "showsRatings"
        @AppStorage("showsRatings") private var showsRatings = true

        // A file in the app's own folder
        let file = URL.documentsDirectory.appending(path: "coffees.json")

        // Save
        let data = try JSONEncoder().encode(coffees)
        try data.write(to: file, options: .atomic)

        // Load
        let saved = try Data(contentsOf: file)
        coffees = try JSONDecoder().decode([Coffee].self, from: saved)
        """,
        takeaway: "Memory doesn't last. Save when something changes, not when the app closes.",
        check: .init(
            prompt: "Someone logs a coffee and switches to another app. An hour later, iOS closes yours. When should the coffee have been saved?",
            answer: "When it was logged",
            distractors: ["Just before iOS closed the app", "The next time the app opens", "Never, because iOS keeps @State for you"],
            explanation: "An app in the background can be closed without a warning. If every change is saved right away, there's nothing to lose."))
}
