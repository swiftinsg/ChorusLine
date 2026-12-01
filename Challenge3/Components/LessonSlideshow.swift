import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
struct LessonSlide {
    let title: String
    let description: String
}
struct LessonSlideshow: View {
    let moduleTitle: String
    let accent: Color
    let slides: [LessonSlide]
    var showsSwipeHint = false
    let onFinish: () -> Void
    @State private var page = 0
    @State private var spin = 0.0
    @State private var drag: CGFloat = 0
    @State private var isDragging = false
    @State private var crossedThreshold = false
    @State private var movingForward = true
    private let threshold: CGFloat = 64
    var body: some View {
        GeometryReader { proxy in
            deck(height: proxy.size.height)
        }
        .modifier(LessonBackground())
        .navigationTitle("")
    }
    private func deck(height: CGFloat) -> some View {
        let vinylSize = height * 2 / 3
        let hint = page == slides.count - 1
            ? "Swipe right to continue"
            : "Swipe right to spin to the next part"
        return VStack(spacing: 16) {
            Text(moduleTitle)
                .font(.system(size: 28, weight: .bold))
                .tracking(1.5)
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.top, 8)
            ProgressView(value: Double(page + 1), total: Double(slides.count))
                .tint(accent)
                .accessibilityLabel("Lesson progress")
            ScrollView {
                ZStack {
                    LessonCard(title: slides[page].title, description: slides[page].description, accent: accent)
                        .id(page)
                        .transition(pageTransition)
                }
            }
            Spacer(minLength: 0)
            if showsSwipeHint {
                Text(hint)
                    .font(.caption)
                    .foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, vinylSize / 2 + 12)
            } else {
                Color.clear.frame(height: vinylSize / 2 + 12)
            }
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottom) {
            Vinyl(color: accent, size: vinylSize)
                .rotationEffect(.degrees(spin + Double(drag) * 0.55))
                .scaleEffect(isDragging ? 1.03 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isDragging)
                .offset(y: vinylSize / 2)
                .contentShape(Circle())
                .gesture(swipeGesture)
                .accessibilityLabel("Half vinyl record. Swipe right for the next part, left for the previous part")
        }
    }
    private var pageTransition: AnyTransition {
        .asymmetric(
            insertion: .modifier(
                active: CardTurn(angle: movingForward ? 75 : -75, opacity: 0),
                identity: CardTurn(angle: 0, opacity: 1)
            ),
            removal: .modifier(
                active: CardTurn(angle: movingForward ? -75 : 75, opacity: 0),
                identity: CardTurn(angle: 0, opacity: 1)
            )
        )
    }
    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { value in
                isDragging = true
                drag = value.translation.width
                if abs(drag) > threshold && !crossedThreshold {
                    crossedThreshold = true
                    #if os(iOS)
                    UISelectionFeedbackGenerator().selectionChanged()
                    #endif
                } else if abs(drag) <= threshold && crossedThreshold {
                    crossedThreshold = false
                }
            }
            .onEnded { value in
                let flick = value.predictedEndTranslation.width
                let translation = abs(flick) > abs(value.translation.width) ? flick : value.translation.width
                let commit = abs(translation) > threshold
                let direction = translation > 0 ? 1 : -1
                let dragSpin = Double(drag) * 0.55
                isDragging = false
                crossedThreshold = false
                if commit {
                    spinToPage(page + direction, carrying: dragSpin)
                } else {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                        drag = 0
                    }
                }
            }
    }
    private func spinToPage(_ target: Int, carrying dragSpin: Double) {
        movingForward = target >= page
        withAnimation(.spring(response: 0.65, dampingFraction: 0.72)) {
            spin += dragSpin + (movingForward ? 360 : -360)
            drag = 0
        }
        #if os(iOS)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        guard target >= 0 else { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.82)) {
            if target < slides.count {
                page = target
            } else {
                onFinish()
            }
        }
    }
}
private struct CardTurn: ViewModifier {
    let angle: Double
    let opacity: Double
    func body(content: Content) -> some View {
        content
            .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
            .opacity(opacity)
    }
}
