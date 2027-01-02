import SwiftUI

struct ContentView: View {
    private let flavors = ["Vanilla", "Mint", "Mango", "Coffee", "Lemon", "Hazelnut"]
    private let servings = ["Cone", "Cup"]

    @State private var flavor = "Vanilla"
    @State private var serving = "Cone"

    var body: some View {
        Form {
            // Six options don't fit side by side, so this one opens a menu.
            Picker("Flavor", selection: $flavor) {
                // Each option is its own ID, which works because no two are the same.
                ForEach(flavors, id: \.self) { Text($0) }
            }
            .pickerStyle(.menu)

            // A segmented picker doesn't show its label, so the section has a title.
            Section("Served in") {
                Picker("Served in", selection: $serving) {
                    ForEach(servings, id: \.self) { Text($0) }
                }
                .pickerStyle(.segmented)
            }

            Section("Your order") {
                Text("\(flavor), in a \(serving.lowercased())")
            }
        }
    }
}

#Preview {
    ContentView()
}
