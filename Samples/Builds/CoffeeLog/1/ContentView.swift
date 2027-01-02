import SwiftUI

struct ContentView: View {
    // Made up for now, to see a coffee on screen.
    let coffee = Coffee(name: "Flat white", rating: 4, brew: .espresso)

    var body: some View {
        VStack(spacing: 8) {
            Text(coffee.name)
                .font(.title.bold())
            Text(coffee.brew.rawValue)
            Text("\(coffee.rating) of 5 stars")
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
