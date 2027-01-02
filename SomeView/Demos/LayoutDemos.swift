import SwiftUI

struct StacksDemo: View {
    private enum Kind: String { case vertical = "VStack", horizontal = "HStack", layered = "ZStack" }
    private enum Position { case start, center, end }

    let complete: (Int) -> Void
    @State private var kind = Kind.vertical
    @State private var position = Position.center
    @State private var spacing = 12.0
    @State private var kindsSeen: Set<Kind> = [.vertical]

    private var layout: AnyLayout {
        switch kind {
        case .vertical:
            AnyLayout(VStackLayout(alignment: horizontalAlignment, spacing: spacing))
        case .horizontal:
            AnyLayout(HStackLayout(alignment: verticalAlignment, spacing: spacing))
        case .layered:
            AnyLayout(ZStackLayout(alignment: Alignment(horizontal: horizontalAlignment, vertical: verticalAlignment)))
        }
    }

    private var horizontalAlignment: HorizontalAlignment {
        switch position {
        case .start: .leading
        case .center: .center
        case .end: .trailing
        }
    }

    private var verticalAlignment: VerticalAlignment {
        switch position {
        case .start: .top
        case .center: .center
        case .end: .bottom
        }
    }

    var body: some View {
        DemoScaffold(state: "3 views in a \(kind.rawValue)", code: code) {
            layout {
                block("1", color: .teal, size: 84)
                block("2", color: .orange, size: 60)
                block("3", color: .pink, size: 38)
            }
            .frame(height: 230)
            .animation(.spring, value: kind)
            .animation(.spring, value: position)
            .animation(.spring, value: spacing)
        } settings: {
            SettingPicker(title: "Stack", selection: $kind, options: [
                ("VStack", .vertical), ("HStack", .horizontal), ("ZStack", .layered)
            ])
            SettingPicker(title: "Alignment", selection: $position, options: [
                (positionName(.start), .start), ("Center", .center), (positionName(.end), .end)
            ])
            if kind != .layered {
                Stepper("Spacing: \(Int(spacing))", value: $spacing, in: 0...20, step: 4)
            }
        }
        .onChange(of: kind) {
            kindsSeen.insert(kind)
            if kindsSeen.count == 3 { complete(0) }
        }
        .onChange(of: spacing) { if spacing == 0 { complete(1) } }
    }

    private func block(_ label: String, color: Color, size: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(color)
            .frame(width: size, height: kind == .vertical ? size * 0.75 : size)
            .overlay { Text(label).bold().foregroundStyle(.white) }
    }

    private func positionName(_ position: Position) -> String {
        switch (position, kind) {
        case (.start, .layered): "Top Leading"
        case (.end, .layered): "Bottom Trailing"
        default: alignmentCode(position).capitalized
        }
    }

    private func alignmentCode(_ position: Position) -> String {
        switch (position, kind) {
        case (.center, _): "center"
        case (.start, .vertical): "leading"
        case (.end, .vertical): "trailing"
        case (.start, .horizontal): "top"
        case (.end, .horizontal): "bottom"
        case (.start, .layered): "topLeading"
        case (.end, .layered): "bottomTrailing"
        }
    }

    private var code: String {
        let spacingCode = kind == .layered ? "" : ", spacing: \(Int(spacing))"
        return """
        \(kind.rawValue)(alignment: .\(alignmentCode(position))\(spacingCode)) {
            Block("1")
            Block("2")
            Block("3")
        }
        """
    }
}

struct GridDemo: View {
    let complete: (Int) -> Void
    @State private var columnCount = 3
    @State private var isAdaptive = false
    @State private var selected: Int?

    private var columns: [GridItem] {
        isAdaptive
            ? [GridItem(.adaptive(minimum: 50), spacing: 8)]
            : Array(repeating: GridItem(.flexible(), spacing: 8), count: columnCount)
    }

    var body: some View {
        DemoScaffold(state: "selected = \(selected.map(String.init) ?? "nil")", code: code) {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(1...12, id: \.self) { number in
                    Button {
                        selected = number
                    } label: {
                        Text("\(number)")
                            .bold()
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(selected == number ? Color.orange : Color.blue, in: .rect(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }
            .animation(.default, value: columnCount)
            .animation(.default, value: isAdaptive)
        } settings: {
            Toggle("Adaptive", isOn: $isAdaptive)
            if !isAdaptive {
                Stepper("Columns: \(columnCount)", value: $columnCount, in: 1...5)
            }
        }
        .onChange(of: columnCount) { if columnCount == 4 { complete(0) } }
        .onChange(of: isAdaptive) { if isAdaptive { complete(1) } }
    }

    private var code: String {
        let columnsCode = isAdaptive
            ? "[\n    GridItem(.adaptive(minimum: 50))\n]"
            : "Array(repeating: GridItem(.flexible()),\n                    count: \(columnCount))"
        return """
        let columns = \(columnsCode)

        LazyVGrid(columns: columns) {
            ForEach(1...12, id: \\.self) { number in
                Tile(number)
            }
        }
        """
    }
}

struct ListDemo: View {
    private struct Item: Identifiable {
        let id = UUID()
        let name: String
    }

    let complete: (Int) -> Void
    @State private var items = ["Oat milk", "Bananas", "Coffee"].map(Item.init(name:))
    @State private var isGrouped = false

    private let extras = ["Bread", "Tomatoes", "Rice", "Honey", "Lemons"]

    var body: some View {
        DemoScaffold(state: "items.count = \(items.count)", code: code) {
            Group {
                if isGrouped {
                    list.listStyle(.insetGrouped)
                } else {
                    list.listStyle(.plain)
                }
            }
            .frame(height: 260)
            // A plain list only colors its rows, and in dark mode the card around it isn't black.
            .background(Color(.systemBackground))
            .clipShape(.rect(cornerRadius: 10))
        } settings: {
            SettingPicker(title: "Style", selection: $isGrouped, options: [("Plain", false), ("Inset grouped", true)])
            Button("Add a row", systemImage: "plus") {
                withAnimation {
                    items.append(Item(name: extras.randomElement() ?? "Bread"))
                }
                complete(1)
            }
            .buttonStyle(.bordered)
        }
    }

    private var list: some View {
        List {
            ForEach(items) { item in
                Text(item.name)
            }
            .onDelete { offsets in
                items.remove(atOffsets: offsets)
                complete(0)
            }
        }
    }

    private var code: String {
        """
        List {
            ForEach(items) { item in
                Text(item.name)
            }
            .onDelete { items.remove(atOffsets: $0) }
        }
        .listStyle(.\(isGrouped ? "insetGrouped" : "plain"))
        """
    }
}
