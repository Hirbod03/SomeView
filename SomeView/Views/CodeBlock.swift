import SwiftUI
import UIKit

/// A SwiftUI snippet with a copy button. When the code changes while it's on
/// screen, the new lines stay marked until the next change.
struct CodeBlock: View {
    static let wrapKey = "wrapsCode"
    /// A space at the standard text size. A wrapped line keeps its indentation on every
    /// row, and it doesn't grow with the text, which needs the space more.
    private static let indentWidth = 7.8

    let code: String
    /// Complete files with the same code, offered next to the copy button.
    var files: [Sample] = []

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(CodeBlock.wrapKey) private var wrapsCode = false
    @State private var didCopy = false
    @State private var changedLines: Set<Int> = []
    /// Goes from 1 to 0 after a change, so a line that changes twice is noticed twice.
    @State private var flash = 0.0
    /// The most lines there have been. The space for them stays, so that whatever
    /// is below doesn't move each time a line comes or goes.
    @State private var mostLines = 0

    /// Only a few letters of very large text fit side by side, so there it always wraps.
    private var wraps: Bool { wrapsCode || dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    source
                    Spacer(minLength: 0)
                    copyButton
                }
                VStack(alignment: .leading, spacing: 0) {
                    source
                    copyButton
                }
            }
            if wraps {
                text
            } else {
                ViewThatFits(in: .horizontal) {
                    text
                    ScrollView(.horizontal, showsIndicators: false) { text }
                }
            }
        }
        .padding(.bottom, 12)
        .background(.inset)
        .clipShape(.rect(cornerRadius: 14))
        .onChange(of: code) { old, new in
            didCopy = false
            changedLines = CodeDiff.changedLines(from: old, to: new)
            mostLines = max(mostLines, CodeDiff.lines(of: old).count, CodeDiff.lines(of: new).count)
            flash = reduceMotion ? 0 : 1
        }
        .task(id: code) {
            withAnimation(.easeOut(duration: 1)) { flash = 0 }
        }
        .task(id: didCopy) {
            guard didCopy, (try? await Task.sleep(for: .seconds(2))) != nil else { return }
            didCopy = false
        }
    }

    @ViewBuilder
    private var source: some View {
        if files.isEmpty {
            Text("SwiftUI")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
        } else {
            WholeFileButton(files: files)
                .buttonStyle(SmallButtonStyle())
        }
    }

    private var copyButton: some View {
        Button(didCopy ? "Copied" : "Copy", systemImage: didCopy ? "checkmark" : "doc.on.doc") {
            UIPasteboard.general.string = code
            didCopy = true
        }
        .buttonStyle(SmallButtonStyle())
    }

    private var text: some View {
        let lines = CodeDiff.lines(of: code)
        return ZStack(alignment: .topLeading) {
            Text(String(repeating: "\n", count: max(mostLines - 1, 0)))
                .hidden()
            VStack(alignment: .leading, spacing: 0) {
                ForEach(lines.indices, id: \.self) { index in
                    let indent = wraps ? CodeDiff.indentation(of: lines[index]) : 0
                    let line = lines[index].dropFirst(indent)
                    Text(line.isEmpty ? " " : line)
                        .fixedSize(horizontal: !wraps, vertical: true)
                        .padding(.leading, CGFloat(indent) * Self.indentWidth)
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background {
                            if changedLines.contains(index) { mark }
                        }
                }
            }
        }
        .font(.footnote.monospaced())
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isStaticText)
        .accessibilityLabel(code)
        .accessibilityValue(changedLines.isEmpty ? "" : "Changed: "
                            + changedLines.sorted().filter(lines.indices.contains).map { lines[$0] }.joined(separator: "\n"))
    }

    /// The bar at the edge shows which lines changed without relying on color.
    private var mark: some View {
        Color.accentColor
            .opacity(0.12 + 0.25 * flash)
            .overlay(alignment: .leading) {
                Color.accentColor.frame(width: 4)
            }
    }
}

/// A button in small text that's still easy to hit.
struct SmallButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption)
            .foregroundStyle(.tint)
            .padding(.horizontal, 12)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.4 : 1)
    }
}
