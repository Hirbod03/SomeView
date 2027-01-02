import SwiftUI

struct ContentView: View {
    @State private var name = ""
    @State private var brew = Brew.pourOver
    @State private var rating = 3
    // Nil until the first coffee is logged.
    @State private var lastCoffee: Coffee?

    var body: some View {
        Form {
            Section("Name") {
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
                Button("Log coffee") {
                    lastCoffee = Coffee(name: name, rating: rating, brew: brew)
                }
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
}

#Preview {
    ContentView()
}
