import SwiftUI

struct Attachment: Identifiable {
    let id = UUID()
    let name: String
    let symbol: String
}

struct ContentView: View {
    @State private var attachments: [Attachment] = []

    var body: some View {
        // The stack provides the bar at the top, which holds the menu.
        NavigationStack {
            List(attachments) { attachment in
                Label(attachment.name, systemImage: attachment.symbol)
            }
            .navigationTitle("Attachments")
            .toolbar {
                Menu {
                    // These only add a row. A real app would open the camera here.
                    Button("Take Photo", systemImage: "camera") {
                        add("Photo", symbol: "photo")
                    }
                    Button("Choose File", systemImage: "folder") {
                        add("File", symbol: "doc")
                    }
                    Button("Scan Document", systemImage: "doc.viewfinder") {
                        add("Scan", symbol: "doc.text")
                    }
                } label: {
                    // The bar shows only the icon. VoiceOver reads the word.
                    Label("Add", systemImage: "plus")
                }
            }
        }
    }

    private func add(_ name: String, symbol: String) {
        attachments.append(Attachment(name: name, symbol: symbol))
    }
}

#Preview {
    ContentView()
}
