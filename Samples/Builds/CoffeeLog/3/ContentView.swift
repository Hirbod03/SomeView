import SwiftUI

struct ContentView: View {
    @State private var name = ""
    @State private var brew = Brew.pourOver
    @State private var rating = 3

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
        }
    }
}

#Preview {
    ContentView()
}
