import SwiftUI

struct TextDemo: View {
    private enum Style: String { case caption, body, headline, largeTitle }

    let complete: (Int) -> Void
    @State private var style = Style.body
    @State private var isCentered = false
    @State private var isOneLine = false

    private var matchesPicture: Bool { style == .headline && isCentered && !isOneLine }

    private var font: Font {
        switch style {
        case .caption: .caption
        case .body: .body
        case .headline: .headline
        case .largeTitle: .largeTitle
        }
    }

    var body: some View {
        DemoScaffold(state: "font = .\(style.rawValue)", code: code) {
            sentence
                .font(font)
                .multilineTextAlignment(isCentered ? .center : .leading)
                .lineLimit(isOneLine ? 1 : nil)
                .animation(.default, value: style)
                .challenge {
                    TargetPicture(
                        description: "the same sentence, as large as body text but bolder. Every line is centered, and nothing is cut off.",
                        isMatched: matchesPicture,
                        explanation: "A headline is as large as body text, but bolder. That's enough to set it apart.") {
                        sentence
                            .font(.headline)
                            .multilineTextAlignment(.center)
                    }
                }
        } settings: {
            SettingPicker(title: "Text style", selection: $style, options: [
                ("Caption", .caption), ("Body", .body), ("Headline", .headline), ("Large Title", .largeTitle)
            ])
            Toggle("Centered", isOn: $isCentered)
            Toggle("Limit to 1 line", isOn: $isOneLine)
        }
        .onChange(of: matchesPicture) { if matchesPicture { complete(0) } }
        .onChange(of: isOneLine) { if isOneLine { complete(1) } }
    }

    private var sentence: Text {
        Text("The quick brown fox jumps over the lazy dog, then stops for a nap.")
    }

    private var code: String {
        """
        Text("The quick brown fox…")
            .font(.\(style.rawValue))
        """
        + (isCentered ? "\n    .multilineTextAlignment(.center)" : "")
        + (isOneLine ? "\n    .lineLimit(1)" : "")
    }
}

struct SymbolDemo: View {
    private enum Rendering: String { case monochrome, hierarchical, multicolor }

    let complete: (Int) -> Void
    @State private var name = "cloud.sun.rain.fill"
    @State private var rendering = Rendering.monochrome
    @State private var size = 72.0
    @State private var bounces = 0

    private var mode: SymbolRenderingMode {
        switch rendering {
        case .monochrome: .monochrome
        case .hierarchical: .hierarchical
        case .multicolor: .multicolor
        }
    }

    var body: some View {
        DemoScaffold(state: "bounces = \(bounces)", code: code) {
            Button {
                bounces += 1
                complete(0)
            } label: {
                Image(systemName: name)
                    .font(.system(size: size))
                    .symbolRenderingMode(mode)
                    .foregroundStyle(.teal)
                    .symbolEffect(.bounce, value: bounces)
                    .frame(height: 120)
                    .padding(.horizontal, 16)
                    // Multicolor clouds are white, so they need a backdrop.
                    .background(rendering == .multicolor ? Color(.systemGray) : .clear, in: .rect(cornerRadius: 16))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Bounce the symbol")
        } settings: {
            SettingPicker(title: "Symbol", selection: $name, options: [
                ("Weather", "cloud.sun.rain.fill"), ("Bell", "bell.badge.fill"), ("Person", "person.crop.circle.badge.plus")
            ])
            SettingPicker(title: "Rendering", selection: $rendering, options: [
                ("Single", .monochrome), ("Layered", .hierarchical), ("Multicolor", .multicolor)
            ])
            HStack {
                Text("Size")
                Slider(value: $size, in: 32...100) { Text("Size") }
            }
        }
        .onChange(of: rendering) { if rendering == .multicolor { complete(1) } }
    }

    private var code: String {
        """
        Image(systemName: "\(name)")
            .font(.system(size: \(Int(size))))
            .symbolRenderingMode(.\(rendering.rawValue))
            .foregroundStyle(.teal)
            .symbolEffect(.bounce, value: bounces)
        """
    }
}

struct PhotoDemo: View {
    private enum Scaling { case stretch, fit, fill }

