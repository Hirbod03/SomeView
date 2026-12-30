import Foundation

/// The icons people can choose for the Home Screen. Each one pictures a component.
///
/// To add one, add a case here and run `Tools/render-art.sh`, which exports its images.
enum AppIcon: String, CaseIterable, Identifiable {
    case toggle, gestures, text, stacks, tabs, colorPicker, slider, grid
    case original

    var id: String { rawValue }

    /// Its name in the asset catalog. Nil is the icon the app comes with.
    var assetName: String? {
        self == .toggle ? nil : "AppIcon-\(rawValue)"
    }

    /// The drawing it uses. The original icon came before the drawings.
    var component: ComponentID? {
        ComponentID(rawValue: rawValue)
    }

    var name: String {
        switch self {
        case .toggle: "Toggle"
        case .gestures: "Gestures"
        case .text: "Text"
        case .stacks: "Stacks"
        case .tabs: "TabView"
        case .colorPicker: "ColorPicker"
        case .slider: "Slider"
        case .grid: "LazyVGrid"
        case .original: "Original"
        }
    }

    init(assetName: String?) {
        self = Self.allCases.first { $0.assetName == assetName } ?? .toggle
    }
}
