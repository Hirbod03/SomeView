import SwiftUI

/// Copies a struct, asks for a prediction, then changes the copy.
struct StructsFigure: View {
    private struct Coffee {
        var name: String
    }

    private static let first = "Latte"
    private static let renamed = "Mocha"

    @State private var mine = Coffee(name: first)
    @State private var yours: Coffee?
    /// What the reader expects mine.name to be after the copy is renamed.
    @State private var prediction: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                line("var mine = Coffee(name: \"\(Self.first)\")", isActive: yours == nil)
                line("var yours = mine", isActive: yours != nil && prediction == nil, isShown: yours != nil)
                line("yours.name = \"\(Self.renamed)\"", isActive: prediction != nil, isShown: prediction != nil)
            }
            .padding(8)
            .background(.inset, in: .rect(cornerRadius: 12))

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { cups }
                VStack(spacing: 12) { cups }
            }

            Caption(explanation)
                .frame(minHeight: 44, alignment: .top)

            if yours == nil {
                Button("Copy it") { yours = mine }
                    .controlSize(.large)
            } else if prediction == nil {
                ViewThatFits(in: .horizontal) {
                    HStack { guesses }
                    VStack(alignment: .leading) { guesses }
                }
                .controlSize(.large)
            } else {
                Button("Start again") {
                    mine = Coffee(name: Self.first)
                    yours = nil
                    prediction = nil
                }
                .controlSize(.large)
            }
        }
        .buttonStyle(.bordered)
        .animation(.default, value: yours?.name)
    }

    private var explanation: String {
        guard yours != nil else { return "One variable, with one coffee in it." }
        guard let prediction else { return "Next, yours gets the name \(Self.renamed). What will mine.name be then?" }
        let result = "mine is still a \(mine.name). Each variable has its own coffee, so renaming one leaves the other alone."
        return prediction == mine.name ? "Yes, \(result)" : "No, \(result)"
    }

    @ViewBuilder private var cups: some View {
        cup("mine", mine, color: .accentColor)
        cup("yours", yours, color: .orange)
    }

    @ViewBuilder private var guesses: some View {
        ForEach([Self.first, Self.renamed], id: \.self) { guess in
            Button(guess) {
                prediction = guess
                yours?.name = Self.renamed
            }
        }
    }

    private func cup(_ variable: String, _ coffee: Coffee?, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(variable).font(.subheadline.bold().monospaced())
            Label(coffee?.name ?? "Empty", systemImage: "cup.and.saucer.fill")
                .foregroundStyle(coffee == nil ? .secondary : .primary)
                .lineLimit(1)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(color, style: StrokeStyle(lineWidth: 2, dash: coffee == nil ? [5, 4] : []))
        }
        .accessibilityElement(children: .combine)
    }

    private func line(_ code: String, isActive: Bool, isShown: Bool = true) -> some View {
        Text(code)
            .font(.footnote.monospaced())
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isActive ? Color.accentColor.opacity(0.25) : .clear, in: .rect(cornerRadius: 6))
            .opacity(isShown ? 1 : 0)
            .accessibilityHidden(!isShown)
            .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
