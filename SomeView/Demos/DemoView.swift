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

private struct DemoFilesKey: EnvironmentKey {
    static let defaultValue: [Sample] = []
}

extension EnvironmentValues {
    /// Puts the current demo back to how it started. Finished challenges stay finished.
    var resetDemo: () -> Void {
        get { self[ResetDemoKey.self] }
        set { self[ResetDemoKey.self] = newValue }
    }

    /// Complete files with the demo's component, offered next to its code.
    var demoFiles: [Sample] {
        get { self[DemoFilesKey.self] }
        set { self[DemoFilesKey.self] = newValue }
    }
}

/// The shared frame around every demo: the live component, the value it
/// controls, code that follows along, and settings to change. The settings come
/// last, so that the hand using them doesn't cover what they do.
struct DemoScaffold<Stage: View, Settings: View>: View {
    @Environment(\.resetDemo) private var resetDemo
    @Environment(\.demoFiles) private var files
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let state: String
    let code: String
    @ViewBuilder let stage: Stage
    @ViewBuilder let settings: Settings

    var body: some View {
        // Side by side, very large text leaves no room for the value.
        let bar = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: 0))
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 0) {
                stage
                    .frame(maxWidth: .infinity, minHeight: 130)
                    .padding(16)
                Divider()
                bar {
                    Text(state)
                        .font(.footnote.monospaced())
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityLabel("Current state: \(state)")
                    Button("Reset", systemImage: "arrow.counterclockwise", action: resetDemo)
                        .buttonStyle(SmallButtonStyle())
                        .accessibilityLabel("Reset demo")
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(Color(.separator))
            }

            CodeBlock(code: code, files: files)

            if Settings.self != EmptyView.self {
                VStack(spacing: 12) {
                    settings
                }
            }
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
