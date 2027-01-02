import SwiftUI

struct ContentView: View {
    var body: some View {
        // Side by side: the picture, then the words.
        HStack(alignment: .top, spacing: 12) {
            // In layers, back to front. The alignment puts the time in the corner.
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(.teal)
                    .frame(width: 140, height: 84)
                Text("3:20")
                    .font(.caption)
                    .foregroundStyle(.white)
                    .padding(4)
                    .background(.black, in: .rect(cornerRadius: 4))
                    .padding(6)
            }

            // One below the other, lined up on the left.
            VStack(alignment: .leading, spacing: 4) {
                Text("How to fold a paper crane")
                    .font(.headline)
                Text("Paper Club")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            // Takes the space that's left over, which pushes the rest to the side.
            Spacer(minLength: 0)
        }
        .padding()
        // VoiceOver reads the row in one go, instead of one text at a time.
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ContentView()
}
