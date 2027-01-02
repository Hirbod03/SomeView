import SwiftUI
import UIKit
import UniformTypeIdentifiers

enum Appearance: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"

    static let key = "appearance"

    var id: String { rawValue }

    /// Nil follows the device.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

struct SettingsView: View {
    @Environment(ProgressStore.self) private var progress
    @AppStorage(Appearance.key) private var appearance = Appearance.system
    @AppStorage(CodeBlock.wrapKey) private var wrapsCode = false
    @State private var isConfirmingReset = false

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown"
    }

    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Appearance", selection: $appearance) {
                    ForEach(Appearance.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                NavigationLink {
                    PaletteView()
                } label: {
                    HStack(spacing: 14) {
                        PaletteSwatch(palette: Theme.shared.palette)
                        LabeledContent("Color scheme", value: Theme.shared.palette.name)
                    }
                }
                if UIApplication.shared.supportsAlternateIcons {
                    NavigationLink {
                        AppIconView()
                    } label: {
                        HStack(spacing: 14) {
                            AppIconImage(icon: HomeScreenIcon.shared.current, size: 44)
                            LabeledContent("App icon", value: HomeScreenIcon.shared.current.name)
                        }
                    }
                }
            }
            .listRowBackground(Color.surface)
            Section {
                Toggle("Wrap long lines of code", isOn: $wrapsCode)
            } footer: {
                Text("When this is off, swipe sideways to read the rest of a line.")
            }
            .listRowBackground(Color.surface)
            ReminderSection()
            BackupSection()
            Section {
                Button("Reset Progress", role: .destructive) { isConfirmingReset = true }
            } footer: {
                Text("Your saved lessons are kept.")
            }
            .listRowBackground(Color.surface)
            Section("About") {
                LabeledContent("Version", value: "\(version) (beta)")
            }
            .listRowBackground(Color.surface)
        }
        .onBench()
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset all progress?", isPresented: $isConfirmingReset) {
            Button("Reset", role: .destructive) { progress.reset() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Your finished chapters, challenges, answers, discoveries and practice results will be cleared.")
        }
    }
}

/// Saves progress to a file, and adds a file's progress to what's here.
private struct BackupSection: View {
    @Environment(ProgressStore.self) private var progress
    @State private var isChoosingFile = false
    @State private var outcome: Outcome?

    private enum Outcome {
        case restored, notABackup, tooNew, unreadable

        var title: String {
            self == .restored ? "Progress restored" : "Couldn't restore"
        }

        var message: String {
            switch self {
            case .restored: "The backup has been added to your progress here."
            case .notABackup: "This file isn't a SomeView backup, or it's damaged. Your progress hasn't changed."
            case .tooNew: "This backup is from a newer version of SomeView. Update the app, then try again."
            case .unreadable: "The file couldn't be opened. Your progress hasn't changed."
            }
        }
    }

    var body: some View {
        Section {
            ShareLink("Back up progress", item: BackupFile(progress: progress),
                      preview: SharePreview("SomeView progress"))
            Button("Restore from a backup", systemImage: "arrow.counterclockwise") { isChoosingFile = true }
        } header: {
            Text("Backup")
        } footer: {
            Text("Deleting the app deletes your progress too. A backup is a file you can save or send to another device. Restoring one adds to your progress and never removes any.")
        }
        .listRowBackground(Color.surface)
        .fileImporter(isPresented: $isChoosingFile, allowedContentTypes: [.json]) { result in
            outcome = restore(from: result)
        }
        .alert(outcome?.title ?? "", isPresented: Binding { outcome != nil } set: { if !$0 { outcome = nil } },
               presenting: outcome) { _ in
            Button("OK") { }
        } message: { outcome in
            Text(outcome.message)
        }
    }

    private func restore(from result: Result<URL, Error>) -> Outcome {
        guard let url = try? result.get() else { return .unreadable }
        // A file from outside the app can only be read between these two calls.
        let hasAccess = url.startAccessingSecurityScopedResource()
        defer { if hasAccess { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else { return .unreadable }
        do {
            try progress.restore(from: data)
            return .restored
        } catch BackupError.tooNew {
            return .tooNew
        } catch {
            return .notABackup
        }
    }
}

/// The file that the share sheet saves or sends. It's only written once someone picks
/// where it goes.
private struct BackupFile: Transferable {
    let progress: ProgressStore

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .json) { file in
            try await MainActor.run { try file.progress.backup() }
        }
        .suggestedFileName { _ in
            "SomeView progress \(Date.now.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())).json"
        }
    }
}

/// The gear that opens Settings.
struct SettingsButton: View {
    var body: some View {
        NavigationLink {
            SettingsView()
        } label: {
            Label("Settings", systemImage: "gearshape")
        }
    }
}

#Preview {
    NavigationStack { SettingsView() }
        .environment(ProgressStore())
}
