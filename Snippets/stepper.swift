import SwiftUI

struct Snippet: View {
    @State private var count = 4

    var body: some View {
        Stepper("Tickets: \(count)", value: $count, in: 0...10, step: 2)
    }
}
