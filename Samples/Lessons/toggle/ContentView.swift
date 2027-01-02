import SwiftUI

struct ContentView: View {
    @State private var isOn = false
    @State private var isFavorite = false

    var body: some View {
        // A form groups controls and styles them like the Settings app.
        Form {
            Section {
                // The $ passes a binding, so the toggle can change the value too.
                Toggle("Airplane Mode", systemImage: "airplane", isOn: $isOn)
            } footer: {
                // No Save button: the change applies as soon as the switch moves.
                Text(isOn ? "Mobile data is off." : "Mobile data is on.")
            }

            Section {
                // The same component with a different style.
                Toggle("Favorite", systemImage: "star", isOn: $isFavorite)
                    .toggleStyle(.button)
            }
        }
    }
}

#Preview {
    ContentView()
}
