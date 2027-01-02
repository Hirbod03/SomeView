import SwiftUI

/// Shows which way the code goes, with and without a value.
struct OptionalsFigure: View {
    private enum Way { case ifLet, fallback, force }

    @State private var lastBrewed: Date? = .now
    @State private var way = Way.ifLet

    private var crashes: Bool { way == .force && lastBrewed == nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text("lastBrewed = \(lastBrewed.map(Self.text) ?? "nil")")
                    .font(.callout.bold().monospaced())
                Button(lastBrewed == nil ? "Brew a coffee" : "Clear the date") {
                    lastBrewed = lastBrewed == nil ? .now : nil
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }

            SettingPicker(title: "Way to unwrap it", selection: $way, options: [
                ("if let", .ifLet), ("??", .fallback), ("!", .force)
            ])

            VStack(alignment: .leading, spacing: 0) {
                switch way {
                case .ifLet:
                    line("if let lastBrewed {")
                    line("    Text(lastBrewed.formatted())", isActive: lastBrewed != nil)
                    line("} else {")
                    line("    Text(\"Not brewed yet\")", isActive: lastBrewed == nil)
                    line("}")
                case .fallback:
                    line("Text(")
                    line("    lastBrewed?.formatted()", isActive: lastBrewed != nil)
                    line("    ?? \"Never\"", isActive: lastBrewed == nil)
                    line(")")
                case .force:
                    line("Text(lastBrewed!.formatted())", isActive: true)
                }
            }
            .padding(8)
            .frame(minHeight: 130, alignment: .top)
            .background(.inset, in: .rect(cornerRadius: 12))

            screen
            Caption(explanation)
                .frame(minHeight: 66, alignment: .top)
        }
    }

    /// What the code above puts on screen, or the crash it would cause.
    private var screen: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(crashes ? "The app crashes" : "On screen")
                .font(.footnote)
                .foregroundStyle(.secondary)
            if crashes {
                Label {
                    Text("Fatal error: Unexpectedly found nil while unwrapping an Optional value")
                        .font(.footnote.monospaced())
                } icon: {
                    Image(systemName: "xmark.octagon.fill").foregroundStyle(.red)
                }
            } else if let lastBrewed {
                Text(Self.text(lastBrewed))
            } else {
                Text(way == .ifLet ? "Not brewed yet" : "Never")
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 76, alignment: .topLeading)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(crashes ? Color.red : Color.accentColor, lineWidth: 2)
        }
        .accessibilityElement(children: .combine)
    }

    private var explanation: String {
        switch (way, lastBrewed != nil) {
        case (.ifLet, true): "There's a date, so the first part runs, and lastBrewed is a plain Date in there."
        case (.ifLet, false): "There's no date, so the else part runs."
        case (.fallback, true): "There's a date, so the part after ?? isn't used."
        case (.fallback, false): "There's no date, so ?? supplies “Never” instead."
        case (.force, true): "It works, but only because there happens to be a date. Clear it and see."
        case (.force, false): "The ! promised a date, and there isn't one. Your app would close at this line, and Xcode would show this message."
        }
    }

    private static func text(_ date: Date) -> String { date.formatted() }

    private func line(_ code: String, isActive: Bool = false) -> some View {
        Text(code)
            .font(.footnote.monospaced())
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isActive ? (crashes ? Color.red : Color.accentColor).opacity(0.25) : .clear,
                        in: .rect(cornerRadius: 6))
            .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
