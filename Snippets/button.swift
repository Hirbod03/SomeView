import SwiftUI

struct Snippet: View {
    @State private var name = ""

    var body: some View {
        TextField("Name", text: $name)
        Button("Add") { add(name) }
            .disabled(name.isEmpty)
    }

    private func add(_ name: String) { }
}
