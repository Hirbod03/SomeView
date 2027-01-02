import SwiftUI

/// A component reduced to flat shapes, with one point of contact.
///
/// The same drawings are used for the tiles in the app and for the app icons,
/// which `Tools/render-art.sh` exports.
struct Specimen: View {
    let id: ComponentID
    let pigment: Pigment

    var body: some View {
        Canvas { context, size in
            // Shapes that leave the square carry on to the edge of a wider frame.
            let side = min(size.width, size.height)
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(pigment.field))
            context.translateBy(x: (size.width - side) / 2, y: (size.height - side) / 2)
            context.scaleBy(x: side / 100, y: side / 100)
            Pen(context: context, pigment: pigment).draw(id)
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Draws on a 100 × 100 square, centered in the frame. Shapes that run off the
/// sides are drawn long enough for a frame about twice as wide.
private struct Pen {
    let context: GraphicsContext
    let pigment: Pigment

    private var field: Color { pigment.field }
    private var shade: Color { pigment.shade }
    private var tint: Color { pigment.tint }

    // MARK: Marks

    private func box(_ x: Double, _ y: Double, _ width: Double, _ height: Double, radius: Double, _ color: Color) {
        let rect = CGRect(x: x, y: y, width: width, height: height)
        context.fill(Path(roundedRect: rect, cornerRadius: radius, style: .continuous), with: .color(color))
    }

    private func capsule(_ x: Double, _ y: Double, _ width: Double, _ height: Double, _ color: Color) {
        let rect = CGRect(x: x, y: y, width: width, height: height)
        context.fill(Path(roundedRect: rect, cornerRadius: min(width, height) / 2, style: .circular), with: .color(color))
    }

    private func circle(_ x: Double, _ y: Double, _ radius: Double, _ color: Color) {
        let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
        context.fill(Path(ellipseIn: rect), with: .color(color))
    }

    private func arc(from start: Double, to end: Double, radius: Double, width: Double, _ color: Color) {
        let path = Path {
            $0.addArc(center: CGPoint(x: 50, y: 50), radius: radius,
                      startAngle: .degrees(start), endAngle: .degrees(end), clockwise: false)
        }
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    /// Where the finger lands. Every drawing has exactly one.
    private func contact(_ x: Double, _ y: Double, _ radius: Double) {
        circle(x, y, radius, pigment.disc)
        circle(x, y, radius * 0.42, pigment.dot)
    }

    // MARK: Drawings

    func draw(_ id: ComponentID) {
        switch id {
        case .button:
            capsule(7, 26, 86, 48, shade)
            capsule(14, 33, 72, 34, tint)
            contact(50, 50, 12)
        case .menu:
            capsule(12, 12, 46, 16, tint)
            box(12, 35, 76, 80, radius: 13, shade)
            box(17, 60, 66, 20, radius: 8, tint)
            capsule(24, 45, 36, 7, field)
            capsule(24, 88, 28, 7, field)
            contact(73, 70, 7.5)
        case .gestures:
            for (radius, color) in [(122.0, shade), (105, field), (88, shade), (71, field), (55, shade), (40, tint), (26, field)] {
                circle(38, 61, radius, color)
            }
            contact(38, 61, 14)
        case .toggle:
            for y in [-7.0, 75] {
                capsule(11, y, 78, 32, shade)
                circle(27, y + 16, 11.5, field)
            }
            capsule(11, 34, 78, 32, tint)
            contact(73, 50, 12.5)
        case .slider:
            for (x, level) in [(21.0, 66.0), (50, 36), (79, 78)] {
                capsule(x - 8, -10, 16, 120, shade)
                if x == 50 {
                    capsule(x - 8, level - 8, 16, 120, tint)
                } else {
                    circle(x, level, 8, tint)
                }
            }
            contact(50, 36, 14)
        case .stepper:
            box(7, 19, 41, 62, radius: 14, shade)
            box(52, 19, 41, 62, radius: 14, tint)
            capsule(15.5, 46.5, 24, 7, field)
            capsule(57.5, 46.5, 30, 7, field)
            capsule(69, 35, 7, 30, field)
            contact(72.5, 50, 8)
        case .picker:
            capsule(24, -6, 52, 12, shade)
            capsule(17, 13, 66, 17, shade)
            capsule(9, 37, 82, 26, tint)
            capsule(17, 70, 66, 17, shade)
            capsule(24, 94, 52, 12, shade)
            contact(22, 50, 9)
        case .datePicker:
            capsule(12, 11, 34, 9, tint)
            for row in 0..<4 {
                for column in 0..<4 where row * 4 + column != 6 {
                    circle(20 + Double(column) * 20, 34 + Double(row) * 20, 7, shade)
                }
            }
            circle(60, 54, 11.5, tint)
            contact(60, 54, 7.5)
        case .textField:
            box(-100, 28, 188, 44, radius: 14, tint)
            capsule(12, 46, 34, 8, field)
            capsule(53, 36, 3.6, 34, pigment.dot)
            contact(54.8, 72, 9)
        case .colorPicker:
            for (index, color) in pigment.wheel.enumerated() {
                let start = Double(index) * 45 - 90
                let wedge = Path {
                    $0.move(to: CGPoint(x: 50, y: 50))
                    $0.addArc(center: CGPoint(x: 50, y: 50), radius: 41,
                              startAngle: .degrees(start), endAngle: .degrees(start + 45), clockwise: false)
                }
                context.fill(wedge, with: .color(color))
            }
            circle(50, 50, 19, field)
            contact(50, 50, 13)
        case .text:
            circle(49, 50, 32, tint)
            box(68, 18, 14, 64, radius: 0, tint)
            contact(49, 50, 16)
        case .symbol:
            circle(22, 100, 40, shade)
            circle(72, 108, 46, tint)
            contact(68, 32, 14)
        case .photo:
            box(9, 17, 82, 66, radius: 14, shade)
            circle(34, 62, 15, tint)
            capsule(15, 58, 70, 19, tint)
            contact(66, 38, 11)
        case .progress:
            arc(from: 0, to: 360, radius: 32, width: 15, shade)
            arc(from: -90, to: 150, radius: 32, width: 15, tint)
            contact(50 + 32 * cos(150 * .pi / 180), 50 + 32 * sin(150 * .pi / 180), 11)
        case .stacks:
            box(10, 10, 52, 52, radius: 13, shade)
            box(24, 24, 52, 52, radius: 13, field)
            box(27, 27, 46, 46, radius: 11, shade)
            box(38, 38, 52, 52, radius: 13, tint)
            contact(64, 64, 12)
        case .scroll:
            box(10, -24, 66, 42, radius: 12, shade)
            box(10, 25, 66, 50, radius: 12, tint)
            box(10, 82, 66, 42, radius: 12, shade)
            capsule(85, 34, 6, 32, tint)
            contact(43, 50, 11)
        case .grid:
            for row in 0..<3 {
                for column in 0..<3 {
                    let isTouched = row == 1 && column == 1
                    box(9 + Double(column) * 29, 9 + Double(row) * 29, 24, 24, radius: 7, isTouched ? tint : shade)
                }
            }
            contact(50, 50, 8.5)
        case .list:
            for (row, width) in [58.0, 170, 48, 64].enumerated() {
                let y = 17 + Double(row) * 22
                let isTouched = row == 1
                if isTouched { capsule(6, y - 11, 195, 22, tint) }
                circle(17, y, isTouched ? 0 : 6.5, shade)
                capsule(31, y - 4.5, width, 9, isTouched ? field : shade)
            }
            contact(17, 39, 7.5)
        case .navigation:
            box(8, 14, 190, 72, radius: 14, shade)
            box(27, 14, 190, 72, radius: 14, field)
            box(30, 14, 190, 72, radius: 14, shade)
            box(49, 14, 190, 72, radius: 14, field)
            box(52, 14, 190, 72, radius: 14, tint)
            contact(52, 50, 10)
        case .tabs:
            box(8, -20, 84, 74, radius: 14, shade)
            capsule(8, 62, 84, 26, tint)
            for x in [41.0, 60, 79] { circle(x, 75, 5, field) }
            contact(21, 75, 9)
        case .search:
            context.stroke(Path { $0.move(to: CGPoint(x: 62, y: 62)); $0.addLine(to: CGPoint(x: 84, y: 84)) },
                           with: .color(shade), style: StrokeStyle(lineWidth: 14, lineCap: .round))
            circle(44, 44, 32, tint)
            circle(44, 44, 21, field)
            contact(44, 44, 12)
        case .sheet:
            box(14, 12, 72, 100, radius: 14, shade)
            box(5, 42, 90, 100, radius: 18, tint)
            capsule(39, 48, 22, 4, field)
            contact(50, 72, 11)
        case .alert:
            box(13, 16, 74, 68, radius: 17, tint)
            capsule(29, 28, 42, 7, field)
            capsule(35, 41, 30, 5, shade)
            capsule(19, 55, 29, 21, shade)
            capsule(52, 55, 29, 21, field)
            contact(66.5, 65.5, 7.5)
        }
    }
}

#Preview {
    LazyVGrid(columns: Array(repeating: GridItem(), count: 4)) {
        ForEach(ComponentID.allCases) { id in
            Specimen(id: id, pigment: Palette.standard.pigment(for: LessonLibrary.lesson(id).category))
                .aspectRatio(1, contentMode: .fit)
                .clipShape(.rect(cornerRadius: 16))
        }
    }
    .padding()
}
