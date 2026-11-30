import SwiftUI

/// One option in an AnimatedSegments bar.
struct Segment<Value: Hashable>: Identifiable {
    let value: Value
    let title: String
    var icon: String? = nil
    var id: Value { value }
}

/// A segmented switch whose highlight glides smoothly to the option you click.
struct AnimatedSegments<Value: Hashable>: View {
    let segments: [Segment<Value>]
    @Binding var selection: Value
    var fontSize: CGFloat = 13
    @Namespace private var highlight

    var body: some View {
        HStack(spacing: 2) {
            ForEach(segments) { seg in
                let selected = seg.value == selection
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) { selection = seg.value }
                } label: {
                    HStack(spacing: 6) {
                        if let icon = seg.icon { Image(systemName: icon) }
                        Text(seg.title)
                    }
                    .font(.system(size: fontSize, weight: selected ? .semibold : .regular))
                    .foregroundStyle(selected ? Color.primary : Color.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background {
                        if selected {
                            Capsule()
                                .fill(Color.primary.opacity(0.13))
                                .matchedGeometryEffect(id: "highlight", in: highlight)
                        }
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(Capsule().fill(Color.primary.opacity(0.05)))
    }
}

extension AnyTransition {
    /// Slides in from the side you're moving towards, with a fade.
    static func pageSlide(forward: Bool) -> AnyTransition {
        .asymmetric(insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                    removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity))
    }
}
