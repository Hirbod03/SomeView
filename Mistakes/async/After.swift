import SwiftUI

func loadDrinks() async -> [String] { ["Latte"] }

struct ContentView: View {
    @State private var drinks: [String] = []

    var body: some View {
        Button("Load") {
            Task { drinks = await loadDrinks() }
        }
    }
}
