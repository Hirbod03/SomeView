import SwiftUI

struct ContentView: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 20) {
            Text("Taps: \(taps)")
                .font(.title)

            // The main action, so it's the only prominent button here.
            Button("Tap me") {
                taps += 1
            }
            .buttonStyle(.borderedProminent)

            // The role says that this loses something. iOS shows it in red.
            Button("Reset", role: .destructive) {
                taps = 0
            }
            .buttonStyle(.bordered)
            .disabled(taps == 0)
        }
        // Applies to both buttons, and makes them easier to hit.
        .controlSize(.large)
    }
}

#Preview {
    ContentView()
}
