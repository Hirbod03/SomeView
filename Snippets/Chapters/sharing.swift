import SwiftUI

struct PhotoEditor: View {
    // Owns the value
    @State private var brightness = 40.0

    var body: some View {
        // Reads it
        BrightnessLabel(brightness: brightness)
        // Reads and changes it
        BrightnessSlider(brightness: $brightness)
    }
}

struct BrightnessSlider: View {
    @Binding var brightness: Double

    var body: some View {
        Slider(value: $brightness, in: 0...100)
    }
}

struct BrightnessLabel: View {
    let brightness: Double

    var body: some View {
        Text("\(brightness)")
    }
}
