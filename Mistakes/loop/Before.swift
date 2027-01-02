// Error: Closure containing control flow statement cannot be used with result builder 'ViewBuilder'
import SwiftUI

struct ContentView: View {
    let names = ["Ana", "Ben"]

    var body: some View {
        VStack {
            for name in names {
                Text(name)
            }
        }
    }
}
