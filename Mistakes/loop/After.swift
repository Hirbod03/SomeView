import SwiftUI

struct ContentView: View {
    let names = ["Ana", "Ben"]

    var body: some View {
        VStack {
            ForEach(names, id: \.self) { name in
                Text(name)
            }
        }
    }
}
