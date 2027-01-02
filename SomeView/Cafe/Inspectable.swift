import SwiftUI

/// Passed down through the environment so any view can offer itself for inspection.
struct Inspector {
    var isActive = false
    var inspect: (CafePart) -> Void = { _ in }
}

private struct InspectorKey: EnvironmentKey {
    static let defaultValue = Inspector()
}

extension EnvironmentValues {
    var inspector: Inspector {
        get { self[InspectorKey.self] }
        set { self[InspectorKey.self] = newValue }
    }
}

extension View {
    /// In inspect mode, outlines this view and explains it when tapped.
    /// Otherwise the view works as usual.
    func inspectable(_ part: CafePart) -> some View {
        modifier(InspectableModifier(part: part))
    }
}

private struct InspectableModifier: ViewModifier {
    @Environment(\.inspector) private var inspector
    @Environment(ProgressStore.self) private var progress
    let part: CafePart

    func body(content: Content) -> some View {
        hiddenWhileInspecting(content)
            .allowsHitTesting(!inspector.isActive)
            .overlay {
                if inspector.isActive {
                    outline
                }
            }
    }

    /// Not `accessibilityHidden(inspector.isActive)`: in Use mode that would be false,
    /// which brings back the decoration hidden inside the content.
    @ViewBuilder
    private func hiddenWhileInspecting(_ content: Content) -> some View {
        if inspector.isActive {
            content.accessibilityHidden(true)
        } else {
            content
        }
    }

    private var outline: some View {
        let isFound = progress.isInspected(part)
        return Button {
            inspector.inspect(part)
        } label: {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(
                    isFound ? Color.green : Color.accentColor,
                    style: StrokeStyle(lineWidth: 2, dash: isFound ? [] : [6, 4])
                )
                .overlay(alignment: .topTrailing) {
                    if isFound {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.white, .green)
                            .offset(x: 6, y: -6)
                    }
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(-6)
        .accessibilityLabel(part.label)
        .accessibilityValue(isFound ? "Found: \(LessonLibrary.lesson(part.component).name)" : "Not found yet")
        .accessibilityHint("Shows which component this is")
    }
}
