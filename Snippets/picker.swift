import SwiftUI

struct Snippet: View {
    @State private var size = "M"

    var body: some View {
        Picker("Size", selection: $size) {
            Text("Small").tag("S")
            Text("Medium").tag("M")
            Text("Large").tag("L")
        }
    }
}
