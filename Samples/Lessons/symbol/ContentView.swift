import SwiftUI

struct ContentView: View {
    @State private var bounces = 0

    var body: some View {
        VStack(spacing: 24) {
            // You can look up the names in SF Symbols, Apple's free Mac app.
            Image(systemName: "cloud.sun.rain.fill")
                .font(.system(size: 96))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.teal)
                // Plays each time the value changes.
                .symbolEffect(.bounce, value: bounces)
                // Says what the picture means, for people who can't see it.
                .accessibilityLabel("Sun, clouds and rain")

            // A label puts a symbol next to a word. One font sets the size of both.
            Label("Take an umbrella", systemImage: "umbrella.fill")
                .font(.headline)

            Button("Bounce") {
                bounces += 1
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
        }
    }
}

#Preview {
    ContentView()
}
