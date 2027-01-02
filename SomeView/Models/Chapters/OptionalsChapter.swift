import Foundation

extension BasicsContent {
    static let optionals = BasicsContent(
        title: "Optionals",
        summary: "Values that may be missing.",
        keywords: ["optional", "nil", "null", "unwrap", "if let", "??", "question mark", "exclamation mark", "crash"],
        intro: ["Some values aren't always there. Until you've made your first coffee, there's no date for the last one.",
                "In Swift, the type says so. A Date is always a date. A Date? is an optional: it holds either a date or nothing, and nothing is written as nil.",
                "Before you can use the date, you have to take it out of the optional. That's called unwrapping, and there are three common ways to do it."],
        tryThis: "Clear the date, then compare the three ways.",
        details: ["Use if let when the screen should look different without a value. Inside the first part, lastBrewed is an ordinary Date.",
                  "Use ?? when another value can take its place. Here, ?. calls formatted() only if there's a date. If there isn't, the result is nil, and ?? supplies the text.",
                  "Use ! only if a missing value would be a mistake in your own code. It doesn't check, and the app crashes if it finds nil.",
                  "You'll also meet this error: “Value of optional type 'Date?' must be unwrapped to a value of type 'Date'”. It means you used an optional where a real value is needed. Xcode offers to add ?? or !, and ?? is usually the better choice.",
                  "Swift gives you optionals of its own when something can come up empty."],
        code: """
        // A Date?, and nil until you set it
        var lastBrewed: Date?

        // A Coffee?, because there may be no coffees
        let newest = coffees.first

        // An Int?, because not all text is a number
        let rating = Int("four")
        """,
        takeaway: "A question mark in a type means the value may be missing. Decide what happens then, before you use it.",
        check: .init(
            prompt: "Someone types “good” as a rating, and you run let rating = Int(\"good\") ?? 3. What is rating?",
            answer: "3",
            distractors: ["0", "nil", "Nothing, because the app crashes"],
            explanation: "“good” isn't a number, so Int gives nil. Then ?? supplies the 3."))
}
