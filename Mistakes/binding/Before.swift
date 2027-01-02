// Error: Cannot convert value of type 'String' to expected argument type 'Binding<String>'
import SwiftUI

struct ContentView: View {
    @State private var name = ""

    var body: some View {
        TextField("Name", text: name)
    }
}
