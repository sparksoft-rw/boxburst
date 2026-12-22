import SwiftUI

/// Lays its content out on a 402x874 canvas and scales it to fit any iPhone,
/// exactly as the SpriteKit board does, so the two always line up.
struct DesignCanvas<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { proxy in
            let size = Layout.canvas
            let scale = min(proxy.size.width / size.width, proxy.size.height / size.height)
            ZStack { content }
                .frame(width: size.width, height: size.height)
                .coordinateSpace(.named(DesignSpace.name))
                .scaleEffect(scale)
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
    }
}

enum DesignSpace {
    static let name = "design"
}
