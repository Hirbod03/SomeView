import SwiftUI

struct Snippet: View {
    @State private var offset = CGSize.zero

    var body: some View {
        Circle()
            .offset(offset)
            .gesture(
                DragGesture()
                    .onChanged { offset = $0.translation }
                    .onEnded { _ in offset = .zero }
            )
    }
}
