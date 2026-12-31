import Foundation

/// An icon people can choose for the Home Screen: a component's drawing in the colors of a scheme.
///
/// To offer another drawing, add it to `components` and run `Tools/render-art.sh`, which exports its images.
struct AppIcon: Identifiable, Hashable {
    /// The drawing it uses. The original icon came before the drawings and has none.
    let component: ComponentID?
    /// The scheme it's drawn in. The original icon has its own colors.
    let palette: Palette?

    static let components: [ComponentID] = [.toggle, .gestures, .text, .stacks, .tabs, .colorPicker, .slider, .grid]
    /// The icon the app comes with.
    static let standard = AppIcon(component: .toggle, palette: .standard)
    static let original = AppIcon(component: nil, palette: nil)
    static let all = Palette.all.flatMap(drawings) + [original]

    /// Every drawing in one scheme.
    static func drawings(in palette: Palette) -> [AppIcon] {
        components.map { AppIcon(component: $0, palette: palette) }
    }

    /// Its name in the asset catalog. Nil is the icon the app comes with.
    var assetName: String? {
        guard let component, let palette else { return "AppIcon-original" }
        return self == .standard ? nil : "AppIcon-\(palette.id)-\(component.rawValue)"
    }

    var id: String { assetName ?? "AppIcon" }

    var name: String {
        component.map { LessonLibrary.lesson($0).name } ?? "Original"
    }

    /// The same drawing in another scheme. The original icon stays as it is.
    func recolored(for palette: Palette) -> AppIcon {
        component == nil ? self : AppIcon(component: component, palette: palette)
    }
}

extension AppIcon {
    init(assetName: String?) {
        self = Self.all.first { $0.assetName == assetName } ?? .standard
    }
}
