import SwiftUI

@main
struct TapLabApp: App {
    @State private var progress = ProgressStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(progress)
        }
    }
}
