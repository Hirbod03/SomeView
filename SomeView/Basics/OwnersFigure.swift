import SwiftUI

/// Two screens that count coffees, each in its own log or both in the same one.
struct OwnersFigure: View {
    @Observable
    fileprivate final class CoffeeLog {
        var coffees = 3
    }

    @State private var log = CoffeeLog()
    @State private var secondLog = CoffeeLog()
    @State private var shares = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// The same object as the list's when they share, so there is nothing to keep in step.
    private var statisticsLog: CoffeeLog { shares ? log : secondLog }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingPicker(title: "Who owns the log?", selection: $shares, options: [
                ("Each screen", false), ("One view above", true)
            ])

            VStack(spacing: 10) {
                box("ContentView", role: shares ? "owns the log" : "has no log", color: .accentColor, isOwner: shares) {
                    EmptyView()
                }
                Label(shares ? "the same log" : "nothing to pass on", systemImage: shares ? "arrow.down" : "minus")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                let screens = typeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
                screens {
                    screen("CoffeeList", log, color: .pink)
                    screen("Statistics", statisticsLog, color: .orange)
                }
            }

            Caption(explanation)
                .frame(minHeight: 66, alignment: .top)
        }
        .animation(.default, value: shares)
    }

    private var explanation: String {
        if shares {
            "Both screens use the same log, so they always agree. A coffee added on one shows up on the other."
        } else if log.coffees == secondLog.coffees {
            "Each screen made a log of its own. They agree for now. Add a coffee to one of them."
        } else {
            "Now the screens disagree: \(log.coffees) or \(secondLog.coffees)? Neither knows about the other's log."
        }
    }

    private func screen(_ name: String, _ log: CoffeeLog, color: Color) -> some View {
        box(name, role: shares ? "borrows the log" : "owns a log", color: color, isOwner: !shares) {
            Text("\(log.coffees) coffees")
                .font(.title3.bold().monospacedDigit())
                .contentTransition(.numericText())
            Button("Add one") {
                withAnimation { log.coffees += 1 }
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .accessibilityLabel("Add a coffee in \(name)")
        }
    }

    /// A filled box owns a log. An outlined one doesn't.
    private func box(_ name: String, role: String, color: Color, isOwner: Bool,
                     @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(name).font(.subheadline.bold().monospaced())
            Text(role).font(.footnote).foregroundStyle(.secondary)
            content()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(isOwner ? 0.15 : 0), in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12).strokeBorder(color, lineWidth: 2)
        }
    }
}
