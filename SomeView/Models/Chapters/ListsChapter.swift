import Foundation

extension BasicsContent {
    static let lists = BasicsContent(
        title: "Lists from your data",
        summary: "Add, remove, search and sort, and keep the rows right.",
        keywords: ["ForEach", "Identifiable", "id", "UUID", "identity", "array", "filter", "sort", "search", "searchable", "delete"],
        intro: ["A list on screen follows an array in your code. Add a coffee to the array and a row appears. Remove one and its row goes. You only ever change the array.",
                "To keep up, SwiftUI has to know which row belongs to which coffee. It goes by each row's identity, a value that has to be different for every item. A name won't do, because two coffees can both be called Latte."],
        tryThis: "Compare the rows with the array, then delete the last row. Start again, and do the same with an id for each coffee.",
        details: ["With the name as identity, both lattes were “Latte”. SwiftUI showed the first one twice, and deleting the last row removed the wrong coffee. Nothing crashes. The only hint is a warning in Xcode's console that the results are undefined, so don't count on the mistake always looking like this.",
                  "With Identifiable, each coffee brings its own id. A UUID is a long random value, so in practice no two are the same. It's made once, when the coffee is created, and stays the same when you rename the coffee or move it.",
                  "Searching and sorting only change what's shown, so leave your array as it is. filter and sorted both return a new array. Work out what to show from your coffees and the search text, and give the list that.",
                  "Take care when you delete from a list that's filtered or sorted. onDelete gives you positions among the rows on screen, and those are different from the positions in your array. Use them to look up ids, then remove the coffees with those ids.",
                  "The searchable modifier adds the search field. It needs a NavigationStack around the list, which has a lesson of its own."],
        code: """
        struct CoffeeList: View {
            @State private var coffees = [
                Coffee(name: "Latte", rating: 2, brew: .pourOver),
                Coffee(name: "Latte", rating: 5, brew: .espresso)
            ]
            @State private var search = ""

            // What to show. It's worked out again on every change.
            private var shown: [Coffee] {
                coffees
                    .filter {
                        search.isEmpty
                            || $0.name.localizedStandardContains(search)
                    }
                    .sorted { $0.rating > $1.rating }
            }

            var body: some View {
                NavigationStack {
                    List {
                        // No id needed: Coffee is Identifiable.
                        ForEach(shown) { coffee in
                            Text("\\(coffee.name), \\(coffee.rating) of 5")
                        }
                        .onDelete { positions in
                            let ids = positions.map { shown[$0].id }
                            coffees.removeAll { ids.contains($0.id) }
                        }

                        Button("Add a mocha") {
                            coffees.append(Coffee(name: "Mocha", rating: 4,
                                                  brew: .espresso))
                        }
                    }
                    .searchable(text: $search)
                }
            }
        }
        """,
        takeaway: "Change the array, and the rows follow. Give every item an id that no other item has and that never changes.",
        check: .init(
            prompt: "A list uses ForEach(coffees, id: \\.name), and two coffees are called Latte. What's the problem?",
            answer: "SwiftUI can't tell their rows apart",
            distractors: ["The array can't hold both of them", "The code doesn't compile without a UUID", "The list can't be sorted by name"],
            explanation: "The array is fine, and so is the code. But both rows have the same identity, so the list can show the wrong thing. An id of its own for each coffee solves it."))
}
