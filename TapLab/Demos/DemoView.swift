import SwiftUI

/// Picks the live demo for a component. `complete` reports a finished challenge
/// by its index in `Lesson.challenges`.
struct DemoView: View {
    let id: ComponentID
    let complete: (Int) -> Void

    var body: some View {
        switch id {
        case .button: ButtonDemo(complete: complete)
        case .menu: MenuDemo(complete: complete)
        case .gestures: GestureDemo(complete: complete)
        case .toggle: ToggleDemo(complete: complete)
        case .slider: SliderDemo(complete: complete)
        case .stepper: StepperDemo(complete: complete)
        case .picker: PickerDemo(complete: complete)
        case .datePicker: DatePickerDemo(complete: complete)
        case .textField: TextFieldDemo(complete: complete)
        case .colorPicker: ColorPickerDemo(complete: complete)
        case .text: TextDemo(complete: complete)
        case .symbol: SymbolDemo(complete: complete)
        case .progress: ProgressDemo(complete: complete)
        case .stacks: StacksDemo(complete: complete)
        case .grid: GridDemo(complete: complete)
        case .list: ListDemo(complete: complete)
        case .navigation: NavigationDemo(complete: complete)
        case .tabs: TabsDemo(complete: complete)
        case .sheet: SheetDemo(complete: complete)
        case .alert: AlertDemo(complete: complete)
        }
    }
}

private struct ResetDemoKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    /// Puts the current demo back to how it started. Finished challenges stay finished.
    var resetDemo: () -> Void {
        get { self[ResetDemoKey.self] }
        set { self[ResetDemoKey.self] = newValue }
    }
}

/// The shared frame around every demo: the live component, the value it
/// controls, settings to change, and code that follows along.
struct DemoScaffold<Stage: View, Settings: View>: View {
    @Environment(\.resetDemo) private var resetDemo
    let state: String
    let code: String
    @ViewBuilder let stage: Stage
    @ViewBuilder let settings: Settings

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(spacing: 0) {
                stage
                    .frame(maxWidth: .infinity, minHeight: 130)
                    .padding(16)
                Divider()
                HStack {
                    Text(state)
                        .font(.footnote.monospaced())
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityLabel("Current state: \(state)")
                    Button("Reset", systemImage: "arrow.counterclockwise", action: resetDemo)
                        .font(.caption)
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Reset demo")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(Color(.separator))
            }

            VStack(spacing: 12) {
                settings
            }

            CodeBlock(code: code)
        }
        .card(padding: 14)
    }
}

/// A labeled segmented picker, used for most demo settings.
struct SettingPicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [(name: String, value: Value)]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Picker(title, selection: $selection) {
                ForEach(options, id: \.value) { option in
                    Text(option.name).tag(option.value)
                }
            }
            .pickerStyle(.segmented)
        }
    }
}
