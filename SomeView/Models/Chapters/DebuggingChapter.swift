import Foundation

extension BasicsContent {
    static let debugging = BasicsContent(
        title: "Finding a mistake",
        summary: "Stop your app at a line and look around.",
        keywords: ["debug", "debugger", "debugging", "breakpoint", "print", "console", "bug", "step", "crash", "log", "variables"],
        intro: ["Sometimes the app runs and there's no error, but what it shows is wrong. Reading the code again rarely helps, because you read what you meant to write.",
                "So look at what really happens. Click a line's number in Xcode, and you've set a breakpoint. When the app gets to that line, it stops before running it. You can see what's in every variable, and go on one line at a time."],
        tryThis: "The average of 4, 5 and 3 should be 4. Run the function, step through it, and tap the line that's wrong.",
        details: ["While the app is paused, hold the pointer over a variable to see its value. All of them are also listed at the bottom of Xcode's window.",
                  "Step Over runs the line and stops at the next one. Step Into goes into the function that the line calls. Continue lets the app run until it gets to a breakpoint again.",
                  "print writes to the console, at the bottom of Xcode's window. That's good for things that happen often, or in an unexpected order. People who use your app don't see it.",
                  "In a view's body, a print has to be written as let _ = print(…), because body can only contain views and declarations. It also shows you how often SwiftUI runs body.",
                  "If the mistake only happens with the 500th coffee, Control-click the breakpoint, choose Edit Breakpoint and give it a condition, such as rating > 5.",
                  "Click a breakpoint to turn it off, or drag it away to remove it. Breakpoints only matter when you run the app from Xcode."],
        code: """
        func average(of ratings: [Int]) -> Double {
            // Shows up in Xcode's console
            print("ratings:", ratings)

            var sum = 0
            for rating in ratings {
                sum += rating
                print("added \\(rating), sum is \\(sum)")
            }
            return Double(sum) / Double(ratings.count)
        }
        """,
        takeaway: "Don't guess. Stop the app where things still look right, and go on until they don't.",
        check: .init(
            prompt: "The app is paused at a breakpoint on the line sum += rating. Has sum already changed?",
            answer: "No, the app stops before it runs the line",
            distractors: ["Yes, it stops right after the line", "Yes, but the screen doesn't show it yet", "No, sum only changes once the function ends"],
            explanation: "Use Step Over to run the line, and watch sum change. That's why a breakpoint works best on the line you suspect, or just before it."))
}
