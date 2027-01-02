import SwiftUI

struct ToggleDemo: View {
    let complete: (Int) -> Void
    @State private var isOn = false
    @State private var usesButtonStyle = false
    @State private var prediction: String?
    @State private var outcome: String?

    var body: some View {
        DemoScaffold(state: "isOn = \(isOn)", code: code) {
            Group {
                if usesButtonStyle {
                    toggle.toggleStyle(.button)
                } else {
                    toggle.toggleStyle(.switch)
                }
            }
            .challenge {
                Prediction(
                    question: "Your code runs isOn.toggle(), and nobody touches the switch. What does the switch do?",
                    choices: ["It stays as it was", "It moves, then jumps back", "It moves to match isOn"],
                    answer: "It moves to match isOn",
                    choice: $prediction,
                    instruction: "Run the code with this button, and watch the switch.",
                    outcome: outcome) {
                        Button("Run isOn.toggle()", action: runToggle)
                            .buttonStyle(.bordered)
                            .controlSize(.large)
                    }
            }
        } settings: {
            SettingPicker(title: "Style", selection: $usesButtonStyle, options: [
                ("Switch", false), ("Button", true)
            ])
        }
        .onChange(of: usesButtonStyle) { if usesButtonStyle { complete(1) } }
    }

    private func runToggle() {
        withAnimation {
            isOn.toggle()
            outcome = "The code set isOn to \(isOn), and the switch followed. A toggle has no value of its own. It shows yours, and changes yours when someone taps it."
        }
        complete(0)
    }

    private var toggle: some View {
        Toggle("Airplane Mode", systemImage: "airplane", isOn: $isOn)
    }

    private var code: String {
        """
        @State private var isOn = \(isOn)

        Toggle("Airplane Mode",
               systemImage: "airplane", isOn: $isOn)
            .toggleStyle(.\(usesButtonStyle ? "button" : "switch"))
        """
    }
}

struct SliderDemo: View {
    let complete: (Int) -> Void
    @State private var value = 30.0
    @State private var snaps = false

    var body: some View {
        DemoScaffold(state: "value = \(value.formatted(.number.precision(.fractionLength(snaps ? 0 : 1))))", code: code) {
            VStack(spacing: 16) {
                Image(systemName: "sun.max.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.yellow)
                    .opacity(0.15 + value / 100 * 0.85)
                    .accessibilityHidden(true)
                if snaps {
                    Slider(value: $value, in: 0...100, step: 10) { Text("Brightness") }
                } else {
                    Slider(value: $value, in: 0...100) { Text("Brightness") }
                }
            }
        } settings: {
            Toggle("Snap to steps", isOn: $snaps)
        }
        .onChange(of: snaps) {
            if snaps { value = (value / 10).rounded() * 10 }
        }
        .onChange(of: value) {
            if value >= 100 { complete(0) }
            if snaps && value == 50 { complete(1) }
        }
    }

    private var code: String {
        """
        @State private var value = 30.0

        Slider(value: $value, in: 0...100\(snaps ? ",\n       step: 10" : "")) {
            Text("Brightness")  // read by VoiceOver
        }
        """
    }
}

struct StepperDemo: View {
    let complete: (Int) -> Void
    @State private var guests = 2
    @State private var step = 1

    var body: some View {
        DemoScaffold(state: "guests = \(guests)", code: code) {
            Stepper("Guests: \(guests)", value: $guests, in: 0...10, step: step)
        } settings: {
            SettingPicker(title: "Count by", selection: $step, options: [("1", 1), ("2", 2)])
        }
        .onChange(of: guests) {
            if guests == 10 { complete(0) }
            if step == 2 { complete(1) }
        }
    }

    private var code: String {
        """
        @State private var guests = 2

        Stepper("Guests: \\(guests)",
                value: $guests, in: 0...10\(step == 1 ? "" : ",\n        step: \(step)"))
        """
    }
}

struct PickerDemo: View {
    private enum Style: String { case segmented, menu, wheel }

