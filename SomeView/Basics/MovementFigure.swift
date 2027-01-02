import SwiftUI

/// Rows that come and go, with and without animation.
struct MovementFigure: View {
    private static let menu = ["Latte", "Espresso", "Green tea", "Cocoa"]

    @Environment(\.accessibilityReduceMotion) private var systemReducesMotion
    @State private var animates = false
    @State private var reducesMotion = false
    @State private var drinks = ["Latte", "Espresso"]

    private var fades: Bool { reducesMotion || systemReducesMotion }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingPicker(title: "How the change is made", selection: $animates, options: [
                ("drinks = …", false), ("withAnimation", true)
            ])

            VStack(spacing: 8) {
                ForEach(drinks, id: \.self) { drink in
                    Text(drink)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(Color.accentColor.opacity(0.15), in: .rect(cornerRadius: 10))
                        .transition(fades ? .opacity : .move(edge: .leading).combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity, minHeight: 190, alignment: .top)
            .padding(12)
            .clipped()
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color(.separator))
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { buttons }
                VStack(alignment: .leading, spacing: 10) { buttons }
            }
            .buttonStyle(.bordered)
            .controlSize(.large)

            Toggle("Reduce Motion", isOn: systemReducesMotion ? .constant(true) : $reducesMotion)
                .disabled(systemReducesMotion || !animates)

            Caption(explanation)
                .frame(minHeight: 66, alignment: .top)
        }
    }

    @ViewBuilder private var buttons: some View {
        Button("Add on top") {
            guard let new = Self.menu.first(where: { !drinks.contains($0) }) else { return }
            change { drinks.insert(new, at: 0) }
        }
        .disabled(drinks.count == Self.menu.count)
        Button("Remove the first") { change { drinks.removeFirst() } }
            .disabled(drinks.isEmpty)
    }

    private func change(_ action: () -> Void) {
        if animates { withAnimation(.easeInOut(duration: 0.5), action) } else { action() }
    }

    private var explanation: String {
        if !animates { return "The rows are in a new place at once. Did one come, or did they all change?" }
        if systemReducesMotion { return "Reduce Motion is on in your iPhone's settings, so the new row fades in instead of sliding." }
        return fades ? "The new row fades in, and doesn't slide across the screen."
            : "The others make room, and the new row slides in. You can see what happened."
    }
}
