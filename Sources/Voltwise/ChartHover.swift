import Charts
import SwiftUI

/// Tracks where the mouse is over a chart and turns that into a date.
struct ChartHover: ViewModifier {
    @Binding var date: Date?

    func body(content: Content) -> some View {
        content.chartOverlay { proxy in
            GeometryReader { geo in
                Rectangle().fill(.clear).contentShape(Rectangle())
                    .onContinuousHover { phase in
                        switch phase {
                        case .active(let loc):
                            let origin = geo[proxy.plotAreaFrame].origin
                            date = proxy.value(atX: loc.x - origin.x, as: Date.self)
                        case .ended:
                            date = nil
                        }
                    }
            }
        }
    }
}

extension View {
    func chartHover(_ date: Binding<Date?>) -> some View { modifier(ChartHover(date: date)) }
}

/// The item whose date is closest to `date`.
func nearest<T>(_ items: [T], to date: Date?, by key: (T) -> Date) -> T? {
    guard let date else { return nil }
    return items.min { abs(key($0).timeIntervalSince(date)) < abs(key($1).timeIntervalSince(date)) }
}

/// Small rounded label shown next to the hovered point.
struct HoverBubble: View {
    let title: String
    let value: String
    var detail: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.callout.weight(.semibold)).monospacedDigit()
            if let detail { Text(detail).font(.caption).foregroundStyle(.secondary) }
        }
        .padding(.horizontal, 8).padding(.vertical, 5)
        .background(RoundedRectangle(cornerRadius: 6).fill(.regularMaterial))
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.primary.opacity(0.1)))
    }
}
