import SwiftUI

struct Card: View {
    let isHighlighted: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(isHighlighted ? .orange : .teal)
            .frame(width: 140, height: 140)
    }
}

struct ContentView: View {
    @State private var isHighlighted = false
    @State private var offset = CGSize.zero

    var body: some View {
        VStack(spacing: 40) {
            Card(isHighlighted: isHighlighted)
                .offset(offset)
                .onTapGesture {
                    isHighlighted.toggle()
                }
                .gesture(
                    DragGesture()
                        .onChanged { offset = $0.translation }
                        .onEnded { _ in
                            // The change is animated, so the card slides back.
                            withAnimation { offset = .zero }
                        }
                )
                // VoiceOver skips the card, because the button does the same job.
                .accessibilityHidden(true)

            // Nothing on the card says that it can be tapped, so offer a visible way too.
            Button(isHighlighted ? "Remove highlight" : "Highlight") {
                isHighlighted.toggle()
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
        }
    }
}

#Preview {
    ContentView()
}
