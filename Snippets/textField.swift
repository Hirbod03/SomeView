import SwiftUI

struct Snippet: View {
    @State private var city = ""

    var body: some View {
        TextField("City", text: $city)
            .onSubmit { search(for: city) }
    }

    private func search(for city: String) { }
}
