// Error: Value of optional type 'String?' must be unwrapped to a value of type 'String'
import SwiftUI

struct ContentView: View {
    let nickname: String?

    var body: some View {
        Text(nickname)
    }
}
