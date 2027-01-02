import SwiftUI

/// The interactive picture in the middle of each chapter.
struct ChapterFigure: View {
    let chapter: BasicsChapter

    var body: some View {
        switch chapter {
        case .system: SystemFigure()
        case .names: NamesFigure()
        case .views: TreeFigure()
        case .frame: FrameFigure()
        case .describing: DescribingFigure()
        case .state: StateFigure()
        case .sharing: SharingFigure()
        case .layout: LayoutFigure()
        case .modifiers: ModifierFigure()
        case .anatomy: AnatomyFigure()
        case .structs: StructsFigure()
        case .optionals: OptionalsFigure()
        case .debugging: DebuggingFigure()
        case .lists: ListsFigure()
        case .forms: FormsFigure()
        case .owners: OwnersFigure()
        case .errors: ErrorsFigure()
        case .saving: SavingFigure()
        case .waiting: WaitingFigure()
        case .internet: InternetFigure()
        case .everyone: EveryoneFigure()
        case .movement: MovementFigure()
        case .release: ReleaseFigure()
        }
    }
}

/// A line of explanation under a figure.
struct Caption: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: The big picture

private struct SystemFigure: View {
    private enum Layer: String, CaseIterable, Identifiable {
        case app = "Your app"
        case interface = "Interface frameworks"
        case services = "Other frameworks"
        case core = "Core of iOS"
        case hardware = "Hardware"

        var id: String { rawValue }

        var explanation: String {
            switch self {
            case .app: "Your code: what the screens show, what the data is and what happens on a tap."
            case .interface: "SwiftUI and the older UIKit. They provide buttons, lists, text and gestures, and turn your description into a picture."
            case .services: "Ready-made help for everything else, such as networking, photos, maps and notifications."
            case .core: "Runs every app in its own sandbox, shares out memory and processor time, and enforces permissions."
            case .hardware: "The touchscreen, processor, graphics chip, cameras and sensors."
            }
        }
    }

    @State private var selection = Layer.app

    var body: some View {
        VStack(spacing: 6) {
            ForEach(Layer.allCases) { layer in
                Button {
                    selection = layer
                } label: {
                    Text(layer.rawValue)
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(selection == layer ? Color.surface : Color.primary)
                        .background(selection == layer ? Color.accentColor : Color.inset,
                                    in: .rect(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == layer ? .isSelected : [])
            }
            Caption(selection.explanation)
                .frame(minHeight: 66, alignment: .top)
                .padding(.top, 8)
        }
    }
}

private struct NamesFigure: View {
    private enum Source { case swift, swiftUI }
    private typealias Piece = (text: String, source: Source)

    /// Each line is split into pieces, so each piece can be highlighted by itself.
    private let lines: [[Piece]] = [
        [("let price = 3", .swift)],
        [("let count = 2", .swift)],
        [("let total = price * count", .swift)],
        [("", .swift)],
        [("Text", .swiftUI), ("(\"Total: \\(total)\")", .swift)],
        [("    ", .swift), (".font", .swiftUI), ("(", .swift), (".title", .swiftUI), (")", .swift)]
    ]

    @State private var source = Source.swift

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingPicker(title: "Highlight", selection: $source, options: [
                ("Swift", .swift), ("SwiftUI", .swiftUI)
            ])
            VStack(alignment: .leading, spacing: 4) {
                ForEach(lines.indices, id: \.self) { line in
                    HStack(spacing: 0) {
                        ForEach(lines[line].indices, id: \.self) { piece in
                            text(for: lines[line][piece])
                        }
                    }
                }
            }
            .font(.footnote.monospaced())
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.inset, in: .rect(cornerRadius: 12))
            Caption(source == .swift
                    ? "The language: constants, arithmetic, text in quotes, and the rules for calling things."
                    : "The framework: a Text view, a font modifier and a ready-made title style.")
                .frame(minHeight: 44, alignment: .top)
        }
    }

    private func text(for piece: Piece) -> some View {
        let isOn = piece.source == source && !piece.text.allSatisfy(\.isWhitespace)
        return Text(piece.text)
            .fontWeight(isOn ? .semibold : .regular)
            .foregroundStyle(isOn ? .primary : .secondary)
            .padding(.vertical, 2)
            .background(isOn ? Color.accentColor.opacity(0.25) : .clear, in: .rect(cornerRadius: 4))
    }
}

private struct TreeFigure: View {
    private enum Node: CaseIterable, Identifiable {
        case row, photo, column, name, status, call

        var id: Self { self }

        var title: String {
            switch self {
            case .row: "HStack"
            case .photo: "Image"
            case .column: "VStack"
            case .name: "Text: “Sam Lee”"
            case .status: "Text: “Mobile”"
            case .call: "Button: “Call”"
            }
        }

        var depth: Int {
            switch self {
            case .row: 0
            case .photo, .column, .call: 1
            case .name, .status: 2
            }
        }

