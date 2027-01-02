// Error: Type '()' cannot conform to 'View'
import SwiftUI

struct ContentView: View {
    @State private var count = 0

    var body: some View {
        count += 1
        Text("\(count)")
    }
}
