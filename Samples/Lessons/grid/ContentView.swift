import SwiftUI

struct Tile: View {
    let number: Int
    let isSelected: Bool

    var body: some View {
        Text("\(number)")
            .font(.title2.bold())
            .foregroundStyle(isSelected ? .black : .white)
            .frame(maxWidth: .infinity, minHeight: 80)
            .background(isSelected ? .orange : .blue, in: .rect(cornerRadius: 8))
    }
}

struct ContentView: View {
    // As many columns as fit, each at least 80 points wide. Turn the phone to see more.
    private let columns = [GridItem(.adaptive(minimum: 80))]

    // Nil means that nothing is selected.
    @State private var selected: Int?

    var body: some View {
        // A grid doesn't scroll by itself.
        ScrollView {
            LazyVGrid(columns: columns) {
                ForEach(1...60, id: \.self) { number in
                    Button {
                        selected = number
                    } label: {
                        Tile(number: number, isSelected: number == selected)
                    }
                    // Tells VoiceOver what the color tells everyone else.
                    .accessibilityAddTraits(number == selected ? .isSelected : [])
                }
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}
