import SwiftUI

/// A color scheme for the whole app.
struct Palette: Identifiable, Hashable {
    /// Saved when someone chooses the scheme, so it has to stay the same.
    let id: String
    let name: String
    /// The point of contact. It marks what comes next.
    let dot: Color
    /// Behind everything.
    let bench: Shade
    /// Cards on the bench.
    let surface: Shade
    /// Areas within a card.
    let inset: Shade
    /// Buttons, links and whatever is selected.
    let accent: Shade
    /// The color of each lesson group.
    let pigments: Pigments
    /// The same for the dark versions of the app icons: a field that's nearly black,
    /// with the group's own color as the tint.
    let darkPigments: Pigments

    static func == (a: Palette, b: Palette) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension Palette {
    /// A color for light mode and one for dark mode.
    struct Shade {
        let light: Color
        let dark: Color

        init(_ light: UInt32, _ dark: UInt32) {
            self.light = Color(hex: light)
            self.dark = Color(hex: dark)
        }
    }

    struct Pigments {
        let actions, input, display, layout, navigation: Pigment

        subscript(category: LessonCategory) -> Pigment {
            switch category {
            case .actions: actions
            case .input: input
            case .display: display
            case .layout: layout
            case .navigation: navigation
            }
        }
    }

    /// The colors to draw a lesson group with.
    func pigment(for category: LessonCategory) -> Pigment { complete(pigments[category]) }

    /// The colors to draw the dark version of an app icon with.
    func darkPigment(for category: LessonCategory) -> Pigment { complete(darkPigments[category]) }

    /// Adds what every pigment in the scheme shares.
    private func complete(_ pigment: Pigment) -> Pigment {
        var pigment = pigment
        pigment.dot = dot
        pigment.wheel = [pigments.input.tint, pigments.actions.field, pigments.navigation.field, pigments.input.shade,
                         pigments.input.tint, pigments.layout.field, pigments.display.field, pigments.input.shade]
        return pigment
    }
}

// MARK: The schemes

extension Palette {
    static let all = [iris, fern, carbon, berry, enamel]
    /// What the app starts with. The AccentColor asset has to match its accent.
    static let standard = iris

    static let iris = Palette(
        id: "iris", name: "Iris", dot: Color(hex: 0xFF4B33),
        bench: Shade(0xECEBF4, 0x0E0C18), surface: Shade(0xFFFFFF, 0x1B1830),
        inset: Shade(0xF2F1F9, 0x2A2645), accent: Shade(0x4B32C3, 0xA99BFF),
        pigments: Pigments(
            actions: Pigment(0xC4246B, shade: 0x941548, tint: 0xFFC0D6),
            input: Pigment(0x4B32C3, shade: 0x33209A, tint: 0xCBBFFF),
            display: Pigment(0xA9D3F5, shade: 0x6FAEDD, tint: 0x17396B, ink: 0x102C55),
            layout: Pigment(0x0E5A4A, shade: 0x073F33, tint: 0x9FE0C6),
            navigation: Pigment(0xF4D03F, shade: 0xD3AB12, tint: 0x4D3B00, ink: 0x3B2D00)),
        darkPigments: Pigments(
            actions: Pigment(0x260C15, shade: 0x681438, tint: 0xED5790),
            input: Pigment(0x130E2E, shade: 0x382489, tint: 0xA08EFF),
            display: Pigment(0x0B1A25, shade: 0x174667, tint: 0x8AC5F3),
            layout: Pigment(0x0A1C17, shade: 0x124739, tint: 0x4BBF9F),
            navigation: Pigment(0x1F1905, shade: 0x594908, tint: 0xE5C132)))

    static let fern = Palette(
        id: "fern", name: "Fern", dot: Color(hex: 0xF0337F),
        bench: Shade(0xEBEFE8, 0x0C120D), surface: Shade(0xFFFFFF, 0x182119),
        inset: Shade(0xF1F4EE, 0x253127), accent: Shade(0x1F6140, 0x6FCB93),
        pigments: Pigments(
            actions: Pigment(0x6B2350, shade: 0x4B1437, tint: 0xF0B8DA),
            input: Pigment(0x1F6140, shade: 0x124429, tint: 0xB5E0B0),
            display: Pigment(0xC8B8F0, shade: 0x9F8AD8, tint: 0x3B2673, ink: 0x2C1A5C),
            layout: Pigment(0x1F5FA8, shade: 0x134480, tint: 0xB5D8F7),
            navigation: Pigment(0xC9DB4A, shade: 0xA3B729, tint: 0x35430A, ink: 0x2A3606)),
        darkPigments: Pigments(
            actions: Pigment(0x220E1B, shade: 0x5C2148, tint: 0xD96BB2),
            input: Pigment(0x0C1C12, shade: 0x17482D, tint: 0x60C289),
            display: Pigment(0x1B132A, shade: 0x4A3470, tint: 0xC8AFF4),
            layout: Pigment(0x061529, shade: 0x113D70, tint: 0x599DF3),
            navigation: Pigment(0x191B07, shade: 0x484F15, tint: 0xBFD046)))

