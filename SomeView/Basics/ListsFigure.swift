import SwiftUI

private struct Coffee: Identifiable {
    let id = UUID()
    var name: String
    var rating: Int

    var description: String { "\(name), \(rating) of 5" }

    static let examples = [
        Coffee(name: "Latte", rating: 5),
        Coffee(name: "Mocha", rating: 3),
        Coffee(name: "Latte", rating: 2)
    ]
}

/// Nothing here is staged. With the name as identity, SwiftUI itself mixes up the
/// two lattes: it shows the first one twice, and the last row deletes the first one.
struct ListsFigure: View {
    @State private var coffees = Coffee.examples
    @State private var hasOwnID = false
    @State private var deleted: Coffee?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingPicker(title: "Identity of a row", selection: $hasOwnID, options: [
                ("Its name", false), ("Its own id", true)
            ])
            // Verbatim, because Markdown would drop the backslash.
            Text(verbatim: hasOwnID ? "ForEach(coffees)" : "ForEach(coffees, id: \\.name)")
                .font(.footnote.monospaced())

            part("On screen") {
                VStack(spacing: 6) {
                    if hasOwnID {
                        ForEach(coffees) { row($0) }
                    } else {
                        ForEach(coffees, id: \.name) { row($0) }
                    }
                }
            }
            part("In the array") {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(coffees) { Text($0.description) }
                    if coffees.isEmpty { Text("Nothing") }
                }
                .font(.footnote.monospaced())
            }
            Caption(explanation)
                .frame(minHeight: 66, alignment: .top)
            ViewThatFits {
                HStack { buttons }
                VStack(alignment: .leading) { buttons }
            }
            .buttonStyle(.bordered)
        }
        .onChange(of: hasOwnID) { deleted = nil }
    }

    private func part(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            content()
        }
    }

    private func row(_ coffee: Coffee) -> some View {
        HStack {
            Text(coffee.description)
            Spacer()
            Button {
                change {
                    coffees.removeAll { $0.id == coffee.id }
                    deleted = coffee
                }
            } label: {
                // The frame is inside the button, so all of it can be tapped.
                Label("Delete \(coffee.description)", systemImage: "trash")
                    .labelStyle(.iconOnly)
                    .padding(.horizontal, 8)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
            }
        }
        .padding(.leading, 12)
        .background(.inset, in: .rect(cornerRadius: 10))
    }

    @ViewBuilder
    private var buttons: some View {
        Button("Add a latte") {
            change { coffees.append(Coffee(name: "Latte", rating: coffees.count % 5 + 1)) }
        }
        .disabled(coffees.count > 5)
        Button("Start again") {
            change { coffees = Coffee.examples }
        }
    }

    private func change(_ action: () -> Void) {
        withAnimation {
            deleted = nil
            action()
        }
    }

    private var explanation: String {
        if let deleted {
            return "The row you tapped stood for “\(deleted.description)”, so that's the coffee that left the array."
        }
        if hasOwnID {
            return "Every coffee has an id of its own. Each row shows its own coffee, and deletes that one."
        }
        return Set(coffees.map(\.name)).count < coffees.count
            ? "Rows with the same name have the same identity. Compare their ratings with the array."
            : "No two names are the same now, so there's nothing to mix up. Add a latte to change that."
    }
}
