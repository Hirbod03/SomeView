import SwiftUI

struct ContentView: View {
    var body: some View {
        // Large text may not fit on the screen, so let people scroll.
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                // Each style is a role, not a size. All of them grow with
                // the text size that someone has chosen in Settings.
                Text("The quick brown fox")
                    .font(.largeTitle)
                    // Lets VoiceOver users jump from heading to heading.
                    .accessibilityAddTraits(.isHeader)

                Text("A short story about a long jump")
                    .font(.headline)

                Text("The quick brown fox jumps over the lazy dog, then stops for a nap. The dog doesn't notice.")
                    .font(.body)

                // The asterisks make a word bold, as in Markdown.
                Text("Reading time: **1 minute**")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            // Without this, the column is only as wide as its longest line.
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }
}

#Preview {
    ContentView()
}
