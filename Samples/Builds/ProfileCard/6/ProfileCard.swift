import SwiftUI

struct ProfileCard: View {
    let name: String
    let role: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                Image(systemName: symbol)
                    .font(.largeTitle)
                    .foregroundStyle(.tint)
                VStack(alignment: .leading) {
                    Text(name)
                        .font(.title)
                        .bold()
                    Text(role)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            Button("Say hi") {
                print("Hi, \(name)")
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .background(.teal.opacity(0.2), in: .rect(cornerRadius: 20))
    }
}

#Preview {
    ProfileCard(name: "Sam Lee", role: "Plans the trips", symbol: "map.circle.fill")
}
