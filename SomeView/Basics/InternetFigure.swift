import SwiftUI

/// A pretend server with good and bad days, and the screen that has to cope with them.
struct InternetFigure: View {
    private enum Server { case fine, missing, offline }
    private enum Phase { case idle, loading, loaded, failed }

    @State private var server = Server.fine
    @State private var phase = Phase.idle
    @State private var load: Task<Void, Never>?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingPicker(title: "What happens", selection: $server, options: [
                ("It answers", .fine), ("404", .missing), ("Offline", .offline)
            ])

            screen
                .frame(maxWidth: .infinity, minHeight: 130)
                .padding(12)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(phase == .failed ? Color.orange : Color.accentColor, lineWidth: 2)
                }

            VStack(alignment: .leading, spacing: 0) {
                line("state = .loading", isActive: phase == .loading)
                line("do {")
                line("    let drinks = try await load()", isActive: phase == .loading)
                line("    state = .loaded(drinks)", isActive: phase == .loaded)
                line("} catch {")
                line("    state = .failed", isActive: phase == .failed)
                line("}")
            }
            .padding(8)
            .background(.inset, in: .rect(cornerRadius: 12))

            Caption(explanation)
                .frame(minHeight: 66, alignment: .top)
        }
        .onChange(of: server) {
            load?.cancel()
            phase = .idle
        }
        .onDisappear {
            load?.cancel()
            // Otherwise it would still be loading when someone comes back.
            if phase == .loading { phase = .idle }
        }
    }

    @ViewBuilder private var screen: some View {
        switch phase {
        case .idle:
            Button("Load the menu", action: start)
                .buttonStyle(.bordered)
                .controlSize(.large)
        case .loading:
            ProgressView("Loading the menu…")
        case .loaded:
            VStack(spacing: 10) {
                LabeledContent("Latte", value: "4.50")
                Divider()
                LabeledContent("Espresso", value: "3.00")
                Divider()
                LabeledContent("Green tea", value: "3.50")
            }
        case .failed:
            VStack(spacing: 10) {
                Label("The menu couldn't be loaded", systemImage: "wifi.exclamationmark")
                    .font(.callout.bold())
                Button("Try again", action: start)
                    .buttonStyle(.bordered)
                    .controlSize(.large)
            }
        }
    }

    private var explanation: String {
        switch (phase, server) {
        case (.idle, _): "The app hasn't asked for anything yet."
        case (.loading, _): "The app has asked and is waiting. Show that, or people think it's broken."
        case (.loaded, _): "The status was 200, which means it went well, and the JSON fit the type."
        case (.failed, .missing): "There was an answer, but not a menu. load() looked at the status and threw an error itself."
        case (.failed, _): "There was no answer at all, so URLSession threw an error. Choose “It answers” to get the connection back."
        }
    }

    private func start() {
        phase = .loading
        load = Task {
            try? await Task.sleep(for: .seconds(1.5))
            if Task.isCancelled { return }
            phase = server == .fine ? .loaded : .failed
            AccessibilityNotification.Announcement(phase == .loaded ? "Loaded the menu" : "The menu couldn't be loaded").post()
        }
    }

    private func line(_ code: String, isActive: Bool = false) -> some View {
        Text(code)
            .font(.footnote.monospaced())
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isActive ? Color.accentColor.opacity(0.25) : .clear, in: .rect(cornerRadius: 6))
            .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