    /// Drawn in code, so it has a size of its own like any photo.
    private static let beach = Image(size: CGSize(width: 240, height: 160), label: Text("A beach with a sun")) { context in
        context.scaleBy(x: 0.8, y: 0.8)
        context.fill(Path(CGRect(x: 0, y: 0, width: 300, height: 120)), with: .color(.cyan))
        context.fill(Path(ellipseIn: CGRect(x: 125, y: 25, width: 50, height: 50)), with: .color(.yellow))
        context.fill(Path(CGRect(x: 0, y: 100, width: 300, height: 50)), with: .color(.blue))
        context.fill(Path(CGRect(x: 0, y: 145, width: 300, height: 55)), with: .color(.orange))
        // One at each side, to see what gets cut off.
        for x in [12.0, 238] {
            context.fill(Path(ellipseIn: CGRect(x: x, y: 125, width: 50, height: 50)), with: .color(.red))
            context.fill(Path(ellipseIn: CGRect(x: x + 15, y: 140, width: 20, height: 20)), with: .color(.white))
        }
    }

    let complete: (Int) -> Void
    @State private var isResizable = false
    @State private var scaling = Scaling.stretch
    @State private var isClipped = false

    var body: some View {
        DemoScaffold(state: "240 × 160 in 120 × 120", code: code) {
            Group {
                if isClipped { framed.clipped() } else { framed }
            }
            .overlay {
                Rectangle()
                    .strokeBorder(Color.primary, style: StrokeStyle(lineWidth: 1.5, dash: [5]))
            }
            // As high as the picture in its own size, so nothing moves when it changes.
            .frame(maxWidth: .infinity, minHeight: 160)
        } settings: {
            Toggle("Resizable", isOn: $isResizable)
            if isResizable {
                SettingPicker(title: "Scaling", selection: $scaling, options: [
                    ("None", .stretch), ("Fit", .fit), ("Fill", .fill)
                ])
            }
            Toggle("Clipped", isOn: $isClipped)
        }
        .onChange(of: [isResizable, isClipped]) { check() }
        .onChange(of: scaling) { check() }
    }

    private var framed: some View {
        picture.frame(width: 120, height: 120)
    }

    @ViewBuilder private var picture: some View {
        switch (isResizable, scaling) {
        case (false, _): Self.beach
        case (true, .stretch): Self.beach.resizable()
        case (true, .fit): Self.beach.resizable().scaledToFit()
        case (true, .fill): Self.beach.resizable().scaledToFill()
        }
    }

    private func check() {
        guard isResizable else { return }
        if scaling == .fit { complete(0) }
        if scaling == .fill && isClipped { complete(1) }
    }

    private var code: String {
        var lines = ["Image(\"beach\")"]
        if isResizable {
            lines.append("    .resizable()")
            if scaling != .stretch { lines.append(scaling == .fit ? "    .scaledToFit()" : "    .scaledToFill()") }
        }
        lines.append("    .frame(width: 120, height: 120)")
        if isClipped { lines.append("    .clipped()") }
        return lines.joined(separator: "\n")
    }
}

struct ProgressDemo: View {
    let complete: (Int) -> Void
    @State private var isSpinner = false
    @State private var fraction = 0.0
    @State private var isRunning = false

    var body: some View {
        DemoScaffold(state: isSpinner ? "no value: amount unknown" : "fraction = \(fraction.formatted(.percent.precision(.fractionLength(0))))", code: code) {
            if isSpinner {
                ProgressView("Fetching your photos…")
                    .controlSize(.large)
            } else {
                ProgressView("Downloading…", value: fraction)
            }
        } settings: {
            SettingPicker(title: "Kind", selection: $isSpinner, options: [("Bar", false), ("Spinner", true)])
            if !isSpinner {
                Button(isRunning ? "Downloading…" : "Start download") { isRunning = true }
                    .buttonStyle(.bordered)
                    .disabled(isRunning)
            }
        }
        .onChange(of: isSpinner) {
            isRunning = false
            if isSpinner { complete(1) }
        }
        // Cancelled automatically when the view goes away or `isRunning` changes.
        .task(id: isRunning) {
            guard isRunning else { return }
            fraction = 0
            for step in 1...20 {
                do {
                    try await Task.sleep(for: .milliseconds(120))
                } catch {
                    return
                }
                withAnimation { fraction = Double(step) / 20 }
            }
            complete(0)
            isRunning = false
        }
    }

    private var code: String {
        isSpinner
            ? "ProgressView(\"Fetching your photos…\")"
            : """
            @State private var fraction = 0.0  // 0 to 1

            ProgressView("Downloading…", value: fraction)
            """
    }
}
