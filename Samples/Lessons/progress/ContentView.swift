import SwiftUI

struct ContentView: View {
    @State private var fraction = 0.0  // 0 to 1
    @State private var isRunning = false

    var body: some View {
        VStack(spacing: 24) {
            if isRunning && fraction == 0 {
                // Nothing to measure yet, so show a spinner.
                ProgressView("Connecting…")
            } else {
                ProgressView(fraction == 1 ? "Done" : "Downloading…", value: fraction)
                    // Keeps its place, but there's nothing to show before the start.
                    .opacity(isRunning || fraction > 0 ? 1 : 0)
            }

            Button("Start download") {
                fraction = 0
                isRunning = true
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isRunning)
        }
        .padding()
        // Runs when isRunning changes, and stops if this view goes away.
        .task(id: isRunning) {
            guard isRunning else { return }
            // A pretend download. A real one would report how far it is.
            for step in 0...20 {
                withAnimation { fraction = Double(step) / 20 }
                try? await Task.sleep(for: .milliseconds(step == 0 ? 1500 : 120))
                if Task.isCancelled { return }
            }
            isRunning = false
        }
    }
}

#Preview {
    ContentView()
}
