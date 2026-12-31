import SwiftUI
import UIKit

/// The icon on the Home Screen. Any page can change it, and shows `iconErrorAlert()` in case that fails.
@Observable @MainActor
final class HomeScreenIcon {
    static let shared = HomeScreenIcon()

    private(set) var current = AppIcon(assetName: UIApplication.shared.alternateIconName)
    var isShowingError = false
    private var isChanging = false

    private init() {}

    /// Marks the new icon right away. iOS takes a moment to change it, so if another
    /// one is chosen meanwhile, that one follows.
    func choose(_ icon: AppIcon) {
        current = icon
        isShowingError = false
        guard !isChanging else { return }
        isChanging = true
        Task {
            // Compares names, because an earlier version of the app may have set one that's gone now.
            var name = UIApplication.shared.alternateIconName
            while current.assetName != name {
                let target = current.assetName
                do {
                    try await UIApplication.shared.setAlternateIconName(target)
                    name = target
                } catch {
                    current = AppIcon(assetName: name)
                    isShowingError = true
                    break
                }
            }
            isChanging = false
        }
    }
}

extension View {
    /// Tells people when iOS couldn't change the icon.
    func iconErrorAlert() -> some View {
        @Bindable var homeScreen = HomeScreenIcon.shared
        return alert("The icon didn't change", isPresented: $homeScreen.isShowingError) {
            Button("OK") { }
        } message: {
            Text("iOS couldn't switch to that icon. Try again in a moment.")
        }
        // An error from an earlier visit is old news.
        .onAppear { homeScreen.isShowingError = false }
    }
}

/// Chooses the icon shown on the Home Screen, from the drawings in the color scheme in use.
struct AppIconView: View {
    @ScaledMetric private var cellWidth = 96.0

    private var current: AppIcon { HomeScreenIcon.shared.current }
    private var icons: [AppIcon] { AppIcon.drawings(in: Theme.shared.palette) + [.original] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Each icon pictures a component. The dot is where your finger goes.")
                    .foregroundStyle(.secondary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: cellWidth), spacing: 12)], spacing: 24) {
                    ForEach(icons) { icon in
                        cell(for: icon)
                    }
                }
                .card()
                // Below the icons, so they don't move when a choice makes it go away.
                if !icons.contains(current), let palette = current.palette {
                    Text("Your icon is \(current.name) in the \(palette.name) colors.")
                        .foregroundStyle(.secondary)
                }
            }
            .page()
        }
        .background(.bench)
        .navigationTitle("App icon")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: current)
        .iconErrorAlert()
    }

    private func cell(for icon: AppIcon) -> some View {
        let isSelected = icon == current
        return Button {
            HomeScreenIcon.shared.choose(icon)
        } label: {
            VStack(spacing: 10) {
                AppIconImage(icon: icon, size: 76)
                    .padding(5)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22)
                            .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 3)
                    }
                Text(icon.name)
                    .font(.subheadline.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color.accentColor : .primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(icon.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// An icon the way the Home Screen shows it. Apps can't load their own icons
/// at full size, so this draws them again.
struct AppIconImage: View {
    let icon: AppIcon
    let size: CGFloat

    var body: some View {
        Group {
            if let id = icon.component, let palette = icon.palette {
                Specimen(id: id, pigment: palette.pigment(for: LessonLibrary.lesson(id).category))
            } else {
                original
            }
        }
        .frame(width: size, height: size)
        .clipShape(.rect(cornerRadius: size * 0.225))
        .overlay {
            // Some fields are nearly the color of the card behind them.
            RoundedRectangle(cornerRadius: size * 0.225)
                .strokeBorder(.primary.opacity(0.12))
        }
        .accessibilityHidden(true)
    }

    private var original: some View {
        ZStack {
            Color(hex: 0x006B75)
            Capsule()
                .fill(Color(hex: 0xFFD9A0))
                .frame(width: size * 0.586, height: size * 0.3125)
                .overlay(alignment: .trailing) {
                    Circle()
                        .fill(.white)
                        .overlay { Circle().fill(Color(hex: 0xF08A24)).padding(size * 0.074) }
                        .padding(size * 0.031)
                }
        }
    }
}

#Preview {
    NavigationStack { AppIconView() }
}
