import SwiftUI

/// Chooses the color scheme. The whole app changes right away, so the page is its own preview.
struct PaletteView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Every scheme works in light and dark mode.")
                    .foregroundStyle(.secondary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
                    ForEach(Palette.all) { PaletteCard(palette: $0) }
                }
            }
            .page()
        }
        .background(.bench)
        .navigationTitle("Color scheme")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: Theme.shared.palette)
    }
}

/// A scheme, shown as one drawing from each lesson group.
private struct PaletteCard: View {
    let palette: Palette

    private static let drawings: [ComponentID] = [.button, .toggle, .text, .stacks, .tabs]

    var body: some View {
        let isSelected = palette == Theme.shared.palette
        Button {
            withAnimation { Theme.shared.palette = palette }
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    ForEach(Self.drawings) { id in
                        Specimen(id: id, pigment: palette.pigment(for: LessonLibrary.lesson(id).category))
                    }
                }
                .frame(height: 76)
                HStack {
                    Text(palette.name).font(.display(.headline))
                    Spacer()
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .background(.surface)
            .clipShape(.rect(cornerRadius: 20))
            .contentShape(.rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(palette.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// The five colors of a scheme, small enough for a row in Settings.
struct PaletteSwatch: View {
    let palette: Palette

    var body: some View {
        HStack(spacing: 0) {
            ForEach(LessonCategory.allCases) { palette.pigment(for: $0).field }
        }
        .frame(width: 44, height: 44)
        .clipShape(.rect(cornerRadius: 10))
        .accessibilityHidden(true)
    }
}

#Preview {
    NavigationStack { PaletteView() }
}
