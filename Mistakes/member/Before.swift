// Error: Value of type 'Text' has no member 'fontsize'
import SwiftUI

struct ContentView: View {
    var body: some View {
        Text("Hello")
            .fontsize(20)
    }
}
