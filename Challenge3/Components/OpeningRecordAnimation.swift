import SwiftUI
struct VinylOpenTransition: View {
    let color: Color
    let startFrame: CGRect
    let stage: Int
    var body: some View {
        GeometryReader { geometry in
            let lessonHeight = geometry.size.height - geometry.safeAreaInsets.top - geometry.safeAreaInsets.bottom
            let targetSize = lessonHeight * 2 / 3
            let startSize = max(startFrame.width, 24)
            let startCenter = CGPoint(x: startFrame.midX, y: startFrame.midY)
            let targetCenter = CGPoint(x: geometry.size.width / 2,
                                       y: geometry.size.height - geometry.safeAreaInsets.bottom)
            Vinyl(color: color, spinning: true, size: startSize, showsGlow: false)
                .scaleEffect(stage == 0 ? 1 : targetSize / startSize)
                .position(stage == 0 ? startCenter : targetCenter)
                .shadow(color: color.opacity(stage == 0 ? 0.2 : 0.4), radius: stage == 0 ? 8 : 24)
        }
        .allowsHitTesting(false)
    }
}