    static let carbon = Palette(
        id: "carbon", name: "Carbon", dot: Color(hex: 0xFF5A1F),
        bench: Shade(0xEDEDEE, 0x0C0C0D), surface: Shade(0xFFFFFF, 0x1C1C1E),
        inset: Shade(0xF3F3F4, 0x2C2C2E), accent: Shade(0x1C1C1E, 0xE6E6E8),
        pigments: Pigments(
            actions: Pigment(0x5E5E64, shade: 0x434348, tint: 0xE3E3E6),
            input: Pigment(0x1F1F22, shade: 0x3D3D42, tint: 0xD9D9DC),
            display: Pigment(0xD4D4D8, shade: 0xAFAFB6, tint: 0x2B2B2F, ink: 0x1C1C1E),
            layout: Pigment(0x44505F, shade: 0x2F3946, tint: 0xCBD5E1),
            navigation: Pigment(0xC9C4BC, shade: 0xA59F95, tint: 0x35312B, ink: 0x26231E)),
        darkPigments: Pigments(
            actions: Pigment(0x151517, shade: 0x3C3C41, tint: 0x7E7E85),
            input: Pigment(0x0B0B0C, shade: 0x2E2E32, tint: 0x9E9EA4),
            display: Pigment(0x1F1F22, shade: 0x4C4C52, tint: 0xC2C2C8),
            layout: Pigment(0x10161E, shade: 0x2A3849, tint: 0x7A93AF),
            navigation: Pigment(0x1B1711, shade: 0x474031, tint: 0xBDAF97)))

    static let berry = Palette(
        id: "berry", name: "Berry", dot: Color(hex: 0xFF6A13),
        bench: Shade(0xF3ECEE, 0x150B0F), surface: Shade(0xFFFFFF, 0x24161B),
        inset: Shade(0xF7F2F3, 0x372329), accent: Shade(0x8C1D46, 0xF58DB0),
        pigments: Pigments(
            actions: Pigment(0x23366F, shade: 0x162450, tint: 0xB9C8F5),
            input: Pigment(0x8C1D46, shade: 0x65102F, tint: 0xFFBFD0),
            display: Pigment(0xFFC08A, shade: 0xEE9A55, tint: 0x6E2C0B, ink: 0x552006),
            layout: Pigment(0x5C6322, shade: 0x424812, tint: 0xDDE2A0),
            navigation: Pigment(0xB4D4E4, shade: 0x7FB0C9, tint: 0x1C4256, ink: 0x123040)),
        darkPigments: Pigments(
            actions: Pigment(0x0B1228, shade: 0x213573, tint: 0x7093F1),
            input: Pigment(0x260C14, shade: 0x671734, tint: 0xE95685),
            display: Pigment(0x251508, shade: 0x6B3E10, tint: 0xF4AC6E),
            layout: Pigment(0x181A09, shade: 0x3F4412, tint: 0xA1AA45),
            navigation: Pigment(0x0B1B21, shade: 0x204555, tint: 0x96C6DD)))

    static let enamel = Palette(
        id: "enamel", name: "Enamel", dot: Color(hex: 0xFF6A13),
        bench: Shade(0xE9EEEE, 0x0B1315), surface: Shade(0xFFFFFF, 0x172225),
        inset: Shade(0xEFF3F3, 0x223034), accent: Shade(0x006B75, 0x40C7CC),
        pigments: Pigments(
            actions: Pigment(0xD63C22, shade: 0xA82913, tint: 0xFFC4B0),
            input: Pigment(0x00656F, shade: 0x004750, tint: 0x9FDCD3),
            display: Pigment(0xF3A3BC, shade: 0xD9708F, tint: 0x7A1F45, ink: 0x5C1232),
            layout: Pigment(0x2A49D0, shade: 0x1B329C, tint: 0xB4C5FF),
            navigation: Pigment(0xF7B32B, shade: 0xD88C0A, tint: 0x6B3208, ink: 0x4F2404)),
        darkPigments: Pigments(
            actions: Pigment(0x240D08, shade: 0x5E1D10, tint: 0xF0674C),
            input: Pigment(0x071C1F, shade: 0x0F3F45, tint: 0x57BDB1),
            display: Pigment(0x260F19, shade: 0x61263B, tint: 0xF3A3BC),
            layout: Pigment(0x0B1130, shade: 0x1F2F80, tint: 0x91A8FF),
            navigation: Pigment(0x231603, shade: 0x623F07, tint: 0xF7B32B)))
}
