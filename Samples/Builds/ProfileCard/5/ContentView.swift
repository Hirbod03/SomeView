import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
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
            Button("Say hi") {
                print("Hi, Sam Lee")
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .background(.teal.opacity(0.2), in: .rect(cornerRadius: 20))
        .padding()
    }
}

#Preview {
    ContentView()
}
