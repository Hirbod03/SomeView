import SwiftUI

/// Loads something slow with and without `await`, while the learner taps a heart.
///
/// Nothing really blocks here. The frozen version only keeps the taps back until it's done,
/// as iOS would, so that the rest of the page still works.
struct WaitingFigure: View {
    private static let frames = 12

    @State private var waits = false
    /// How many frames of the work are over. Nil when nothing is loading.
    @State private var frame: Int?
    @State private var drinks = 0
    @State private var likes = 0
    /// Taps during the freeze. iOS delivers them afterward.
    @State private var lateTaps = 0
    @State private var hadLateTaps = false
    @State private var load: Task<Void, Never>?

    private var isLoading: Bool { frame != nil }
    private var isFrozen: Bool { isLoading && !waits }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingPicker(title: "How the code gets the drinks", selection: $waits, options: [
                ("Without await", false), ("With await", true)
            ])

            VStack(spacing: 14) {
                HStack {
                    Text(drinks == 0 ? "No drinks yet" : "\(drinks) drinks")
                    Spacer()
                    if isLoading && waits { ProgressView() }
                }
                .frame(minHeight: 24)
                Button(action: like) {
                    Label("\(likes)", systemImage: likes > 0 ? "heart.fill" : "heart")
                        .font(.title2.monospacedDigit())
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("Like")
                .accessibilityValue("\(likes)")
            }
            .padding(12)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isFrozen ? Color.orange : Color(.separator), lineWidth: isFrozen ? 2 : 1)
            }

            timeline

            Button("Load the drinks", action: start)
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(isLoading)

            Caption(explanation)
                .frame(minHeight: 66, alignment: .top)
        }
        .onChange(of: waits, reset)
        // Otherwise it would still say that it's loading when someone comes back.
        .onDisappear(perform: reset)
    }

    /// One mark for each time the screen was due to be drawn again.
    private var timeline: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Frames while it loads")
                .font(.footnote)
                .foregroundStyle(.secondary)
            HStack(spacing: 4) {
                ForEach(0..<Self.frames, id: \.self) { index in
                    let isOver = index < frame ?? (drinks > 0 ? Self.frames : 0)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(isOver && waits ? Color.accentColor : .clear)
                        .overlay {
                            RoundedRectangle(cornerRadius: 3)
                                .strokeBorder(isOver && !waits ? Color.orange : Color(.separator),
                                              style: StrokeStyle(lineWidth: 1.5, dash: isOver && !waits ? [3] : []))
                        }
                        .frame(height: 18)
                }
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Frames while it loads")
        .accessibilityValue(!isLoading && drinks == 0 ? "None yet" : waits ? "All drawn" : "All missed")
    }

    private var explanation: String {
        if isLoading {
            return waits ? "The function is paused at await. Tap the heart: the app has time for you."
                : "The app is stuck on one line. Tap the heart: nothing happens."
        }
        if drinks == 0 { return "Nothing has been loaded yet." }
        if waits { return "Every frame was drawn, and every tap counted right away." }
        return hadLateTaps
            ? "No frame was drawn while it loaded. Your taps only counted once it was over."
            : "No frame was drawn while it loaded, so the app looked broken."
    }

    private func like() {
        if isFrozen { lateTaps += 1 } else { likes += 1 }
    }

    private func start() {
        drinks = 0
        hadLateTaps = false
        frame = 0
        load = Task {
            for index in 1...Self.frames {
                try? await Task.sleep(for: .milliseconds(250))
                // Left or started over in the meantime.
                if Task.isCancelled { return }
                frame = index
            }
            hadLateTaps = lateTaps > 0
            likes += lateTaps
            lateTaps = 0
            drinks = 3
            frame = nil
            AccessibilityNotification.Announcement("Loaded 3 drinks").post()
        }
    }

    private func reset() {
        load?.cancel()
        frame = nil
        drinks = 0
        likes = 0
        lateTaps = 0
        hadLateTaps = false
    }
}
