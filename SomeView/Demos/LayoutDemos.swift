import SwiftUI

struct StacksDemo: View {
    private enum Kind: String { case vertical = "VStack", horizontal = "HStack", layered = "ZStack" }
    private enum Position { case start, center, end }

    let complete: (Int) -> Void
    @State private var kind = Kind.vertical
    @State private var position = Position.center
    @State private var spacing = 12.0
    @State private var kindsSeen: Set<Kind> = [.vertical]

    private var matchesPicture: Bool { kind == .horizontal && position == .end && spacing == 0 }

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
        DemoScaffold(state: "3 views in \(kind == .horizontal ? "an" : "a") \(kind.rawValue)", code: code) {
            layout { blocks(areFlat: kind == .vertical) }
                .frame(height: 190)
                .animation(.spring, value: kind)
                .animation(.spring, value: position)
                .animation(.spring, value: spacing)
                .challenge {
                    TargetPicture(
                        description: "three blocks side by side, from large to small. They touch each other, and all stand on the same line.",
                        isMatched: matchesPicture,
                        explanation: "The stack decides the direction. Its alignment works across that direction, and its spacing along it.") {
                        HStack(alignment: .bottom, spacing: 0) { blocks(areFlat: false) }
                    }
                }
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
        .onChange(of: matchesPicture) { if matchesPicture { complete(1) } }
    }

    @ViewBuilder
    private func blocks(areFlat: Bool) -> some View {
        block("1", color: .teal, size: 84, isFlat: areFlat)
        block("2", color: .orange, size: 60, isFlat: areFlat)
        block("3", color: .pink, size: 38, isFlat: areFlat)
    }

    private func block(_ label: String, color: Color, size: CGFloat, isFlat: Bool) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(color)
            .frame(width: size, height: isFlat ? size * 0.75 : size)
            .overlay {
                // The block can't grow with the text.
                Text(label)
                    .bold()
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.3)
            }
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

struct ScrollDemo: View {
    /// Snapping as a switch, because changing the kind of behavior would make a new view
    /// that starts at the first card again.
    private struct Snapping: ScrollTargetBehavior {
        let isOn: Bool

        func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
            if isOn { ViewAlignedScrollTargetBehavior().updateTarget(&target, context: context) }
        }
    }

    let complete: (Int) -> Void
    @State private var isHorizontal = false
    @State private var snaps = false
    @State private var tapped: Int?

    var body: some View {
        DemoScaffold(state: "tapped = \(tapped.map(String.init) ?? "nil")", code: code) {
            ScrollView(isHorizontal ? .horizontal : .vertical) {
                let layout = isHorizontal ? AnyLayout(HStackLayout(spacing: 10)) : AnyLayout(VStackLayout(spacing: 10))
                layout {
                    ForEach(1...8, id: \.self) { number in
                        card(number)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(Snapping(isOn: snaps))
            .frame(height: 200)
        } settings: {
            SettingPicker(title: "Direction", selection: $isHorizontal, options: [("Vertical", false), ("Horizontal", true)])
            Toggle("Snap to cards", isOn: $snaps)
        }
        .onChange(of: isHorizontal) { if isHorizontal { complete(1) } }
    }

    private func card(_ number: Int) -> some View {
        Button {
            tapped = number
            if number == 8 { complete(0) }
        } label: {
            Text("Card \(number)")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: isHorizontal ? nil : .infinity, maxHeight: isHorizontal ? .infinity : nil)
                .frame(width: isHorizontal ? 130 : nil, height: isHorizontal ? nil : 76)
                .background(tapped == number ? Color.orange : Color.blue, in: .rect(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(tapped == number ? .isSelected : [])
    }

    private var code: String {
        let stack = isHorizontal ? "HStack" : "VStack"
        let layout = snaps ? "\n    .scrollTargetLayout()" : ""
        let behavior = snaps ? "\n.scrollTargetBehavior(.viewAligned)" : ""
        return """
        ScrollView(.\(isHorizontal ? "horizontal" : "vertical")) {
            \(stack) {
                ForEach(1...8, id: \\.self) { number in
                    Card(number)
                }
            }\(layout)
        }\(behavior)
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
    @State private var prediction: String?
    @State private var outcome: String?

    private let extras = ["Bread", "Tomatoes", "Rice", "Honey", "Lemons"]

    var body: some View {
        DemoScaffold(state: state, code: code) {
            Group {
                if isGrouped {
                    list.listStyle(.insetGrouped)
                } else {
                    list.listStyle(.plain)
                }
            }
            .frame(height: 200)
            // A plain list only colors its rows, and in dark mode the card around it isn't black.
            .background(Color(.systemBackground))
            .clipShape(.rect(cornerRadius: 10))
            .challenge {
                Prediction(
                    question: "Someone deletes the second row, which shows items[1]. What is items[1] after that?",
                    choices: ["The item from the row below it", "An empty place in the array", "Still the same item, but hidden"],
                    answer: "The item from the row below it",
                    choice: $prediction,
                    instruction: items.count < 3
                        ? "Add rows below until there are 3. Then swipe the second row to the left and delete it."
                        : "Swipe the second row to the left and delete it. Watch items[1].",
                    outcome: outcome)
            }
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

    private var state: String {
        "items.count = \(items.count)" + (items.count > 1 ? "\nitems[1] = \"\(items[1].name)\"" : "")
    }

    private var list: some View {
        List {
            ForEach(items) { item in
                Text(item.name)
            }
            .onDelete { offsets in
                let isSecondOfThree = offsets == [1] && items.count >= 3
                items.remove(atOffsets: offsets)
                guard isSecondOfThree, prediction != nil else { return }
                withAnimation {
                    outcome = "items[1] is now “\(items[1].name)”. onDelete gave the code a position, and the code removed that item. The ones after it moved up. Positions change, so List tells rows apart by their id."
                }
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
