import SwiftUI

/// Shows where the code goes when a file can't be read.
struct ErrorsFigure: View {
    private enum Way { case doCatch, optional, force }

    @State private var isDamaged = false
    @State private var way = Way.doCatch

    private var crashes: Bool { way == .force && isDamaged }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Label(isDamaged ? "coffees.json is damaged" : "coffees.json is fine",
                      systemImage: isDamaged ? "exclamationmark.triangle" : "doc")
                    .font(.callout.bold())
                Button(isDamaged ? "Repair the file" : "Damage the file") { isDamaged.toggle() }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
            }

            SettingPicker(title: "Way to call read()", selection: $way, options: [
                ("do, catch", .doCatch), ("try?", .optional), ("try!", .force)
            ])

            VStack(alignment: .leading, spacing: 0) {
                switch way {
                case .doCatch:
                    line("do {")
                    line("    coffees = try read(file)", isActive: true)
                    line("    message = \"Ready\"", isActive: !isDamaged)
                    line("} catch {")
                    line("    message = \"Can't open\"", isActive: isDamaged)
                    line("}")
                case .optional:
                    line("coffees = (try? read(file))", isActive: !isDamaged)
                    line("    ?? []", isActive: isDamaged)
                case .force:
                    line("coffees = try! read(file)", isActive: true)
                }
            }
            .padding(8)
            .frame(minHeight: 160, alignment: .top)
            .background(.inset, in: .rect(cornerRadius: 12))

            result
            Caption(explanation)
                .frame(minHeight: 66, alignment: .top)
        }
    }

    /// What the app has after the code above, or the crash it would cause.
    private var result: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(crashes ? "The app crashes" : "Afterward")
                .font(.footnote)
                .foregroundStyle(.secondary)
            if crashes {
                Label {
                    Text("Fatal error: 'try!' expression unexpectedly raised an error")
                        .font(.footnote.monospaced())
                } icon: {
                    Image(systemName: "xmark.octagon.fill").foregroundStyle(.red)
                }
            } else {
                Text(isDamaged ? "No coffees" : "3 coffees")
                if way == .doCatch {
                    Text("Message: “\(isDamaged ? "Can't open" : "Ready")”")
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 84, alignment: .topLeading)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(crashes ? Color.red : Color.accentColor, lineWidth: 2)
        }
        .accessibilityElement(children: .combine)
    }

    private var explanation: String {
        switch (way, isDamaged) {
        case (.doCatch, false): "Nothing fails, so the catch part is skipped."
        case (.doCatch, true): "read() throws an error, so the line after it is skipped. The catch part can tell people."
        case (.optional, false): "read() works, so the part after ?? isn't used."
        case (.optional, true): "try? turns the error into nil, and ?? supplies an empty list. Nobody finds out that something went wrong."
        case (.force, false): "It works, but only as long as the file is fine. Damage it and see."
        case (.force, true): "The ! promised that read() never fails. Your app would close at this line."
        }
    }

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