    let complete: (Int) -> Void
    private let flavors = ["Vanilla", "Mint", "Mango"]
    @State private var flavor = "Vanilla"
    @State private var style = Style.segmented
    @State private var stylesSeen: Set<Style> = [.segmented]

    var body: some View {
        DemoScaffold(state: "flavor = \"\(flavor)\"", code: code) {
            switch style {
            case .segmented: picker.pickerStyle(.segmented)
            case .menu: picker.pickerStyle(.menu)
            case .wheel: picker.pickerStyle(.wheel)
            }
        } settings: {
            SettingPicker(title: "Style", selection: $style, options: [
                ("Segmented", .segmented), ("Menu", .menu), ("Wheel", .wheel)
            ])
        }
        .onChange(of: flavor) { complete(0) }
        .onChange(of: style) {
            stylesSeen.insert(style)
            if stylesSeen.count == 3 { complete(1) }
        }
    }

    private var picker: some View {
        Picker("Flavor", selection: $flavor) {
            ForEach(flavors, id: \.self) { Text($0) }
        }
    }

    private var code: String {
        """
        @State private var flavor = "Vanilla"

        Picker("Flavor", selection: $flavor) {
            ForEach(flavors, id: \\.self) { Text($0) }
        }
        .pickerStyle(.\(style.rawValue))
        """
    }
}

struct DatePickerDemo: View {
    private enum Style: String { case compact, graphical, wheel }

    let complete: (Int) -> Void
    @State private var date = Date.now
    @State private var style = Style.compact
    @State private var includesTime = false

    private var components: DatePickerComponents {
        includesTime ? [.date, .hourAndMinute] : [.date]
    }

    var body: some View {
        DemoScaffold(state: "date = \(date.formatted(date: .abbreviated, time: includesTime ? .shortened : .omitted))", code: code) {
            switch style {
            case .compact: picker.datePickerStyle(.compact)
            case .graphical: picker.datePickerStyle(.graphical)
            case .wheel: picker.datePickerStyle(.wheel).labelsHidden()
            }
        } settings: {
            SettingPicker(title: "Style", selection: $style, options: [
                ("Compact", .compact), ("Graphical", .graphical), ("Wheel", .wheel)
            ])
            Toggle("Include the time", isOn: $includesTime)
        }
        .onChange(of: date) { old, new in
            if !Calendar.current.isDate(old, inSameDayAs: new) { complete(0) }
        }
        .onChange(of: style) { if style == .graphical { complete(1) } }
    }

    private var picker: some View {
        DatePicker("Departure", selection: $date, displayedComponents: components)
    }

    private var code: String {
        """
        @State private var date = Date.now

        DatePicker("Departure", selection: $date,
                   displayedComponents: \(includesTime ? "[.date,\n                                 .hourAndMinute]" : ".date"))
            .datePickerStyle(.\(style.rawValue))
        """
    }
}

struct TextFieldDemo: View {
    private enum Keyboard { case standard, email, number }

    let complete: (Int) -> Void
    @State private var text = ""
    @State private var submitted = ""
    @State private var keyboard = Keyboard.standard
    @State private var isSecure = false
    @State private var prediction: String?
    @State private var outcome: String?
    @State private var didCopy = false
    @FocusState private var isFocused: Bool

    private var keyboardType: UIKeyboardType {
        switch keyboard {
        case .standard: .default
        case .email: .emailAddress
        case .number: .numberPad
        }
    }

    private var label: String { isSecure ? "Password" : "Nickname" }

    private var state: String {
        let shown = isSecure ? String(repeating: "•", count: text.count) : text
        return "text = \"\(shown)\"" + (submitted.isEmpty ? "" : "  (submitted)")
    }