        var explanation: String {
            switch self {
            case .row: "The parent of everything here. It places its three children in a row."
            case .photo: "Shows a picture. It has no children."
            case .column: "Another container. It stacks two pieces of text."
            case .name: "Shows the name, in a bold style."
            case .status: "Also a Text view, with a smaller and lighter style."
            case .call: "Looks tappable and runs an action. The word inside it is a Text view too."
            }
        }
    }

    @State private var selection = Node.row

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.secondary)
                    .modifier(Highlight(isOn: selection == .photo))
                VStack(alignment: .leading) {
                    Text("Sam Lee").font(.headline)
                        .modifier(Highlight(isOn: selection == .name))
                    Text("Mobile").font(.subheadline).foregroundStyle(.secondary)
                        .modifier(Highlight(isOn: selection == .status))
                }
                .modifier(Highlight(isOn: selection == .column))
                Spacer()
                Button("Call") { selection = .call }
                    .buttonStyle(.bordered)
                    .modifier(Highlight(isOn: selection == .call))
            }
            .modifier(Highlight(isOn: selection == .row))
            .padding(4)

            Divider()

            VStack(alignment: .leading, spacing: 0) {
                ForEach(Node.allCases) { node in
                    Button {
                        selection = node
                    } label: {
                        Text(node.title)
                            .font(.callout.monospaced())
                            .foregroundStyle(selection == node ? Color.surface : Color.primary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(selection == node ? Color.accentColor : Color.inset,
                                        in: .rect(cornerRadius: 8))
                            .padding(.leading, CGFloat(node.depth) * 28)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Level \(node.depth + 1) of the tree")
                    .accessibilityAddTraits(selection == node ? .isSelected : [])
                }
            }
            Caption(selection.explanation)
                .frame(minHeight: 44, alignment: .top)
        }
        .animation(.default, value: selection)
    }
}

private struct Highlight: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        content.overlay {
            if isOn {
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(Color.orange, lineWidth: 2)
                    .padding(-4)
                    .allowsHitTesting(false)
            }
        }
    }
}

private struct FrameFigure: View {
    private struct Step {
        let title: String
        let explanation: String
    }

    private let steps = [
        Step(title: "Waiting", explanation: "Nothing is changing, so there's nothing to draw."),
        Step(title: "Touch", explanation: "The screen senses a finger. iOS works out which app and which view it landed on."),
        Step(title: "Data", explanation: "The heart's action runs and changes the data: likes goes from 4 to 5. The screen still shows 4."),
        Step(title: "Views", explanation: "SwiftUI asks the views that use “likes” to describe themselves again, and finds what's different."),
        Step(title: "Layout", explanation: "Views whose size may have changed are measured and placed."),
        Step(title: "Draw", explanation: "iOS combines everything into one picture using the graphics chip, and the next frame shows 5.")
    ]

    @State private var index = 0

    private var isLast: Bool { index == steps.count - 1 }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                value("On screen", isLast ? 5 : 4)
                Spacer()
                Image(systemName: isLast ? "heart.fill" : "heart")
                    .font(.system(size: 40))
                    .foregroundStyle(.pink)
                    .scaleEffect(index == 1 ? 0.8 : 1)
                    .accessibilityHidden(true)
                Spacer()
                value("In the data", index >= 2 ? 5 : 4)
            }
            Divider()
            HStack(spacing: 4) {
                ForEach(steps.indices, id: \.self) { step in
                    Capsule()
                        .fill(step <= index ? Color.accentColor : Color(.systemFill))
                        .frame(height: 6)
                }
            }
            .accessibilityHidden(true)
            Text(index == 0 ? steps[0].title : "\(index). \(steps[index].title)")
                .font(.headline)
            Caption(steps[index].explanation)
                .frame(minHeight: 66, alignment: .top)
            Button(isLast ? "Start again" : index == 0 ? "Tap the heart" : "Next step") {
                index = isLast ? 0 : index + 1
            }
            .buttonStyle(.bordered)
        }
        .animation(.default, value: index)
    }

    private func value(_ title: String, _ likes: Int) -> some View {
        VStack {
            Text("\(likes)")
                .font(.title.bold().monospacedDigit())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: Into code

private struct DescribingFigure: View {
    @State private var items = 0

    var body: some View {
        VStack(spacing: 16) {
            Group {
                if items == 0 {
                    Label("Your cart is empty", systemImage: "cart")
                        .foregroundStyle(.secondary)
                } else {
                    Label("Items in cart: \(items)", systemImage: "cart.fill")
                        .bold()
                }
            }
            .frame(minHeight: 44)
            Stepper("items = \(items)", value: $items, in: 0...9)
            VStack(alignment: .leading, spacing: 0) {
                line("if items == 0 {")
                line("    Text(\"Your cart is empty\")", isActive: items == 0)
                line("} else {")
                line("    Text(\"Items in cart: \\(items)\")", isActive: items > 0)
                line("}")
            }
            .padding(8)
            .background(.inset, in: .rect(cornerRadius: 12))
        }
    }

    private func line(_ code: String, isActive: Bool = false) -> some View {
        Text(code)
            .font(.footnote.monospaced())
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isActive ? Color.accentColor.opacity(0.25) : .clear, in: .rect(cornerRadius: 6))
            .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}

private struct StateFigure: View {
    @State private var count = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button("Count: \(count)") { count += 1 }
                .buttonStyle(.borderedProminent)
                .foregroundStyle(.surface)
                .controlSize(.large)
                .frame(maxWidth: .infinity)
            Divider()
            VStack(alignment: .leading, spacing: 6) {
                ForEach(max(0, count - 2)...max(2, count), id: \.self) { run in
                    Text(run == 0 ? "body ran: count is 0" : "count changed, body ran: count is \(run)")
                        .fontWeight(run == count ? .bold : .regular)
                        .foregroundStyle(run == count ? .primary : .secondary)
                        .opacity(run <= count ? 1 : 0)
                        .accessibilityHidden(run > count)
                }
            }
            .font(.footnote.monospaced())
        }
    }
}

