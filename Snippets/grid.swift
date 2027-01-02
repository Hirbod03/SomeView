import SwiftUI

struct Snippet: View {
    let columns = [GridItem(.fixed(80)), GridItem(.flexible())]

    var body: some View {
        LazyVGrid(columns: columns) {
            ForEach(1...6, id: \.self) { number in
                Text("\(number)")
            }
        }
    }
}
