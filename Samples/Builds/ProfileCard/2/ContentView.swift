import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "map.circle.fill")
                .font(.largeTitle)
                .foregroundStyle(.tint)
            Text("Sam Lee")
                .font(.title)
                .bold()
            Text("Plans the trips")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    ContentView()
}
