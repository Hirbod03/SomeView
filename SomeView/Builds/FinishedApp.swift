import SwiftUI

/// A picture of the app, and a button that opens it. The app needs a screen of its own,
/// because it scrolls and may have a navigation stack.
struct FinishedApp<Picture: View, Content: View>: View {
    private static var size: CGSize { CGSize(width: 390, height: 600) }
    private static var scale: CGFloat { 0.6 }

    let title: String
    @ViewBuilder let picture: Picture
    @ViewBuilder let app: Content
    @State private var isOpen = false

    var body: some View {
        VStack(spacing: 16) {
            // The real views, only smaller and out of reach.
            picture
                .contentMargins(.horizontal, 20, for: .scrollContent)
                .contentMargins(.top, 20, for: .scrollContent)
                .frame(width: Self.size.width, height: Self.size.height)
                .dynamicTypeSize(.large)
                .clipShape(.rect(cornerRadius: 44))
                .overlay {
                    RoundedRectangle(cornerRadius: 44).strokeBorder(Color(.separator), lineWidth: 2)
                }
                .scaleEffect(Self.scale)
                .frame(width: Self.size.width * Self.scale, height: Self.size.height * Self.scale)
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            Button("Open the app") { isOpen = true }
                .buttonStyle(.bordered)
                .buttonBorderShape(.roundedRectangle)
                .controlSize(.large)
        }
        .frame(maxWidth: .infinity)
        .card()
        .sheet(isPresented: $isOpen) {
            VStack(spacing: 0) {
                bar
                app
            }
            // New projects are blue, whatever color scheme this app has.
            .tint(.blue)
        }
    }

    /// Outside the finished app, which has no way to close itself.
    private var bar: some View {
        HStack {
            Text(title).font(.headline)
            Spacer()
            Button("Close") { isOpen = false }
                .frame(minHeight: 44)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 6)
        // Like the system's own bars, it leaves the room to the content.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .background(.surface)
        .overlay(alignment: .bottom) { Divider() }
    }
}
