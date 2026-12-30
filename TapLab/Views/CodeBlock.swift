import SwiftUI
import UIKit

/// A SwiftUI snippet with a copy button.
struct CodeBlock: View {
    static let wrapKey = "wrapsCode"

    let code: String
    @AppStorage(CodeBlock.wrapKey) private var wrapsCode = false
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

            if wrapsCode {
                text
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    text.fixedSize()
                }
            }
        }
        .background(.inset, in: .rect(cornerRadius: 14))
        .onChange(of: code) { didCopy = false }
        .task(id: didCopy) {
            guard didCopy, (try? await Task.sleep(for: .seconds(2))) != nil else { return }
            didCopy = false
        }
    }

    private var text: some View {
        Text(code)
            .font(.footnote.monospaced())
            .padding(12)
    }
}
