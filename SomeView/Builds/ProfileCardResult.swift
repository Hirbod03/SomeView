import SwiftUI

/// The same views as in the build's last step, with a stand-in for Xcode's console.
struct ProfileCardResult: View {
    @State private var printed: [String] = []

    var body: some View {
        VStack(spacing: 16) {
            ProfileCard(name: "Sam Lee", role: "Plans the trips", symbol: "map.circle.fill") { show($0) }
            ProfileCard(name: "Mia Ortiz", role: "Takes the photos", symbol: "camera.circle.fill") { show($0) }
            console
        }
        .card()
    }

    private func show(_ line: String) {
        printed = (printed + [line]).suffix(3)
        AccessibilityNotification.Announcement(line).post()
    }

    private var console: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Xcode's console")
                .font(.caption)
                .foregroundStyle(.secondary)
            if printed.isEmpty {
                Caption("Tap a button. What it prints appears here.")
            } else {
                Text(printed.joined(separator: "\n"))
                    .font(.footnote.monospaced())
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.inset, in: .rect(cornerRadius: 12))
    }
}

/// Blue where the sample has the accent color, because that's what a new project comes with.
private struct ProfileCard: View {
    let name: String
    let role: String
    let symbol: String
    /// Takes the place of Swift's own, because a phone has no console to look at.
    let print: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                Image(systemName: symbol)
                    .font(.largeTitle)
                    .foregroundStyle(.blue)
                    .accessibilityHidden(true)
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
            .foregroundStyle(.blue)
        }
        .padding()
        .background(.teal.opacity(0.2), in: .rect(cornerRadius: 20))
    }
}

#Preview {
    ProfileCardResult()
}
