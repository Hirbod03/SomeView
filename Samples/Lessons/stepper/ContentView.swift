import SwiftUI

struct ContentView: View {
    @State private var guests = 2

    // Worked out from the guests each time, so the two can't disagree.
    private var pizzas: Int {
        // Dividing whole numbers rounds down. Adding 1 first makes 3 guests get 2 pizzas.
        (guests + 1) / 2
    }

    var body: some View {
        Form {
            Section {
                // A stepper only draws − and +, so the label has to show the value.
                Stepper("Guests: \(guests)", value: $guests, in: 1...10)
            } footer: {
                Text("The range stops people at 1 and 10.")
            }

            Section {
                LabeledContent("Pizzas to order", value: pizzas, format: .number)
            }
        }
    }
}

#Preview {
    ContentView()
}
