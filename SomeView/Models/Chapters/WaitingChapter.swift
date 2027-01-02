import Foundation

extension BasicsContent {
    static let waiting = BasicsContent(
        title: "Work that takes time",
        summary: "Waiting for something without freezing the screen.",
        keywords: ["async", "await", "concurrency", "task", "thread", "main thread", "freeze", "hang", "background", "slow", "@MainActor", "@concurrent"],
        intro: ["Most code is done before you notice. An answer from a server can take seconds, and the screen has to keep working in the meantime.",
                "A function that may have to wait is marked with async. You write await in front of the call. At that point your function pauses, and the app is free to do other things. When the result is there, it goes on with the next line."],
        tryThis: "Start loading, then tap the heart while it's busy. Do it both ways.",
        details: ["Only async code can use await, and a button's action isn't async. Put the call in a Task, which starts async work from ordinary code.",
                  "For work that belongs to a screen, use the task modifier. It starts when the view appears, and it's canceled if the view goes away first. So nobody waits for an answer that no one will see.",
                  "await can be combined with try, if the work can also fail. The order is always try await.",
                  "async doesn't mean “in the background”. It only lets your code step aside while it waits for someone else, such as a server. In a new Xcode project, your own functions run on the main thread, async or not. If one of them has a lot to do itself, such as going through a huge file, it still blocks the screen. Since Swift 6.2, you can mark it with @concurrent to run it somewhere else."],
        code: """
        struct MenuScreen: View {
            @State private var drinks: [String] = []

            var body: some View {
                NavigationStack {
                    List(drinks, id: \\.self) { Text($0) }
                        // Runs when the screen appears
                        .task { drinks = await loadDrinks() }
                        .toolbar {
                            Button("Reload") {
                                // A button needs a Task of its own
                                Task { drinks = await loadDrinks() }
                            }
                        }
                }
            }

            func loadDrinks() async -> [String] {
                // Stands for a slow answer
                try? await Task.sleep(for: .seconds(2))
                return ["Latte", "Espresso"]
            }
        }
        """,
        takeaway: "await is where your code steps aside. The screen keeps working until the result is there.",
        check: .init(
            prompt: "A function reaches a line with await, and the answer takes three seconds. What happens to the screen?",
            answer: "It keeps responding, and the function goes on afterward",
            distractors: ["It freezes for three seconds", "It keeps responding, and the function goes on without the answer", "It closes and opens again when the answer is there"],
            explanation: "Only the function pauses. Its next line runs once the answer has arrived, and until then the app can draw and respond to taps."))
}