private struct SharingFigure: View {
    @State private var brightness = 40.0

    var body: some View {
        VStack(spacing: 10) {
            box("PhotoEditor (parent)", role: "owns brightness = \(Int(brightness))", color: .accentColor) { EmptyView() }
            HStack(spacing: 4) {
                Image(systemName: "arrow.down")
                Text("value").padding(.trailing, 28)
                Image(systemName: "arrow.up.arrow.down")
                Text("binding")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            box("BrightnessLabel (child)", role: "reads the value", color: .pink) {
                Label("\(Int(brightness))%", systemImage: brightness < 50 ? "sun.min.fill" : "sun.max.fill")
                    .font(.title3.bold().monospacedDigit())
            }
            box("BrightnessSlider (child)", role: "reads and writes, through a binding", color: .orange) {
                Slider(value: $brightness, in: 0...100) { Text("Brightness") }
            }
        }
    }

    private func box(_ name: String, role: String, color: Color, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(name).font(.subheadline.bold().monospaced())
            Text(role).font(.footnote).foregroundStyle(.secondary)
            content()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay {
            RoundedRectangle(cornerRadius: 12).strokeBorder(color, lineWidth: 2)
        }
    }
}

private struct LayoutFigure: View {
    private enum Child { case text, color, fixed }

    @State private var offered = 220.0
    @State private var child = Child.text
    @State private var chosen = CGSize.zero

    private let height = 100.0

    var body: some View {
        VStack(spacing: 14) {
            Group {
                switch child {
                case .text:
                    Text("Good morning, Sam").background(Color.orange.opacity(0.35))
                case .color:
                    Color.orange.opacity(0.35)
                case .fixed:
                    Color.orange.opacity(0.35).frame(width: 120, height: 60)
                }
            }
            .onGeometryChange(for: CGSize.self) { $0.size } action: { chosen = $0 }
            .frame(width: offered, height: height)
            .overlay {
                Rectangle()
                    .strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
            }
            .frame(maxWidth: .infinity, minHeight: height)

            VStack(alignment: .leading, spacing: 4) {
                Text("offered \(Int(offered)) × \(Int(height))")
                Text("chose   \(Int(chosen.width.rounded())) × \(Int(chosen.height.rounded()))").bold()
            }
            .font(.footnote.monospaced())
            .frame(maxWidth: .infinity, alignment: .leading)

            SettingPicker(title: "Child view", selection: $child, options: [
                ("Text", .text), ("Color", .color), ("Fixed frame", .fixed)
            ])
            HStack {
                Text("Width")
                Slider(value: $offered, in: 80...260) { Text("Width on offer") }
            }
        }
    }
}

private struct ModifierFigure: View {
    @State private var paddingFirst = true

    var body: some View {
        VStack(spacing: 16) {
            Group {
                if paddingFirst {
                    Text("Hello").padding(20).background(Color.blue.opacity(0.35))
                } else {
                    Text("Hello").background(Color.blue.opacity(0.35)).padding(20)
                }
            }
            .font(.title2)
            .overlay {
                Rectangle()
                    .strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
            }
            .frame(minHeight: 90)

            Caption(paddingFirst
                    ? "The padding was added first, so the background fills it too."
                    : "The background only knew about the text. The padding is an empty gap around it.")
            SettingPicker(title: "Order", selection: $paddingFirst, options: [
                ("Padding first", true), ("Background first", false)
            ])
            CodeBlock(code: "Text(\"Hello\")\n" + (paddingFirst
                ? "    .padding(20)\n    .background(.blue)"
                : "    .background(.blue)\n    .padding(20)"))
        }
    }
}
