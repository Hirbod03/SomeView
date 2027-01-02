import SwiftUI

struct Snippet: View {
    @State private var size = 20.0

    var body: some View {
        Slider(value: $size, in: 10...40, step: 5)
    }
}
