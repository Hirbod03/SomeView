import SwiftUI
import UIKit

// The app's look, on top of the system's. Buttons, pickers and the rest stay
// standard, because they're what the app teaches.

extension ShapeStyle where Self == Color {
    /// Behind everything.
    static var bench: Color { Color(.bench) }
    /// Cards on the bench.
    static var surface: Color { Color(.surface) }
    /// Areas within a card.
    static var inset: Color { Color(.inset) }
    /// The orange of the point of contact. It marks what comes next.
    static var contact: Color { Color(hex: 0xFF6A13) }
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
    func page(maxWidth: CGFloat = 640) -> some View {
        self
            .frame(maxWidth: maxWidth, alignment: .leading)
            .padding(16)
            .frame(maxWidth: .infinity)
    }

    /// Gives a list or form the app's background. Its rows need `listRowBackground(.surface)`.
    func onBench() -> some View {
        scrollContentBackground(.hidden).background(.bench)
    }
}

enum Theme {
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

/// Counts steps with one dot each. If one of them is next, it's orange.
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
