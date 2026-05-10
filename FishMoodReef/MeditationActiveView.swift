import Combine
import SwiftUI


private enum MeditationActiveDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let reefImage = "Onboarding 12"
    static let calmFishAsset = "Container-16"
    static let orbRingAsset = "Container-18"
    static let decoBottomAsset = "Container-17"
    static let columnWidth: CGFloat = 199.99
    static let columnTop: CGFloat = 155.76
 
    static let orbDiameter: CGFloat = 312
    static let orbFishSide: CGFloat = 64.97 * (312 / 216.57)
    
    static let orbToBreathGap: CGFloat = 14
    static let breathToTimerGap: CGFloat = 26
    static let timerToControlsGap: CGFloat = 28
    
    static let decoVerticalShift: CGFloat = 72
    static let decoBackgroundIconSide: CGFloat = 48
    static let buttonSide: CGFloat = 57.23
    static let controlPauseAsset = "Icon-130"
    static let controlSoundAsset = "Icon-131"
    static let controlSoundMutedAsset = "Icon-132"
    static let particleBorder: CGFloat = 0.629776

    /// One full inhale+exhale cycle (seconds); calm ~9s matches guided breathing pace.
    static let breathCycleSeconds: Double = 9.2
}

private enum MeditationActiveFont {
    static let regular24 = "Inter_24pt-Regular"
    static let regular20 = "Inter_18pt-Regular"
}

private enum MeditationActivePalette {
    static let navy = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
    static let tealTint = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violetTint = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
    static let cyan = Color(red: 0, green: 212 / 255, blue: 1)
    static let teal = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let gold = Color(red: 1, green: 200 / 255, blue: 87 / 255)
    static let coral = Color(red: 1, green: 107 / 255, blue: 129 / 255)
    static let timerMuted = Color.white.opacity(0.5)
    static let particleBase = Color.white.opacity(0.3)
    static let glassFill = Color.white.opacity(0.1)
    static let glassStroke = Color.white.opacity(0.2)
}

private struct MeditationActiveParticleSpec: Identifiable {
    let id: Int
    let left: CGFloat
    let top: CGFloat
    let size: CGFloat
    let opacity: CGFloat
}

private let meditationActiveParticleSpecs: [MeditationActiveParticleSpec] = [
    MeditationActiveParticleSpec(id: 0, left: 385.06, top: 609.29, size: 4, opacity: 0.11),
    MeditationActiveParticleSpec(id: 1, left: 287.37, top: 749.92, size: 4, opacity: 0.51),
    MeditationActiveParticleSpec(id: 2, left: 117.66, top: 719.02, size: 7, opacity: 0.18),
    MeditationActiveParticleSpec(id: 3, left: 313.42, top: 41.23, size: 5, opacity: 0.03),
    MeditationActiveParticleSpec(id: 4, left: 374.24, top: 481.86, size: 4, opacity: 0.75),
    MeditationActiveParticleSpec(id: 5, left: 40.03, top: 353.99, size: 6, opacity: 0.24),
    MeditationActiveParticleSpec(id: 6, left: 306.81, top: 743.55, size: 3, opacity: 0.17),
    MeditationActiveParticleSpec(id: 7, left: 294.3, top: 459.79, size: 7, opacity: 0.04),
    MeditationActiveParticleSpec(id: 8, left: 255.59, top: 628.04, size: 2, opacity: 0.19),
    MeditationActiveParticleSpec(id: 9, left: 180.57, top: 331.28, size: 7, opacity: 0.12),
    MeditationActiveParticleSpec(id: 10, left: 143.19, top: 305.59, size: 2, opacity: 0.14),
    MeditationActiveParticleSpec(id: 11, left: 158.96, top: 467.79, size: 3, opacity: 0.02),
    MeditationActiveParticleSpec(id: 12, left: 351.43, top: 376.72, size: 6, opacity: 0.52)
]

