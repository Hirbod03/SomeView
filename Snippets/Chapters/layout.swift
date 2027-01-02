import SwiftUI

struct Snippet: View {
    var body: some View {
        HStack {
            Text("Brightness")  // as wide as its words
            Spacer()            // takes what's left over
            Text("40%")
        }
        .padding()              // a gap around the row
    }
}
