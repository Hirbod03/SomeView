import SwiftUI

/// One card, met by three people: larger, without color, and by ear.
struct EveryoneFigure: View {
    private enum Way { case large, noColor, listening }

    @State private var way = Way.large
    @State private var isBetter = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingPicker(title: "How someone uses it", selection: $way, options: [
                ("Large text", .large), ("No color", .noColor), ("By ear", .listening)
            ])

            Group {
                if isBetter { betterCard } else { card }
            }
            .grayscale(way == .noColor ? 1 : 0)
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 150)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color(.separator))
            }

            if way == .listening { spoken }

            Toggle("Better version", isOn: $isBetter)
            Caption(explanation)
                .frame(minHeight: 66, alignment: .top)
        }
    }

    private var photo: some View {
        Image(systemName: "cup.and.saucer.fill")
            .font(.system(size: 22))
            .foregroundStyle(.white)
            .frame(width: 52, height: 52)
            .background(.brown, in: .rect(cornerRadius: 10))
    }

    /// Made the wrong way on purpose: sizes in points, and a dot that only has a color.
    private var card: some View {
        HStack(spacing: 12) {
            photo
            VStack(alignment: .leading, spacing: 2) {
                Text("Latte").font(.system(size: 17, weight: .semibold))
                Text("4.50").font(.system(size: 15)).foregroundStyle(.secondary)
            }
            Spacer()
            Circle().fill(.red).frame(width: 14, height: 14)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Example card")
    }

    private var betterCard: some View {
        let layout = way == .large
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            photo
            VStack(alignment: .leading, spacing: 2) {
                Text("Latte").font(.headline)
                Text("4.50").foregroundStyle(.secondary)
            }
            if way != .large { Spacer() }
            Label("Sold out", systemImage: "xmark.circle").foregroundStyle(.red)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // As large as this person has chosen, whatever this iPhone is set to.
        .dynamicTypeSize(way == .large ? .accessibility2 : .large)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Example card, better version")
    }

    /// One line for each stop that VoiceOver makes.
    private var spoken: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(isBetter ? ["“Latte, 4.50, sold out”"] : ["“latte-photo-2, image”", "“Latte”", "“4.50”"], id: \.self) { line in
                Label(line, systemImage: "speaker.wave.2")
            }
            if !isBetter {
                Label("Nothing for the dot", systemImage: "speaker.slash")
                    .foregroundStyle(.secondary)
            }
        }
        .font(.callout)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.inset, in: .rect(cornerRadius: 12))
    }

    private var explanation: String {
        switch (way, isBetter) {
        case (.large, false): "This person asked for large text. The card ignores it, because its text has a fixed size."
        case (.large, true): "Text styles grow with the setting, and the parts are below each other to make room."
        case (.noColor, false): "The dot is gray now. Is the latte available? There's no way to know."
        case (.noColor, true): "The words say it, and the symbol helps to spot it. The color is only an extra."
        case (.listening, false): "Three stops for one card, the first one is a file name, and nobody hears that it's sold out."
        case (.listening, true): "One stop with everything in it. The photo is skipped, because the name says it already."
        }
    }
}
