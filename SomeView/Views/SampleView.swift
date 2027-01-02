import SwiftUI

extension Sample {
    private static let folder = Bundle.main.bundleURL.appending(path: "Samples")

    /// The file inside the app, for sharing it.
    var bundledURL: URL? { url(in: Self.folder) }

    var code: String? {
        bundledURL
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) }?
            .trimmingCharacters(in: .newlines)
    }
}

/// Opens complete files, to read, copy or send to a Mac.
struct WholeFileButton: View {
    let files: [Sample]
    @State private var isPresented = false

    var body: some View {
        if !files.isEmpty {
            Button(files.count == 1 ? "See the complete file" : "See the \(files.count) complete files",
                   systemImage: "doc.text") {
                isPresented = true
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .sheet(isPresented: $isPresented) { SampleSheet(files: files) }
        }
    }
}

/// One file right away, or a list to choose from if there are more.
private struct SampleSheet: View {
    @Environment(\.dismiss) private var dismiss
    let files: [Sample]

    var body: some View {
        NavigationStack {
            Group {
                if files.count == 1 {
                    SampleView(sample: files[0])
                } else {
                    list
                }
            }
            .toolbar { doneButton }
            .navigationDestination(for: Sample.self) { sample in
                SampleView(sample: sample).toolbar { doneButton }
            }
        }
    }

    private var list: some View {
        List {
            Section {
                ForEach(files) { file in
                    NavigationLink(value: file) {
                        Label {
                            FileName(file)
                        } icon: {
                            Image(systemName: "swift")
                        }
                    }
                }
            } footer: {
                Text("Add or replace all of these. Your other files stay as they are.")
            }
            .listRowBackground(Color.surface)

            Section {
                ShareLink("Share all files", items: files.compactMap(\.bundledURL))
            } footer: {
                Text("AirDrop sends them to a Mac.")
            }
            .listRowBackground(Color.surface)
        }
        .onBench()
        .navigationTitle("Files")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var doneButton: some ToolbarContent {
        ToolbarItem(placement: .confirmationAction) {
            Button("Done") { dismiss() }
        }
    }
}

/// A complete file, and how to get it into Xcode.
private struct SampleView: View {
    let sample: Sample

    var body: some View {
        Group {
            if let url = sample.bundledURL, let code = sample.code {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 14) {
                            destination
                            // Shares the file itself, so it arrives with its own name.
                            ShareLink("Share file", item: url)
                                .buttonStyle(.bordered)
                                .controlSize(.large)
                            Text("AirDrop sends it to a Mac.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .card()
                        CodeBlock(code: code)
                            .card(padding: 14)
                    }
                    .page()
                }
            } else {
                ContentUnavailableView("File not found", systemImage: "questionmark.folder",
                                       description: Text("\(sample.name) is missing from the app. Updating SomeView may help."))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.bench)
        .navigationTitle(sample.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var destination: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("In Xcode, replace everything in")
            FileName(sample).font(.headline)
            // Every new project has a ContentView.swift, but no others that a build needs.
            if sample.name != "ContentView.swift" {
                Text("If your project doesn't have this file yet, make a new Swift file with this name.")
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Large text may need two lines for a name. This lets it break between words, as in
/// "Content" and "View.swift", because a hyphen would look like part of the name.
private struct FileName: View {
    private let name: String

    init(_ sample: Sample) { name = sample.name }

    var body: some View {
        // The character between the words is invisible and has no width.
        Text(name.replacingOccurrences(of: "([a-z])([A-Z])", with: "$1\u{200B}$2", options: .regularExpression))
            .accessibilityLabel(name)
    }
}

#Preview("One file") {
    WholeFileButton(files: [LessonLibrary.lesson(.button).sample])
}

#Preview("Several files") {
    WholeFileButton(files: [LessonLibrary.lesson(.button).sample, Sample("Missing.swift")])
}
