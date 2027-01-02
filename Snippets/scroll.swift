import SwiftUI

struct Snippet: View {
    var body: some View {
        ScrollView {
            HStack {
                ForEach(1...20, id: \.self) { number in
                    Text("Card \(number)")
                        .frame(width: 160, height: 90)
                }
            }
        }
    }
}
