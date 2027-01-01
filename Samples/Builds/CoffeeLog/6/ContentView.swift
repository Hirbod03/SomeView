import SwiftUI

struct ContentView: View {
    @State private var name = ""
    @State private var brew = Brew.pourOver
    @State private var rating = 3
    @State private var coffees: [Coffee] = []

    // What was typed, without spaces before or after it.
    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespaces)
    }

    var body: some View {
        Form {
            Section("Name (required)") {
                TextField("Name", text: $name, prompt: Text("Flat white"))
                    .accessibilityLabel("Name")
            }

            Section {
                Picker("Brew", selection: $brew) {
                    ForEach(Brew.allCases, id: \.self) { brew in
                        Text(brew.rawValue)
                    }
                }

                Stepper(value: $rating, in: 1...5) {
                    VStack(alignment: .leading) {
                        Text("Rating")
                        RatingView(rating: rating)
                    }
                }
            }

            Section {
                Button("Log coffee", action: logCoffee)
                    .disabled(trimmedName.isEmpty)
            }

            if !coffees.isEmpty {
                Section("Your coffees") {
                    ForEach(coffees) { coffee in
                        CoffeeRow(coffee: coffee)
                    }
                }
            }
        }
    }

    private func logCoffee() {
        // At the start, so the newest coffee is on top.
        coffees.insert(Coffee(name: trimmedName, rating: rating, brew: brew), at: 0)
        // The brew stays, because people often make the next one the same way.
        name = ""
        rating = 3
    }
}

#Preview {
    ContentView()
}
