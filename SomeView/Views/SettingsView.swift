import SwiftUI
import UIKit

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
    @State private var icon = AppIcon(assetName: UIApplication.shared.alternateIconName)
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
                        AppIconView(selection: $icon)
                    } label: {
                        HStack(spacing: 14) {
                            AppIconImage(icon: icon, size: 44)
                            LabeledContent("App icon", value: icon.name)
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
