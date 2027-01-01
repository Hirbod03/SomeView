import SwiftUI

struct ContentView: View {
    @State private var name = ""
    @State private var brew = Brew.pourOver

    var body: some View {
        Form {
            Section("Name") {
                TextField("Name", text: $name, prompt: Text("Flat white"))
                    .accessibilityLabel("Name")
            }

            Section {
                Picker("Brew", selection: $brew) {
                    ForEach(Brew.allCases, id: \.self) { brew in
                        Text(brew.rawValue)
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
