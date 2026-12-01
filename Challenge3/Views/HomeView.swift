import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
struct HomeView: View {
    @StateObject private var state = StudioState()
    @State private var finishingModule: Int? = nil
    @State private var completionStage = 0
    @State private var openingModule: Int? = nil
    @State private var openingStage = 0
    @State private var coverOpacity = 1.0
    @State private var openingStartFrame: CGRect = .zero
    @State private var artworkFrames: [Int: CGRect] = [:]
    @State private var screenSize: CGSize = .zero
    @State private var path: [Int] = []
    private let titles = ["Song Structure", "Chord Progression", "Drum Beats", "Melody"]
    private let colors: [Color] = [
        Color(red: 0.95, green: 0.45, blue: 0.45),
        Color(red: 0.45, green: 0.75, blue: 0.55),
        Color(red: 0.95, green: 0.65, blue: 0.30),
        Color(red: 0.70, green: 0.55, blue: 0.95)
    ]
    var body: some View {
        NavigationStack(path: $path) {
            GeometryReader { proxy in
                let compact = proxy.size.height < 640
                let vinylSize = max(56, min(116, (proxy.size.height - 380) / 3))
                VStack(spacing: compact ? 12 : 18) {
                    Text("CHORUS LINE")
                        .font(.system(size: compact ? 30 : 36, weight: .bold))
                        .tracking(1)
                        .padding(.top, compact ? 6 : 14)
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: compact ? 10 : 14), GridItem(.flexible(), spacing: compact ? 10 : 14)], spacing: compact ? 12 : 16) {
                        ForEach(0..<4) { index in
                            Button { openModule(index) } label: {
                                VStack(spacing: compact ? 5 : 8) {
                                    Group {
                                        if state.completed.contains(index) {
                                            RecordPlayerBadge(color: colors[index], size: vinylSize)
                                        } else {
                                            Vinyl(color: colors[index], size: vinylSize, showsGlow: false)
                                        }
                                    }
                                    .onGeometryChange(for: CGRect.self) { geometry in
                                        geometry.frame(in: .global)
                                    } action: { frame in
                                        artworkFrames[index] = frame
                                    }
                                    Text(titles[index]).font(.system(size: compact ? 13 : 15, weight: .bold))
                                    if state.completed.contains(index) {
                                        Text("COMPLETED ✓")
                                            .font(.caption2)
                                            .foregroundStyle(.green)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, compact ? 10 : 14)
                                .background(Palette.panel, in: RoundedRectangle(cornerRadius: 20))
                            }.buttonStyle(.plain)
                        }
                    }
                    Button { openModule(4) } label: {
                        HStack(spacing: compact ? 18 : 24) {
                            Group {
                                if state.completed.contains(4) {
                                    RecordPlayerBadge(color: Palette.gold, size: vinylSize * 0.8, accent: Palette.gold)
                                } else {
                                    Vinyl(color: Palette.gold, size: vinylSize * 0.8, showsGlow: false)
                                }
                            }
                            .onGeometryChange(for: CGRect.self) { geometry in
                                geometry.frame(in: .global)
                            } action: { frame in
                                artworkFrames[4] = frame
                            }
                            Text("Sandbox")
                                .font(.system(size: compact ? 20 : 23, weight: .bold))
                            Spacer(minLength: 0)
                        }
                        .padding(compact ? 14 : 18)
                        .frame(maxWidth: .infinity)
                        .background(Palette.gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 22))
                        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Palette.gold.opacity(0.35)))
                    }.buttonStyle(.plain)
                    NavigationLink(value: 5) {
                        HStack(spacing: compact ? 12 : 16) {
                            Image(systemName: "music.note.list")
                                .font(.system(size: compact ? 18 : 20, weight: .semibold))
                                .foregroundStyle(Palette.accent)
                            Text("Saved Songs")
                                .font(.system(size: compact ? 17 : 19, weight: .bold))
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right")
                                .font(.caption.bold())
                                .foregroundStyle(Palette.muted)
                        }
                        .padding(compact ? 12 : 14)
                        .frame(maxWidth: .infinity)
                        .background(Palette.panel, in: RoundedRectangle(cornerRadius: 18))
                    }.buttonStyle(.plain)
                    Spacer(minLength: 0)
                }
                .onAppear { screenSize = proxy.size }
                .padding(.horizontal, 18)
                .opacity(coverOpacity)
            }
            .background(Palette.background).foregroundStyle(Palette.cream)
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            .navigationDestination(for: Int.self) { index in
                Group {
                    switch index {
                    case 0: StructureView()
                    case 1: ChordLessonView()
                    case 2: DrumLessonView()
                    case 3: MelodyView()
                    case 4: SandboxView()
                    case 5: SongLibraryView()
                    default: SandboxView()
                    }
                }.environmentObject(state)
            }
        }
        .tint(Palette.accent)
        .overlay {
            if let module = openingModule {
                VinylOpenTransition(
                    color: module == 4 ? Palette.gold : (colors.indices.contains(module) ? colors[module] : Palette.accent),
                    startFrame: openingStartFrame,
                    stage: openingStage
                )
                .transition(.opacity).allowsHitTesting(false)
            }
            if let module = finishingModule {
                RecordPlayerCompletion(
                    color: module == 4 ? Palette.gold : (colors.indices.contains(module) ? colors[module] : Palette.accent),
                    stage: completionStage,
                    accent: module == 4 ? Palette.gold : Palette.accent
                )
                .transition(.opacity).allowsHitTesting(true)
            }
        }
        .onChange(of: state.completionEvent) { _, module in
            guard let module else { return }
            finishingModule = module
            completionStage = 0
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                withAnimation(.easeOut(duration: 0.65)) { completionStage = 1 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                withAnimation(.spring(response: 0.9, dampingFraction: 0.72)) { completionStage = 2 }
                #if os(iOS)
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                #endif
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
                withAnimation(.easeOut(duration: 0.35)) { finishingModule = nil }
                state.completionEvent = nil
            }
        }
    }
    private func openModule(_ index: Int) {
        guard openingModule == nil && finishingModule == nil else { return }
        let measured = artworkFrames[index] ?? CGRect(x: screenSize.width / 2 - 30,
                                                      y: screenSize.height * 0.28,
                                                      width: 60, height: 60)
        let artworkScale: CGFloat = index == 5 ? 2.2 : (state.completed.contains(index) ? 0.82 : 1)
        let side = max(24, min(measured.width, measured.height) * artworkScale)
        let frame = CGRect(x: measured.midX - side / 2, y: measured.midY - side / 2, width: side, height: side)
        state.beginModule(index)
        if index == 4 {
            path.append(index)
            return
        }
        openingModule = index
        openingStartFrame = frame
        openingStage = 0
        coverOpacity = 1
        #if os(iOS)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        withAnimation(.easeInOut(duration: 0.3)) { coverOpacity = 0 }
        withAnimation(.spring(response: 0.62, dampingFraction: 0.84)) { openingStage = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.58) {
            pushWithoutSlide(index)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.78) {
            withAnimation(.easeOut(duration: 0.18)) { openingModule = nil }
            coverOpacity = 1
        }
    }
    private func pushWithoutSlide(_ index: Int) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { path.append(index) }
    }
}
