import SwiftUI

@main
struct SomeViewApp: App {
    @State private var progress = ProgressStore()
    @AppStorage(Appearance.key) private var appearance = Appearance.system

    init() { Reminders.shared.start() }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(progress)
                .preferredColorScheme(appearance.colorScheme)
        }
    }
}
