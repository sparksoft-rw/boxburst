import SwiftUI

/// The dimmed screen behind a sheet or a card.
struct Dimmer: View {
    var action: () -> Void = {}

    var body: some View {
        Theme.black.color.opacity(0.4)
            .contentShape(Rectangle())
            .onTapGesture(perform: action)
            .transition(.opacity)
            .accessibilityHidden(true)
    }
}

/// The app's own sheet. A system sheet would sit above the HOOK MODE button.
struct SheetPanel<Content: View>: View {
    let title: String
    let close: () -> Void
    @ViewBuilder var content: Content

    @State private var pull: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            panel
        }
        .offset(y: max(0, pull))
        .transition(.move(edge: .bottom))
    }

    private var panel: some View {
        VStack(spacing: 18) {
            header
            content
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 44)
        .frame(maxWidth: .infinity)
        .background(Theme.plum.color, in: UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32))
    }

    private var header: some View {
        VStack(spacing: 14) {
            Capsule()
                .fill(Theme.white.color.opacity(0.25))
                .frame(width: 42, height: 5)
            HStack {
                Text(title)
                    .font(Theme.font(28))
                    .foregroundStyle(Theme.white.color)
                Spacer()
                TapButton(action: close) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .black))
                        .foregroundStyle(Theme.white.color)
                        .frame(width: 44, height: 44)
                        .background(Theme.white.color.opacity(0.12), in: Circle())
                }
                .accessibilityLabel(Copy.close)
            }
        }
        .contentShape(Rectangle())
        .gesture(pullToClose)
    }

    private var pullToClose: some Gesture {
        DragGesture()
            .onChanged { pull = $0.translation.height }
            .onEnded { value in
                if value.translation.height > 90 {
                    close()
                } else {
                    withAnimation(.snappy(duration: 0.25)) { pull = 0 }
                }
            }
    }
}
