import SwiftUI
import UIKit

/// Chooses the icon shown on the Home Screen.
struct AppIconView: View {
    @Binding var selection: AppIcon
    @State private var isChanging = false
    @State private var isShowingError = false
    @ScaledMetric private var cellWidth = 96.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Each icon pictures a component. The orange dot is where your finger goes.")
                    .foregroundStyle(.secondary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: cellWidth), spacing: 12)], spacing: 24) {
                    ForEach(AppIcon.allCases) { icon in
                        cell(for: icon)
                    }
                }
                .card()
            }
            .page()
        }
        .background(.bench)
        .navigationTitle("App icon")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: selection)
        .alert("The icon didn't change", isPresented: $isShowingError) {
            Button("OK") { }
        } message: {
            Text("iOS couldn't switch to that icon. Try again in a moment.")
        }
    }

    private func cell(for icon: AppIcon) -> some View {
        let isSelected = icon == selection
        return Button {
            choose(icon)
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

    /// Marks the new icon right away. iOS takes a moment to change it, so if another
    /// one is chosen meanwhile, that one follows.
    private func choose(_ icon: AppIcon) {
        selection = icon
        guard !isChanging else { return }
        isChanging = true
        Task {
            var current = AppIcon(assetName: UIApplication.shared.alternateIconName)
            while selection != current {
                let target = selection
                do {
                    try await UIApplication.shared.setAlternateIconName(target.assetName)
                    current = target
                } catch {
                    selection = current
                    isShowingError = true
                }
            }
            isChanging = false
        }
    }
}

/// An icon the way the Home Screen shows it. Apps can't load their own icons
/// at full size, so this draws them again.
struct AppIconImage: View {
    let icon: AppIcon
    let size: CGFloat

    var body: some View {
        Group {
            if let id = icon.component {
                Specimen(id: id, pigment: LessonLibrary.lesson(id).category.pigment)
            } else {
                original
            }
        }
        .frame(width: size, height: size)
        .clipShape(.rect(cornerRadius: size * 0.225))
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
    @Previewable @State var icon = AppIcon.toggle
    NavigationStack { AppIconView(selection: $icon) }
}
