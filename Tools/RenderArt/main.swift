import AppKit
import SwiftUI

@MainActor
func export(_ view: some View, to path: String) throws {
    let renderer = ImageRenderer(content: view)
    renderer.scale = 1
    renderer.isOpaque = true
    guard let image = renderer.cgImage,
          let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
    else { fatalError("Couldn't draw \(path)") }
    try data.write(to: URL(filePath: path))
    print(path)
}

// MARK: App icons

let catalog = "SomeView/Assets.xcassets"

/// Removes the icons that aren't on the list anymore. Xcode would include them in the app.
func removeOldIcons() throws {
    let current = Set(AppIcon.all.map { "\($0.id).appiconset" })
    for folder in try FileManager.default.contentsOfDirectory(atPath: catalog)
    where folder.hasSuffix(".appiconset") && !current.contains(folder) {
        try FileManager.default.removeItem(atPath: "\(catalog)/\(folder)")
        print("Removed \(folder)")
    }
}

@MainActor
func exportIcon(_ icon: AppIcon) throws {
    // The original icon isn't drawn, so its image stays as it is.
    guard let id = icon.component, let palette = icon.palette else { return }
    let name = icon.id
    let folder = "\(catalog)/\(name).appiconset"
    let category = LessonLibrary.lesson(id).category
    try FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)

    var images: [[String: Any]] = []
    for (suffix, luminosity, pigment) in [
        ("", nil, palette.pigment(for: category)),
        ("-dark", "dark", palette.darkPigment(for: category)),
        ("-tinted", "tinted", Pigment.gray)
    ] {
        let file = "\(name)\(suffix).png"
        try export(Specimen(id: id, pigment: pigment).frame(width: 1024, height: 1024), to: "\(folder)/\(file)")
        var image: [String: Any] = ["filename": file, "idiom": "universal", "platform": "ios", "size": "1024x1024"]
        if let luminosity {
            image["appearances"] = [["appearance": "luminosity", "value": luminosity]]
        }
        images.append(image)
    }
    let contents: [String: Any] = ["images": images, "info": ["author": "xcode", "version": 1]]
    let json = try JSONSerialization.data(withJSONObject: contents, options: [.prettyPrinted, .sortedKeys])
    try json.write(to: URL(filePath: "\(folder)/Contents.json"))
}

// MARK: Specimen sheet

/// Every drawing on one page, in catalog order.
struct SpecimenSheet: View {
    private let palette = Palette.standard
    private let lessons = LessonLibrary.all
    private let side = 440.0
    private let gap = 40.0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Point of Contact").font(.system(size: 92, weight: .bold, design: .serif))
                Spacer()
                Text("Some View").font(.system(size: 30, weight: .medium, design: .serif))
            }
            .padding(.bottom, 92)
            VStack(alignment: .leading, spacing: 58) {
                ForEach(Array(stride(from: 0, to: lessons.count, by: 4)), id: \.self) { start in
                    HStack(spacing: gap) {
                        ForEach(start..<min(start + 4, lessons.count), id: \.self) { specimen($0) }
                    }
                }
            }
        }
        .foregroundStyle(palette.accent.light.mix(with: .black, by: 0.6))
        .padding(120)
        .background(palette.bench.light)
        .environment(\.colorScheme, .light)
    }

    private func specimen(_ index: Int) -> some View {
        let lesson = lessons[index]
        return VStack(alignment: .leading, spacing: 20) {
            Specimen(id: lesson.id, pigment: palette.pigment(for: lesson.category))
                .frame(width: side, height: side)
            HStack(alignment: .firstTextBaseline) {
                Text(lesson.name).font(.system(size: 25, weight: .semibold, design: .serif))
                Spacer()
                Text(String(format: "%02d", index + 1)).font(.system(size: 22, design: .monospaced))
                    .opacity(0.6)
            }
        }
        .frame(width: side)
    }
}

try MainActor.assumeIsolated {
    try removeOldIcons()
    for icon in AppIcon.all { try exportIcon(icon) }
    try export(SpecimenSheet(), to: "docs/design/specimens.png")
}
