// Error: Cannot find 'counter' in scope
import SwiftUI

struct ContentView: View {
    @State private var count = 0

    var body: some View {
        Text("\(counter)")
    }
}