struct MeditationActiveView: View {
    let durationMinutes: Int
    let onDismiss: () -> Void
    var bottomContentInset: CGFloat = 140
    var safeAreaTop: CGFloat = 0

    @StateObject private var ambientAudio = MeditationAmbientAudioController()

    @State private var remainingSeconds: Int
    @State private var isPaused = false
    @State private var isSoundMuted = false

    init(durationMinutes: Int, onDismiss: @escaping () -> Void, bottomContentInset: CGFloat = 140, safeAreaTop: CGFloat = 0) {
        self.durationMinutes = durationMinutes
        self.onDismiss = onDismiss
        self.bottomContentInset = bottomContentInset
        self.safeAreaTop = safeAreaTop
        _remainingSeconds = State(initialValue: max(1, durationMinutes * 60))
    }

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / MeditationActiveDesign.refWidth
            let sy = geo.size.height / MeditationActiveDesign.refHeight
            let s = min(sx, sy)

            ZStack(alignment: .topLeading) {
                activeBackground(width: geo.size.width, height: geo.size.height)

                particleLayer(width: geo.size.width, height: geo.size.height, sx: sx, sy: sy, s: s)

                decorativeLayer(sx: sx, sy: sy, s: s)

                mainColumn(sx: sx, sy: sy, s: s)
                    .frame(width: MeditationActiveDesign.columnWidth * sx)
                    .padding(.top, safeAreaTop + MeditationActiveDesign.columnTop * sy)
                    .frame(maxWidth: .infinity)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
                tickTimer()
            }
        }
        .ignoresSafeArea()
        .onAppear(perform: syncAmbientAudio)
        .onChange(of: isPaused) { _ in syncAmbientAudio() }
        .onChange(of: isSoundMuted) { _ in syncAmbientAudio() }
        .onDisappear { ambientAudio.stop() }
    }

    private func syncAmbientAudio() {
        if isPaused || isSoundMuted {
            ambientAudio.stop()
        } else {
            ambientAudio.start()
        }
    }

    private func tickTimer() {
        guard !isPaused else { return }
        guard remainingSeconds > 0 else { return }

        remainingSeconds -= 1

        if remainingSeconds == 0 {
            ambientAudio.stop()
            onDismiss()
        }
    }

    private func activeBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            steppedNavyGradient

            LinearGradient(
                stops: [
                    .init(color: MeditationActivePalette.navy, location: 0),
                    .init(color: MeditationActivePalette.tealTint.opacity(0.1), location: 0.5),
                    .init(color: MeditationActivePalette.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(MeditationActiveDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: MeditationActivePalette.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: MeditationActivePalette.tealTint.opacity(0.08), location: 0.72),
                    .init(color: MeditationActivePalette.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: MeditationActivePalette.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: MeditationActivePalette.tealTint.opacity(0.1), location: 0.62),
                    .init(color: MeditationActivePalette.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }

    private var steppedNavyGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255), location: 0),
                .init(color: Color(red: 9 / 255, green: 35 / 255, blue: 60 / 255), location: 0.0714),
                .init(color: Color(red: 8 / 255, green: 33 / 255, blue: 57 / 255), location: 0.1429),
                .init(color: Color(red: 8 / 255, green: 30 / 255, blue: 53 / 255), location: 0.2143),
                .init(color: Color(red: 7 / 255, green: 28 / 255, blue: 49 / 255), location: 0.2857),
                .init(color: Color(red: 6 / 255, green: 26 / 255, blue: 46 / 255), location: 0.3571),
                .init(color: Color(red: 6 / 255, green: 24 / 255, blue: 42 / 255), location: 0.4286),
                .init(color: Color(red: 5 / 255, green: 22 / 255, blue: 39 / 255), location: 0.5),
                .init(color: Color(red: 6 / 255, green: 24 / 255, blue: 42 / 255), location: 0.5714),
                .init(color: Color(red: 6 / 255, green: 26 / 255, blue: 46 / 255), location: 0.6429),
                .init(color: Color(red: 7 / 255, green: 28 / 255, blue: 49 / 255), location: 0.7143),
                .init(color: Color(red: 8 / 255, green: 30 / 255, blue: 53 / 255), location: 0.7857),
                .init(color: Color(red: 8 / 255, green: 33 / 255, blue: 57 / 255), location: 0.8571),
                .init(color: Color(red: 9 / 255, green: 35 / 255, blue: 60 / 255), location: 0.9286),
                .init(color: Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255), location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func particleLayer(width: CGFloat, height: CGFloat, sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(meditationActiveParticleSpecs) { spec in
                Circle()
                    .fill(MeditationActivePalette.particleBase.opacity(spec.opacity))
                    .frame(width: spec.size * s, height: spec.size * s)
                    .position(
                        x: spec.left * sx + spec.size * s / 2,
                        y: spec.top * sy + spec.size * s / 2
                    )
            }
        }
        .frame(width: width, height: height)
        .allowsHitTesting(false)
    }

    private func decorativeLayer(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            let dy = MeditationActiveDesign.decoVerticalShift
            decoFish(left: 123.59, top: 305.28 + dy, glow: MeditationActivePalette.gold.opacity(0.6), sx: sx, sy: sy, s: s)
            decoPinkDot(left: 211.56, top: 397.66 + dy, sx: sx, sy: sy, s: s)
            decoBottomArt(left: 288.74, top: 454.52 + dy, sx: sx, sy: sy, s: s)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .opacity(0.41)
        .allowsHitTesting(false)
    }

    private func decoFish(left: CGFloat, top: CGFloat, glow: Color, sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let side = MeditationActiveDesign.decoBackgroundIconSide * s
        return Image(MeditationActiveDesign.calmFishAsset)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: side, height: side)
            .shadow(color: glow, radius: 7.5 * s)
            .position(x: left * sx + side / 2, y: top * sy + side / 2)
    }

    private func decoPinkDot(left: CGFloat, top: CGFloat, sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let side = MeditationActiveDesign.decoBackgroundIconSide * s
        return Circle()
            .stroke(MeditationActivePalette.coral, lineWidth: 2.5 * s / 15)
            .frame(width: side * 0.55, height: side * 0.55)
            .position(x: left * sx + side / 2, y: top * sy + side / 2)
    }

    private func decoBottomArt(left: CGFloat, top: CGFloat, sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let side = MeditationActiveDesign.decoBackgroundIconSide * s
        return Image(MeditationActiveDesign.decoBottomAsset)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: side, height: side)
            .shadow(color: MeditationActivePalette.cyan.opacity(0.6), radius: 7.5 * s)
            .position(x: left * sx + side / 2, y: top * sy + side / 2)
    }

    private func mainColumn(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let orb = MeditationActiveDesign.orbDiameter * s
        let fish = MeditationActiveDesign.orbFishSide * s
        let breathTop = MeditationActiveDesign.orbToBreathGap * sy
        let timerTop = MeditationActiveDesign.breathToTimerGap * sy
        let controlsTop = MeditationActiveDesign.timerToControlsGap * sy

        let isBreathing = !isPaused && remainingSeconds > 0

        return VStack(spacing: 0) {
            breathingOrbRow(orb: orb, fish: fish, s: s, isBreathing: isBreathing)

            Spacer().frame(height: breathTop)

            breathingCaptionRow(sx: sx, s: s, isBreathing: isBreathing)

            Spacer().frame(height: timerTop)

            Text(formattedTime)
                .font(.custom(MeditationActiveFont.regular20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundStyle(MeditationActivePalette.timerMuted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            Spacer().frame(height: controlsTop)

            HStack(spacing: 23.99 * sx) {
                controlGlassCircleButton(s: s) {
                    isPaused.toggle()
                } label: {
                    if isPaused {
                        Image(systemName: "play.fill")
                            .font(.system(size: 15 * s, weight: .medium))
                            .foregroundStyle(.white)
                    } else {
                        Image(MeditationActiveDesign.controlPauseAsset)
                            .resizable()
                            .interpolation(.high)
                            .scaledToFit()
                            .frame(width: 23.99 * s, height: 23.99 * s)
                    }
                }

                controlGlassCircleButton(s: s) {
                    isSoundMuted.toggle()
                } label: {
                    Image(isSoundMuted ? MeditationActiveDesign.controlSoundMutedAsset : MeditationActiveDesign.controlSoundAsset)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 23.99 * s, height: 23.99 * s)
                }
            }
            .padding(.horizontal, 30.77 * sx)
            .frame(maxWidth: .infinity)

            Spacer(minLength: bottomContentInset)
        }
    }

    private var formattedTime: String {
        let m = remainingSeconds / 60
        let sec = remainingSeconds % 60
        return String(format: "%d:%02d", m, sec)
    }

    private func controlGlassCircleButton<Label: View>(
        s: CGFloat,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) -> some View {
        Button(action: action) {
            label()
                .frame(width: MeditationActiveDesign.buttonSide * s, height: MeditationActiveDesign.buttonSide * s)
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
        .background(Circle().fill(MeditationActivePalette.glassFill))
        .overlay(
            Circle()
                .stroke(MeditationActivePalette.glassStroke, lineWidth: MeditationActiveDesign.particleBorder)
        )
    }

    private func meditationOrbStack(orb: CGFloat, fish: CGFloat, s: CGFloat) -> some View {
        ZStack {
            Image(MeditationActiveDesign.orbRingAsset)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: orb, height: orb)
                .shadow(color: MeditationActivePalette.cyan.opacity(0.4), radius: 18 * s)

            Image(MeditationActiveDesign.calmFishAsset)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: fish, height: fish)
                .shadow(color: MeditationActivePalette.gold.opacity(0.6), radius: 16 * s)
        }
        .frame(width: orb, height: orb)
    }

    private func breathingOrbRow(orb: CGFloat, fish: CGFloat, s: CGFloat, isBreathing: Bool) -> some View {
        HStack {
            Spacer(minLength: 0)
            Group {
                if isBreathing {
                    TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                        let cycle = MeditationActiveDesign.breathCycleSeconds
                        let t = context.date.timeIntervalSinceReferenceDate
                        let angle = (t.truncatingRemainder(dividingBy: cycle)) / cycle * 2 * Double.pi
                        let scale = 1.0 + 0.09 * sin(angle)
                        meditationOrbStack(orb: orb, fish: fish, s: s)
                            .scaleEffect(scale)
                    }
                } else {
                    meditationOrbStack(orb: orb, fish: fish, s: s)
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
        .frame(height: orb)
    }

    private func breathingCaptionRow(sx: CGFloat, s: CGFloat, isBreathing: Bool) -> some View {
        HStack(spacing: 6 * sx) {
            Group {
                if isBreathing {
                    TimelineView(.animation(minimumInterval: 0.2)) { context in
                        let cycle = MeditationActiveDesign.breathCycleSeconds
                        let t = context.date.timeIntervalSinceReferenceDate
                        let angle = (t.truncatingRemainder(dividingBy: cycle)) / cycle * 2 * Double.pi
                        let inhale = sin(angle) >= 0
                        Text(inhale ? "Breathe In" : "Breathe Out")
                    }
                } else {
                    Text("Breathe In")
                }
            }
            .font(.custom(MeditationActiveFont.regular24, size: 24 * s))
            .kerning(0.0703125)
            .foregroundStyle(.white)

            Circle()
                .stroke(MeditationActivePalette.coral, lineWidth: 1.75 * s / 12)
                .frame(width: 10 * s, height: 10 * s)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    MeditationActiveView(durationMinutes: 5, onDismiss: {}, bottomContentInset: 200, safeAreaTop: 54)
}
