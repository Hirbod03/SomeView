// Error: Cannot pass function of type '() async -> Void' to parameter expecting synchronous function type
import SwiftUI

func loadDrinks() async -> [String] { ["Latte"] }

struct ContentView: View {
    @State private var drinks: [String] = []

    var body: some View {
        Button("Load") {
            drinks = await loadDrinks()
        }
    }
}
