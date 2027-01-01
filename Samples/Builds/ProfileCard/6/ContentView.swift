import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProfileCard(name: "Sam Lee", role: "Plans the trips", symbol: "map.circle.fill")
            ProfileCard(name: "Mia Ortiz", role: "Takes the photos", symbol: "camera.circle.fill")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
