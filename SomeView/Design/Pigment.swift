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
    var dot = Color.clear
    /// The slices of the color wheel, which borrows from every other pigment.
    var wheel: [Color] = []
}

extension Pigment {
    /// The palette adds the dot and the wheel, which its pigments share.
    init(_ field: UInt32, shade: UInt32, tint: UInt32, ink: UInt32 = 0xFFFFFF) {
        self.init(field: Color(hex: field), shade: Color(hex: shade), tint: Color(hex: tint), ink: Color(hex: ink))
    }
}

extension LessonCategory {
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
