import SwiftUI

struct ContentView: View {
    @State private var taps = 0

    var body: some View {
        Button("Tapped \(taps) times") {
            taps += 1
        }
        .buttonStyle(.borderedProminent)
    }
}

#Preview {
    ContentView()
}
