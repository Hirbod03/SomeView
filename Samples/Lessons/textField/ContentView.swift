import SwiftUI

struct ContentView: View {
    @State private var text = ""
    @State private var nickname = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Stays visible. The prompt disappears as soon as someone types.
            Text("Nickname")
                .font(.subheadline)

            TextField("Nickname", text: $text, prompt: Text("Required"))
                // Without this, VoiceOver only reads the prompt.
                .accessibilityLabel("Nickname")
                .textFieldStyle(.roundedBorder)
                // Many names look like spelling mistakes, so don't correct them.
                .autocorrectionDisabled()
                .submitLabel(.done)
                // Runs when someone presses return, which says Done here.
                .onSubmit { save() }

            if !nickname.isEmpty {
                Text("Hello, \(nickname)")
                    .font(.title2)
                    .padding(.top)
            }
        }
        .padding()
    }

    private func save() {
        // Spaces at the ends are usually typed by accident.
        nickname = text.trimmingCharacters(in: .whitespaces)
    }
}

#Preview {
    ContentView()
}
