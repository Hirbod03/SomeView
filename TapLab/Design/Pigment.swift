import SwiftUI

/// The flat colors one specimen is drawn with: a ground, and two tones on it.
struct Pigment {
    var field: Color
    /// Parts at rest.
    var shade: Color
    /// The part in use.
    var tint: Color
    /// Text on the field.
    var ink = Color.white
    /// The point of contact is the same on every field.
    var disc = Color.white
    var dot = Color(hex: 0xFF6A13)
    /// The slices of the color wheel, which borrows from every other pigment.
    var wheel = [0x9FDCD3, 0xD63C22, 0xF7B32B, 0x004750, 0x9FDCD3, 0x2A49D0, 0xF3A3BC, 0x004750].map(Color.init(hex:))
}

extension Pigment {
    static let vermilion = Pigment(field: Color(hex: 0xD63C22), shade: Color(hex: 0xA82913), tint: Color(hex: 0xFFC4B0))
    static let teal = Pigment(field: Color(hex: 0x00656F), shade: Color(hex: 0x004750), tint: Color(hex: 0x9FDCD3))
    static let rose = Pigment(field: Color(hex: 0xF3A3BC), shade: Color(hex: 0xD9708F), tint: Color(hex: 0x7A1F45), ink: Color(hex: 0x5C1232))
    static let cobalt = Pigment(field: Color(hex: 0x2A49D0), shade: Color(hex: 0x1B329C), tint: Color(hex: 0xB4C5FF))
    static let marigold = Pigment(field: Color(hex: 0xF7B32B), shade: Color(hex: 0xD88C0A), tint: Color(hex: 0x6B3208), ink: Color(hex: 0x4F2404))
}

extension LessonCategory {
    var pigment: Pigment {
        switch self {
        case .actions: .vermilion
        case .input: .teal
        case .display: .rose
        case .layout: .cobalt
        case .navigation: .marigold
        }
    }

    /// For the dark version of an app icon.
    var darkPigment: Pigment {
        switch self {
        case .actions: Pigment(field: Color(hex: 0x240D08), shade: Color(hex: 0x5E1D10), tint: Color(hex: 0xF0674C))
        case .input: Pigment(field: Color(hex: 0x071C1F), shade: Color(hex: 0x0F3F45), tint: Color(hex: 0x57BDB1))
        case .display: Pigment(field: Color(hex: 0x260F19), shade: Color(hex: 0x61263B), tint: Color(hex: 0xF3A3BC))
        case .layout: Pigment(field: Color(hex: 0x0B1130), shade: Color(hex: 0x1F2F80), tint: Color(hex: 0x91A8FF))
        case .navigation: Pigment(field: Color(hex: 0x231603), shade: Color(hex: 0x623F07), tint: Color(hex: 0xF7B32B))
        }
    }
}

extension Pigment {
    /// Shades of gray, which iOS colors itself when icons are tinted.
    static let gray = Pigment(field: Color(hex: 0x000000), shade: Color(hex: 0x4D4D4D), tint: Color(hex: 0xA6A6A6),
                              dot: Color(hex: 0x262626),
                              wheel: [0xA6A6A6, 0x4D4D4D, 0x8C8C8C, 0x333333, 0xA6A6A6, 0x4D4D4D, 0x8C8C8C, 0x333333].map(Color.init(hex:)))
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double(hex >> 16 & 0xFF) / 255,
                  green: Double(hex >> 8 & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}
