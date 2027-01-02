import SwiftUI

struct Snippet: View {
    var body: some View {
        Image("beach")
            .resizable()
            .scaledToFit()
            .frame(width: 200, height: 200)
    }
}
