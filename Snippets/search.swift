import SwiftUI

struct Snippet: View {
    let drinks = ["Latte", "Espresso"]
    @State private var query = ""

    var results: [String] {
        drinks.filter { $0.localizedStandardContains(query) }
    }

    var body: some View {
        List(results, id: \.self) { Text($0) }
            .searchable(text: $query)
    }
}