    var body: some View {
        DemoScaffold(state: state, code: code) {
            VStack(alignment: .leading, spacing: 6) {
                Text(label)
                    .font(.subheadline)
                Group {
                    if isSecure {
                        SecureField(label, text: $text, prompt: Text("Required"))
                    } else {
                        TextField(label, text: $text, prompt: Text("Required"))
                    }
                }
                // Without this, VoiceOver only gets the prompt.
                .accessibilityLabel(label)
                .textFieldStyle(.roundedBorder)
                .keyboardType(keyboardType)
                .autocorrectionDisabled()
                .focused($isFocused)
                .onSubmit {
                    submitted = text
                    if !text.isEmpty { complete(0) }
                }
            }
            .challenge {
                Prediction(
                    question: "The Number keyboard is on, and someone pastes “12 apples” into the field. What ends up in text?",
                    choices: ["Nothing, the paste is refused", "“12 apples”, letters included", "“12”, because letters are dropped"],
                    answer: "“12 apples”, letters included",
                    choice: $prediction,
                    instruction: keyboard == .number
                        ? "Copy the words with this button. Then touch and hold the field, and choose Paste."
                        : "Switch the keyboard to Number below.",
                    outcome: outcome) {
                        if keyboard == .number {
                            Button(didCopy ? "Copied" : "Copy “12 apples”", systemImage: didCopy ? "checkmark" : "doc.on.doc") {
                                UIPasteboard.general.string = "12 apples"
                                didCopy = true
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.large)
                        }
                    }
            }
        } settings: {
            SettingPicker(title: "Keyboard", selection: $keyboard, options: [
                ("Standard", .standard), ("Email", .email), ("Number", .number)
            ])
            if keyboard == .number {
                Text("The number pad has no return key, so your app must offer another way to finish.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Toggle("Secure", isOn: $isSecure)
            Text("iOS 27 has a newer style for this border, called .bordered. The one here works on older versions too.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            if isFocused {
                Button("Hide keyboard") { isFocused = false }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .onChange(of: text) { old, new in
            submitted = ""
            guard keyboard == .number, prediction != nil,
                  new.count(where: \.isLetter) > old.count(where: \.isLetter) else { return }
            withAnimation {
                outcome = "The letters got in. keyboardType only chooses which keys appear, and it checks nothing. Check text in your code before you use it."
            }
            complete(1)
        }
        .onChange(of: isSecure) {
            text = ""
            if isSecure { complete(2) }
        }
    }

    private var code: String {
        let keyboardLine = switch keyboard {
        case .standard: ""
        case .email: "\n    .keyboardType(.emailAddress)"
        case .number: "\n    .keyboardType(.numberPad)"
        }
        return """
        @State private var text = ""

        Text("\(label)")
        \(isSecure ? "SecureField" : "TextField")("\(label)", text: $text,
                  prompt: Text("Required"))
            .accessibilityLabel("\(label)")
            .textFieldStyle(.roundedBorder)\(keyboardLine)
            .onSubmit { save(text) }
        """
    }
}

struct ColorPickerDemo: View {
    let complete: (Int) -> Void
    @Environment(\.self) private var environment
    @State private var color = Color.teal
    @State private var supportsOpacity = false

    /// The color as hex, such as "#FF9500", plus its opacity if it isn't solid.
    private var colorName: String {
        let resolved = color.resolve(in: environment)
        let hex = [resolved.red, resolved.green, resolved.blue]
            .map { String(format: "%02X", Int((min(max($0, 0), 1) * 255).rounded())) }
            .joined()
        let opacity = Int((resolved.opacity * 100).rounded())
        return "#\(hex)" + (opacity < 100 ? ", \(opacity)% opacity" : "")
    }

    var body: some View {
        DemoScaffold(state: "color = \(colorName)", code: code) {
            VStack(spacing: 16) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color)
                    .frame(height: 70)
                    .accessibilityHidden(true)
                ColorPicker("Calendar color", selection: $color, supportsOpacity: supportsOpacity)
            }
        } settings: {
            Toggle("Allow transparency", isOn: $supportsOpacity)
        }
        .onChange(of: color) { complete(0) }
    }

    private var code: String {
        """
        @State private var color = Color.teal

        ColorPicker("Calendar color", selection: $color,
                    supportsOpacity: \(supportsOpacity))
        """
    }
}
