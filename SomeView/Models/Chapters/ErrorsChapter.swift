import Foundation

extension BasicsContent {
    static let errors = BasicsContent(
        title: "When something fails",
        summary: "Code that can go wrong, and what to do then.",
        keywords: ["error", "throws", "throw", "try", "catch", "do", "exception", "try?", "try!", "crash", "file"],
        intro: ["Some code can fail even if you made no mistake. A file may be missing or damaged, and a connection may drop.",
                "In Swift, a function that can fail is marked with throws. You write try in front of the call, and if you forget, Xcode tells you. When the function fails, it throws an error, which is a value that says what went wrong.",
                "Where that error ends up is your decision. These are the three ways to call such a function."],
        tryThis: "Damage the file, then compare the three ways.",
        details: ["Use do and catch when people should know, or when you can do something about it. The first line that fails ends the do part, and the code goes on in catch. In there, error is what was thrown.",
                  "Use try? when it doesn't matter why it failed. You get an optional, which is nil if something went wrong. That also hides the reason from you, so it's a poor choice while you're still looking for a bug.",
                  "Use try! only if a failure would be a mistake in your own code. The app crashes if it happens.",
                  "You can also pass the problem on. Mark your own function with throws, and it can use try without a catch. Then whoever calls it has to decide.",
                  "Errors have messages for programmers. Tell people in your own words what happened, and what they can do now."],
        code: """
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
        """,
        takeaway: "try marks the places where code can fail. Decide at each one whether people need to know.",
        check: .init(
            prompt: "A do part has three lines with try, and the first one fails. What runs next?",
            answer: "The catch part",
            distractors: ["The second line", "The other two lines, then the catch part", "Nothing, because the app crashes"],
            explanation: "An error ends the do part at once. The lines after it are skipped, so they can count on everything before them having worked."))
}
