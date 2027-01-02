import SwiftUI

struct ContentView: View {
    @State private var name = ""
    @State private var brew = Brew.pourOver
    @State private var rating = 3
    // Nil until the first coffee is logged.
    @State private var lastCoffee: Coffee?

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

            if let coffee = lastCoffee {
                Section("Last coffee") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(coffee.name)
                            .font(.headline)
                        Text(coffee.brew.rawValue)
                            .foregroundStyle(.secondary)
                        RatingView(rating: coffee.rating)
                    }
                }
            }
        }
    }

    private func logCoffee() {
        lastCoffee = Coffee(name: trimmedName, rating: rating, brew: brew)
        // The brew stays, because people often make the next one the same way.
        name = ""
        rating = 3
    }
}

#Preview {
    ContentView()
}
