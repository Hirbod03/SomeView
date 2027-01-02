import SwiftUI

struct DrinkList: View {
    @State private var drinks = ["Latte"]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack {
            ForEach(drinks, id: \.self) { drink in
                Text(drink)
                    .transition(reduceMotion ? .opacity
                                : .move(edge: .leading).combined(with: .opacity))
            }
            Button("Add espresso") {
                withAnimation { drinks.append("Espresso") }
            }
            .disabled(drinks.contains("Espresso"))
        }
    }
}
