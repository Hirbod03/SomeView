import SwiftUI

/// What it takes to get an app to different people.
struct ReleaseFigure: View {
    private enum Audience { case me, testers, everyone }
    private struct Need: Identifiable {
        let symbol: String
        let title: String
        let detail: String
        var id: String { title }
    }

    @State private var audience = Audience.me

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingPicker(title: "Who gets the app", selection: $audience, options: [
                ("Me", .me), ("Testers", .testers), ("Everyone", .everyone)
            ])
            VStack(alignment: .leading, spacing: 14) {
                ForEach(needs) { need in
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(need.title).font(.subheadline.bold())
                            Text(need.detail)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: need.symbol)
                            .foregroundStyle(.tint)
                            .accessibilityHidden(true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 300, alignment: .topLeading)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.accentColor, lineWidth: 2)
            }
        }
    }

    private var needs: [Need] {
        switch audience {
        case .me:
            [Need(symbol: "person.crop.circle", title: "An Apple Account", detail: "The one you already have. It's free."),
             Need(symbol: "signature", title: "Your team", detail: "Chosen once in Xcode, under Signing & Capabilities."),
             Need(symbol: "switch.2", title: "Developer Mode", detail: "Turned on in your iPhone's settings. You may have to trust yourself as a developer there too."),
             Need(symbol: "play", title: "Run", detail: "With a free account, the app works for 7 days each time.")]
        case .testers:
            [Need(symbol: "creditcard", title: "Apple Developer Program", detail: "99 US dollars a year, or about as much in your currency."),
             Need(symbol: "archivebox", title: "Archive and upload", detail: "In Xcode's Product menu. It sends the app to App Store Connect."),
             Need(symbol: "checkmark.seal", title: "A short review", detail: "Before the first version goes to people outside your team."),
             Need(symbol: "paperplane", title: "TestFlight", detail: "An app where up to 10,000 people can try it and send feedback. Each version works for 90 days.")]
        case .everyone:
            [Need(symbol: "creditcard", title: "Apple Developer Program", detail: "The same membership as for testers."),
             Need(symbol: "photo.on.rectangle", title: "A page in the App Store", detail: "A name, a description, screenshots and a price, which can be zero."),
             Need(symbol: "hand.raised", title: "Privacy details", detail: "Which data your app collects, and what for."),
             Need(symbol: "checkmark.seal", title: "App Review", detail: "Apple checks every version before people get it.")]
        }
    }
}
