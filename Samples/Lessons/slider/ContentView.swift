import SwiftUI

struct ContentView: View {
    // A slider needs a number with decimals, so this is a Double and not an Int.
    @State private var value = 30.0

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "sun.max.fill")
                .font(.system(size: 80))
                .foregroundStyle(.yellow)
                // Follows the slider, and never fades away completely.
                .opacity(0.15 + value / 100 * 0.85)
                .accessibilityHidden(true)

            Text("Brightness: \(Int(value))%")
                .font(.headline)

            // Add step: 10 after the range to snap to every tenth value.
            Slider(value: $value, in: 0...100) {
                Text("Brightness")  // not shown, but read by VoiceOver
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
