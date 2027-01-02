import SwiftUI

struct Snippet: View {
    var body: some View {
        // VoiceOver reads the card as “Latte, 4.50, sold out”
        HStack {
            Image("latte-photo-2")
                .accessibilityHidden(true)  // the name says it
            VStack(alignment: .leading) {
                Text("Latte").font(.headline)
                Text("4.50")
            }
            Spacer()
            Label("Sold out", systemImage: "xmark.circle")
                .foregroundStyle(.red)
        }
        .accessibilityElement(children: .combine)
    }
}
