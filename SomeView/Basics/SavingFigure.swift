import SwiftUI

/// A pretend app that can be closed, and what's left of its coffees afterward.
struct SavingFigure: View {
    @State private var saves = false
    /// Nil while the app is closed, because then it has no memory.
    @State private var inMemory: Int? = 0
    @State private var inFile = 0
    @State private var hasReopened = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingPicker(title: "Save to a file", selection: $saves, options: [
                ("Never", false), ("After every change", true)
            ])

            let places = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
            places {
                place("In memory", symbol: "memorychip", count: inMemory, color: .accentColor)
                place("In the file", symbol: "doc", count: inFile, color: .orange)
            }

            HStack(spacing: 10) {
                Button("Add a coffee", action: add)
                    .disabled(inMemory == nil)
                Button(inMemory == nil ? "Open the app" : "Close the app", action: openOrClose)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)

            Caption(explanation)
                .frame(minHeight: 66, alignment: .top)
        }
        // A file from before would still load, so each choice starts from nothing.
        .onChange(of: saves) {
            inMemory = 0
            inFile = 0
            hasReopened = false
        }
    }

    private func add() {
        withAnimation {
            inMemory = (inMemory ?? 0) + 1
            if saves { inFile = inMemory ?? 0 }
            hasReopened = false
        }
    }

    private func openOrClose() {
        withAnimation {
            hasReopened = inMemory == nil
            inMemory = inMemory == nil ? inFile : nil
        }
    }

    private var explanation: String {
        guard let inMemory else {
            return inFile == 0
                ? "The app is closed, and its memory is gone. There's nothing in the file either."
                : "The app is closed, and its memory is gone. The file is still there."
        }
        if hasReopened {
            return inMemory == 0
                ? "The app starts with an empty list. Whatever you added before is lost."
                : "The app read the file when it opened, so every coffee is back."
        }
        if inMemory == 0 { return "The app is open and has no coffees yet. Add a few." }
        return saves
            ? "Each time you add one, the app writes all its coffees to the file."
            : "The coffees are only in memory. Close the app and see what's left."
    }

    private func place(_ name: String, symbol: String, count: Int?, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(name, systemImage: symbol)
                .font(.subheadline.bold())
            Text(count.map { $0 == 1 ? "1 coffee" : "\($0) coffees" } ?? "Gone")
                .font(.title3.bold().monospacedDigit())
                .contentTransition(.numericText())
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(count ?? 0 > 0 ? 0.15 : 0), in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(color, style: StrokeStyle(lineWidth: 2, dash: count == nil ? [6] : []))
        }
        .accessibilityElement(children: .combine)
    }
}
