import SwiftUI

@main
struct SomeViewApp: App {
    @State private var progress = ProgressStore()
    @AppStorage(Appearance.key) private var appearance = Appearance.system

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(progress)
                .preferredColorScheme(appearance.colorScheme)
        }
    }
}
