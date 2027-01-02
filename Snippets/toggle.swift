import SwiftUI

struct Snippet: View {
    @State private var isMuted = false

    var body: some View {
        Toggle("Sound", isOn: $isMuted)
    }
}
