import SwiftUI
import UIKit

/// A SwiftUI snippet with a copy button.
struct CodeBlock: View {
    let code: String
    @State private var didCopy = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("SwiftUI")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button(didCopy ? "Copied" : "Copy", systemImage: didCopy ? "checkmark" : "doc.on.doc") {
                    UIPasteboard.general.string = code
                    didCopy = true
                }
                .font(.caption)
                .buttonStyle(.borderless)
            }
            .padding([.horizontal, .top], 12)

            ScrollView(.horizontal, showsIndicators: false) {
                Text(code)
                    .font(.footnote.monospaced())
                    .fixedSize()
                    .padding(12)
            }
        }
        .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 12))
        .onChange(of: code) { didCopy = false }
    }
}
