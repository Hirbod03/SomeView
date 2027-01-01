import SwiftUI

extension Sample {
    private static let folder = Bundle.main.bundleURL.appending(path: "Samples")

    /// The file inside the app, for sharing it.
    var bundledURL: URL? { url(in: Self.folder) }

    var code: String? {
        bundledURL.flatMap { try? String(contentsOf: $0, encoding: .utf8) }
    }
}

/// Opens complete files, to read, copy or send to a Mac.
struct WholeFileButton: View {
    let files: [Sample]
    @State private var isPresented = false

    var body: some View {
        Button(files.count == 1 ? "Show the whole file" : "Show the files", systemImage: "doc.text") {
            isPresented = true
        }
        .sheet(isPresented: $isPresented) {
            ScrollView {
                ForEach(files) { CodeBlock(code: $0.code ?? "") }
            }
        }
    }
}
