import SwiftUI

struct ContentView: View {
    let nickname: String?

    var body: some View {
        Text(nickname ?? "No nickname")
    }
}
