import SwiftUI

private enum Order { case name, date }

struct Snippet: View {
    @State private var order = Order.name

    var body: some View {
        Menu("Sort") {
            Button("Name") { order = .name }
            Button("Date") { order = .date }
        }
    }
}
