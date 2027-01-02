import SwiftUI

/// The files of a small app, and what each one makes.
struct AnatomyFigure: View {
    private enum File: String, CaseIterable, Identifiable {
        case app = "CoffeeApp.swift"
        case content = "ContentView.swift"
        case row = "CoffeeRow.swift"
        case assets = "Assets"

        var id: String { rawValue }
        var symbol: String { self == .assets ? "photo.on.rectangle" : "swift" }

        var code: String? {
            switch self {
            case .app: """
                @main
                struct CoffeeApp: App {
                    var body: some Scene {
                        WindowGroup {
                            ContentView()
                        }
                    }
                }
                """
            case .content: """
                struct ContentView: View {
                    var body: some View {
                        VStack {
                            Image("Cup")
                            CoffeeRow(name: "Mocha")
                            CoffeeRow(name: "Latte")
                        }
                    }
                }
                """
            case .row: """
                struct CoffeeRow: View {
                    let name: String

                    var body: some View {
                        Text(name).font(.headline)
                    }
                }
                """
            case .assets: nil
            }
        }

        var preview: String? {
            switch self {
            case .content: """
                #Preview {
                    ContentView()
                }
                """
            case .row: """
                #Preview {
                    CoffeeRow(name: "Decaf")
                }
                """
            case .app, .assets: nil
            }
        }

        func explanation(inPreview: Bool) -> String {
            switch self {
            case .app: inPreview
                ? "This file has no #Preview, so Xcode has no view to show for it."
                : "@main makes the app start here. WindowGroup makes the window, and ContentView goes inside it."
            case .content: inPreview
                ? "#Preview asks for a ContentView, so Xcode shows one next to the code."
                : "The root view. It holds the picture and both rows, so it's the parent of everything here."
            case .row: inPreview
                ? "#Preview makes a row with a name of its own. There's no decaf in the app, so people who use it never see this."
                : "A single row. ContentView uses it twice, each time with another name."
            case .assets: inPreview
                ? "Assets isn't code, so it has no #Preview. A view in a preview can use what's in it, though."
                : "Holds the picture, and also the app's icon and accent color. Image(\"Cup\") finds the picture by its name."
            }
        }
    }

    @State private var file = File.app
    @State private var inPreview = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 6) {
                ForEach(File.allCases) { row(for: $0) }
            }
            SettingPicker(title: "Show it in", selection: $inPreview, options: [
                ("Running app", false), ("Xcode's preview", true)
            ])
            if inPreview { canvas } else { window }
            Caption(file.explanation(inPreview: inPreview))
                .frame(minHeight: 66, alignment: .top)
            if let code = file.code { codeView(code) }
        }
        .animation(.default, value: file)
        .animation(.default, value: inPreview)
    }

    private func row(for file: File) -> some View {
        let isSelected = self.file == file
        return Button {
            self.file = file
        } label: {
            HStack(spacing: 10) {
                Image(systemName: file.symbol)
                    .frame(width: 28)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .accessibilityHidden(true)
                Text(file.rawValue)
                    // Shrinks a long name instead of breaking it.
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Spacer(minLength: 0)
            }
            .font(.callout.weight(.medium))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(isSelected ? Color.surface : Color.primary)
            .background(isSelected ? Color.accentColor : Color.inset, in: .rect(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: What the files make

    /// The app on a phone, with the part that the file makes outlined.
    private var window: some View {
        contentView
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(.inset, in: .rect(cornerRadius: 24))
            .modifier(Outline(isOn: file == .app, cornerRadius: 28))
            .padding(4)
    }

    /// Xcode's canvas, which only shows what's in the file's #Preview.
    private var canvas: some View {
        Group {
            switch file {
            case .content: contentView
            case .row: coffeeRow("Decaf")
            case .app, .assets: Text("Nothing to preview").foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 120)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
        }
        .padding(4)
    }

    private var contentView: some View {
        VStack(spacing: 14) {
            Cup()
                .modifier(Outline(isOn: !inPreview && file == .assets))
            coffeeRow("Mocha")
            coffeeRow("Latte")
        }
        .padding(8)
        .modifier(Outline(isOn: !inPreview && file == .content))
    }

    private func coffeeRow(_ name: String) -> some View {
        Text(name)
            .font(.headline)
            .modifier(Outline(isOn: !inPreview && file == .row))
    }

    // MARK: Their code

    /// Marks the #Preview when it's in use, and fades it when the app runs without it.
    private func codeView(_ code: String) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {
                Text(code)
                if let preview = file.preview {
                    Text(preview)
                        .foregroundStyle(inPreview ? .primary : .secondary)
                        .padding(6)
                        .background(inPreview ? Color.accentColor.opacity(0.25) : .clear, in: .rect(cornerRadius: 6))
                        .padding(-6)
                }
            }
            .fixedSize()
            .padding(12)
        }
        .font(.footnote.monospaced())
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.inset, in: .rect(cornerRadius: 12))
    }
}

/// The picture from the app's Assets: a cup of coffee, from above.
private struct Cup: View {
    var body: some View {
        ZStack {
            Circle().fill(Color(hex: 0xD9CFC3))
            Circle().fill(.white).padding(9)
            Circle().fill(Color(hex: 0x6B4226)).padding(15)
        }
        .frame(width: 72, height: 72)
        .accessibilityElement()
        .accessibilityLabel("Picture of a cup")
    }
}

private struct Outline: ViewModifier {
    let isOn: Bool
    var cornerRadius = 6.0

    func body(content: Content) -> some View {
        content.overlay {
            if isOn {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(Color.orange, lineWidth: 2)
                    .padding(-4)
                    .allowsHitTesting(false)
            }
        }
    }
}
