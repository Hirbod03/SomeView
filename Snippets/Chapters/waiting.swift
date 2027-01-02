import SwiftUI

struct MenuScreen: View {
    @State private var drinks: [String] = []

    var body: some View {
        NavigationStack {
            List(drinks, id: \.self) { Text($0) }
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
