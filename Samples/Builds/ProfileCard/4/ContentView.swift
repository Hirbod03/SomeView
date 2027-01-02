import SwiftUI

struct ContentView: View {
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "map.circle.fill")
                .font(.largeTitle)
                .foregroundStyle(.tint)
            VStack(alignment: .leading) {
                Text("Sam Lee")
                    .font(.title)
                    .bold()
                Text("Plans the trips")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(.teal.opacity(0.2), in: .rect(cornerRadius: 20))
        .padding()
    }
}

#Preview {
    ContentView()
}
