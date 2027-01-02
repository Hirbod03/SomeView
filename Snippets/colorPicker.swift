import SwiftUI

struct Snippet: View {
    @State private var color = Color.yellow

    var body: some View {
        ColorPicker("Highlight", selection: $color, supportsOpacity: false)
    }
}
