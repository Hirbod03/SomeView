import SwiftUI
import UIKit

// The app's look, on top of the system's. Buttons, pickers and the rest stay
// standard, because they're what the app teaches.

/// The color scheme in use. A view that reads one of its colors is redrawn when the scheme changes.
@Observable
final class Theme {
    static let shared = Theme()
    private static let key = "palette"

    var palette: Palette {
        didSet {
            UserDefaults.standard.set(palette.id, forKey: Self.key)
            tintWindows()
        }
    }

    private init() {
        let saved = UserDefaults.standard.string(forKey: Self.key)
        palette = Palette.all.first { $0.id == saved } ?? .standard
    }

    /// Changes the accent color of the whole app. `tint(_:)` would also recolor
    /// switches, which stay green because that's how people will meet them.
    func tintWindows() {
        let accent = UIColor(palette.accent)
        UIWindow.appearance().tintColor = accent
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows { window.tintColor = accent }
        }
    }
}

extension UIColor {
    /// Follows light and dark mode.
    convenience init(_ shade: Palette.Shade) {
        let light = UIColor(shade.light), dark = UIColor(shade.dark)
        self.init { $0.userInterfaceStyle == .dark ? dark : light }
    }
}

extension ShapeStyle where Self == Color {
    /// Behind everything.
    static var bench: Color { Color(UIColor(Theme.shared.palette.bench)) }
    /// Cards on the bench. It's also for text on the accent color, because white
    /// can't be read on the pale accents of dark mode.
    static var surface: Color { Color(UIColor(Theme.shared.palette.surface)) }
    /// Areas within a card.
    static var inset: Color { Color(UIColor(Theme.shared.palette.inset)) }
    /// The color of the point of contact. It marks what comes next.
    static var contact: Color { Theme.shared.palette.dot }
}

extension LessonCategory {
    var pigment: Pigment { Theme.shared.palette.pigment(for: self) }
}

extension Pigment {
    /// The chapters share the color of the Input lessons.
    static var basics: Pigment { LessonCategory.input.pigment }
}

extension Font {
    /// The serif style used for titles. It grows with the reader's text size.
    static func display(_ style: TextStyle) -> Font {
        .system(style, design: .serif, weight: .bold)
    }
}

extension View {
    /// Places content on a card that fills the width.
    func card(padding: CGFloat = 18) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.surface, in: .rect(cornerRadius: 20))
    }

    /// A card in a pigment's own color, for the one thing worth noticing on a page.
    func card(_ pigment: Pigment) -> some View {
        self
            .foregroundStyle(pigment.ink)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(pigment.field, in: .rect(cornerRadius: 20))
    }

    /// Keeps a page readable on a wide screen, and puts it on the bench.
    func page(maxWidth: CGFloat = Theme.readableWidth) -> some View {
        self
            .frame(maxWidth: maxWidth, alignment: .leading)
            .padding(16)
            .frame(maxWidth: .infinity)
    }

    /// Gives a list or form the app's background, and keeps it as readable on a wide screen as
    /// the other pages. Its rows need `listRowBackground(.surface)`.
    func onBench() -> some View {
        modifier(Bench())
    }
}

private struct Bench: ViewModifier {
    @State private var width: CGFloat = 0

    func body(content: Content) -> some View {
        let margin = (width - Theme.readableWidth) / 2
        content
            // Margins, so that the page still scrolls from its edges. Nil keeps the standard ones.
            .contentMargins(.horizontal, margin > 20 ? margin : nil, for: .scrollContent)
            .scrollContentBackground(.hidden)
            .background(.bench)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }
}

extension Theme {
    /// The widest that a page with text gets.
    static let readableWidth: CGFloat = 640

    /// SwiftUI has no way to set the font of a navigation title.
    static func styleNavigationTitles() {
        let size = UIFont.preferredFont(forTextStyle: .largeTitle).pointSize
        let bold = UIFont.systemFont(ofSize: size, weight: .bold)
        let serif = bold.fontDescriptor.withDesign(.serif).map { UIFont(descriptor: $0, size: size) }
        UINavigationBar.appearance().largeTitleTextAttributes = [.font: serif ?? bold]
    }
}

/// A component's picture as a small tile.
struct SpecimenTile: View {
    let lesson: Lesson
    var size: CGFloat = 48

    var body: some View {
        Specimen(id: lesson.id, pigment: lesson.category.pigment)
            .frame(width: size, height: size)
            .clipShape(.rect(cornerRadius: size * 0.225))
    }
}

/// Counts steps with one dot each. If one of them is next, it has the color of the point of contact.
struct DotMeter: View {
    let done: [Bool]
    var next: Int?

    var body: some View {
        HStack(spacing: 6) {
            ForEach(done.indices, id: \.self) { index in
                Circle()
                    .fill(done[index] ? Color.accentColor : index == next ? .contact : Color(.systemFill))
                    .frame(maxWidth: 10, maxHeight: 10)
            }
        }
        .accessibilityHidden(true)
    }
}
