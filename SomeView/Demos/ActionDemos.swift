import SwiftUI

struct ButtonDemo: View {
    private enum Style { case borderless, bordered, prominent }

    let complete: (Int) -> Void
    @State private var taps = 0
    @State private var style = Style.bordered
    @State private var isDestructive = false
    @State private var isDisabled = false
    @State private var prediction: String?
    /// What `taps` was when someone tried the disabled button.
    @State private var tapsWhenTried: Int?

    var body: some View {
        DemoScaffold(state: "taps = \(taps)", code: code) {
            styledButton
                .controlSize(.large)
                .disabled(isDisabled)
                // A disabled button lets touches through to the views around it.
                .simultaneousGesture(TapGesture().onEnded {
                    guard isDisabled, prediction != nil else { return }
                    withAnimation { tapsWhenTried = taps }
                    complete(2)
                })
                .challenge {
                    Prediction(
                        question: "The button is disabled, and someone taps it. What happens to its action?",
                        choices: ["It runs as usual", "It doesn't run", "It runs once the button is enabled again"],
                        answer: "It doesn't run",
                        choice: $prediction,
                        instruction: isDisabled ? "Tap the button, and watch taps." : "Turn on Disabled below, then tap the button.",
                        outcome: tapsWhenTried.map {
                            "taps is still \($0). A disabled button ignores taps and doesn't save them for later. It looks faded, so people can tell."
                        })
                }
        } settings: {
            SettingPicker(title: "Style", selection: $style, options: [
                ("Borderless", .borderless), ("Bordered", .bordered), ("Prominent", .prominent)
            ])
            Toggle("Destructive role", isOn: $isDestructive)
            Toggle("Disabled", isOn: $isDisabled)
        }
        .onChange(of: taps) { if taps == 3 { complete(0) } }
        .onChange(of: style) { if style == .prominent { complete(1) } }
    }

    @ViewBuilder
    private var styledButton: some View {
        let button = Button(isDestructive ? "Delete" : "Tap me", role: isDestructive ? .destructive : nil) {
            taps += 1
        }
        switch style {
        case .borderless: button.buttonStyle(.borderless)
        case .bordered: button.buttonStyle(.bordered)
        case .prominent:
            let prominent = button.buttonStyle(.borderedProminent)
            // Destructive and disabled buttons don't have the accent color, so the system's label
            // suits them. The code leaves this out, because it's about this app's colors.
            if isDestructive || isDisabled {
                prominent
            } else {
                prominent.foregroundStyle(.surface)
            }
        }
    }

    private var code: String {
        let title = isDestructive ? "\"Delete\", role: .destructive" : "\"Tap me\""
        let styleName = switch style {
        case .borderless: "borderless"
        case .bordered: "bordered"
        case .prominent: "borderedProminent"
        }
        return """
        Button(\(title)) {
            taps += 1
        }
        .buttonStyle(.\(styleName))
        """ + (isDisabled ? "\n.disabled(true)" : "")
    }
}

struct MenuDemo: View {
    let complete: (Int) -> Void
    @State private var lastAction = "none"
    @State private var hasPrimaryAction = false

    var body: some View {
        DemoScaffold(state: "last action = \(lastAction)", code: code) {
            Group {
                if hasPrimaryAction {
                    Menu { items } label: { label } primaryAction: {
                        lastAction = "Add (primary)"
                        complete(1)
                    }
                } else {
                    Menu { items } label: { label }
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
        } settings: {
            Toggle("Primary action", isOn: $hasPrimaryAction)
            Text(hasPrimaryAction
                 ? "A tap runs the main action. Touch and hold to open the menu."
                 : "A tap opens the menu.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var label: some View {
        Label("Add", systemImage: "plus")
    }

    @ViewBuilder
    private var items: some View {
        Button("Take Photo", systemImage: "camera") { choose("Take Photo") }
        Button("Choose File", systemImage: "folder") { choose("Choose File") }
        Button("Scan Document", systemImage: "doc.viewfinder") { choose("Scan Document") }
    }

    private func choose(_ action: String) {
        lastAction = action
        complete(0)
    }

    private var code: String {
        """
        Menu {
            Button("Take Photo", systemImage: "camera") { }
            Button("Choose File", systemImage: "folder") { }
            Button("Scan Document", systemImage: "doc.viewfinder") { }
        } label: {
            Label("Add", systemImage: "plus")
        }
        """ + (hasPrimaryAction ? " primaryAction: {\n    add()\n}" : "")
    }
}

struct GestureDemo: View {
    private enum Kind { case tap, longPress, drag }

    let complete: (Int) -> Void
    @State private var kind = Kind.tap
    @State private var isHighlighted = false
    @State private var offset = CGSize.zero
    @State private var event = "waiting"

    var body: some View {
        DemoScaffold(state: "event = \(event)", code: code) {
            interactiveCard
                .animation(.spring(duration: 0.3), value: isHighlighted)
        } settings: {
            SettingPicker(title: "Gesture", selection: $kind, options: [
                ("Tap", .tap), ("Long press", .longPress), ("Drag", .drag)
            ])
        }
        .onChange(of: kind) {
            event = "waiting"
            isHighlighted = false
            offset = .zero
        }
    }

    private var card: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(isHighlighted ? Color.orange : Color.teal)
            .frame(width: 100, height: 100)
            .overlay {
                Image(systemName: "hand.draw")
                    .font(.largeTitle)
                    .foregroundStyle(.white)
            }
            .accessibilityLabel("Demo card")
    }

    @ViewBuilder
    private var interactiveCard: some View {
        switch kind {
        case .tap:
            card.onTapGesture {
                isHighlighted.toggle()
                event = "tapped"
                complete(0)
            }
        case .longPress:
            card.onLongPressGesture(minimumDuration: 0.5) {
                isHighlighted.toggle()
                event = "long pressed"
                complete(1)
            }
        case .drag:
            card
                .offset(offset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            offset = value.translation
                            event = "moved x \(Int(offset.width)), y \(Int(offset.height))"
                        }
                        .onEnded { _ in
                            withAnimation(.spring) { offset = .zero }
                            event = "let go"
                            complete(2)
                        }
                )
        }
    }

    private var code: String {
        switch kind {
        case .tap:
            """
            Card()
                .onTapGesture {
                    isHighlighted.toggle()
                }
            """
        case .longPress:
            """
            Card()
                .onLongPressGesture(minimumDuration: 0.5) {
                    isHighlighted.toggle()
                }
            """
        case .drag:
            """
            Card()
                .offset(offset)
                .gesture(
                    DragGesture()
                        .onChanged { offset = $0.translation }
                        .onEnded { _ in
                            withAnimation { offset = .zero }
                        }
                )
            """
        }
    }
}
