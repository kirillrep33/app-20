import SwiftUI

private enum AquariumFont {
    static let regular16 = "Inter_18pt-Regular"
    static let regular20 = "Inter_24pt-Regular"
}

private enum AquariumDesign {
    static let canvas = CGSize(width: 392.98, height: 852.72)
}

/// CSS reef day pill (`120.22 × 49.25`, glass stroke).
private enum AquariumDayBadgeDesign {
    static let width: CGFloat = 120.22
    static let height: CGFloat = 49.25
    static let borderWidth: CGFloat = 0.629776
}

private struct AquariumParticle {
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let opacity: Double
}


struct AquariumHomeView: View {
    var currentDay: Int = 0
    var streakDays: Int = 7

    var weekSnapshots: [ReefMoodSnapshot] = []

    var onFishTap: ((ReefMoodSnapshot) -> Void)?
    var bottomContentInset: CGFloat = 140
    /// Latest mood this reef week — tints water & contributes to backdrop variant upstream.
    var ambientSceneMood: ReefMoodKind?

    var reefBackdropAssetName: String = "Container-11"

    /// Mirrors Settings → Appearance plus the live system scheme (for Match System).
    var reefAppearancePreference: FishMoodAppearancePreference = .system
    var reefEnvironmentColorScheme: ColorScheme = .dark

    private var reefVisual: ReefAquariumVisualTheme.Tokens {
        ReefAquariumVisualTheme.tokens(
            appearancePreference: reefAppearancePreference,
            environmentScheme: reefEnvironmentColorScheme
        )
    }

    private let particlesBase: [AquariumParticle] = [
        .init(x: 363.25, y: 183.83, size: 4, opacity: 0.11),
        .init(x: 320.37, y: 745.48, size: 8, opacity: 0.21),
        .init(x: 293.15, y: 292.64, size: 2, opacity: 0),
        .init(x: 75.33, y: 766.94, size: 7, opacity: 0.52),
        .init(x: 298.99, y: 785.48, size: 6, opacity: 0.04),
        .init(x: 211.72, y: 773.53, size: 7, opacity: 0.41),
        .init(x: 216.7, y: 300.59, size: 6, opacity: 0.31),
        .init(x: 187.41, y: 758.47, size: 6, opacity: 0.02),
        .init(x: 274.26, y: 497.99, size: 5, opacity: 0.49),
        .init(x: 48.15, y: 207.86, size: 7, opacity: 0.47),
        .init(x: 307.43, y: 160.45, size: 7, opacity: 0.7),
        .init(x: 228.76, y: 232.02, size: 7, opacity: 0.04),
        .init(x: 83.88, y: 275.12, size: 6, opacity: 0.14),
        .init(x: 290.28, y: 160.23, size: 5, opacity: 0.04),
        .init(x: 157.55, y: 559.7, size: 3, opacity: 0.28),
        .init(x: 67.37, y: 571.03, size: 8, opacity: 0.05),
        .init(x: 232.56, y: 19.45, size: 5, opacity: 0.04),
        .init(x: 96.54, y: 581.4, size: 4, opacity: 0.09),
        .init(x: 83.44, y: 107.32, size: 5, opacity: 0.29),
        .init(x: 234.49, y: 48.83, size: 4, opacity: 0.05),
        .init(x: 121.54, y: 493.46, size: 7, opacity: 0.08),
        .init(x: 52.47, y: 310.29, size: 7, opacity: 0.42),
        .init(x: 275.03, y: 489.62, size: 3, opacity: 0.54),
        .init(x: 231.68, y: 218.59, size: 3, opacity: 0.03),
        .init(x: 198.36, y: 113.32, size: 5, opacity: 0),
        .init(x: 183.96, y: 292.96, size: 6, opacity: 0),
        .init(x: 340.48, y: 246.09, size: 3, opacity: 0.07),
        .init(x: 16.81, y: 491.55, size: 7, opacity: 0.08),
        .init(x: 49.07, y: 175.79, size: 7, opacity: 0.22),
        .init(x: 172.03, y: 464.61, size: 4, opacity: 0.44),
        .init(x: 139.19, y: 361.63, size: 8, opacity: 0.08),
        .init(x: 75.81, y: 379.86, size: 7, opacity: 0),
        .init(x: 102.16, y: 269.51, size: 7, opacity: 0.51),
        .init(x: 286.45, y: 660.95, size: 6, opacity: 0.05),
        .init(x: 114.71, y: 303.61, size: 6, opacity: 0.27),
        .init(x: 353.67, y: 679.12, size: 7, opacity: 0.17),
        .init(x: 253.04, y: 337, size: 5, opacity: 0.42),
        .init(x: 330.35, y: 275.67, size: 7, opacity: 0.05)
    ]

    @State private var particleShuffleSeed: UInt64 = 0

    private var particles: [AquariumParticle] {
        guard particleShuffleSeed != 0 else { return particlesBase }
        let sorted = particlesBase.enumerated().sorted { a, b in
            (UInt64(a.offset) &* 6364136223846793005 &+ particleShuffleSeed) <
                (UInt64(b.offset) &* 6364136223846793005 &+ particleShuffleSeed)
        }
        return sorted.map(\.element)
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .top) {
                mainGradient
                    .frame(width: w, height: h)
                    .allowsHitTesting(false)

                aquariumLayer(width: w, height: h)

                if let ambience = ambientSceneMood {
                    Rectangle()
                        .fill(ambience.aquariumWaterMultiply)
                        .blendMode(.multiply)
                        .opacity(ambience.aquariumWaterTintOpacity)
                        .frame(width: w, height: h)
                        .allowsHitTesting(false)

                    LinearGradient(
                        colors: [
                            ambience.accent.opacity(ambience.aquariumWashOpacity),
                            Color.clear,
                            ambience.accent.opacity(ambience.aquariumWashOpacity * 0.42)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(width: w, height: h)
                    .blendMode(.softLight)
                    .opacity(reefVisual.softLightBlendOpacity)
                    .allowsHitTesting(false)
                }

                AquariumParticleCanvas(
                    designSize: AquariumDesign.canvas,
                    particles: particles,
                    particleOpacityMultiplier: reefVisual.particleOpacityMultiplier
                )
                    .frame(width: w, height: h)

                VStack(spacing: 0) {
                    dayBadge(width: w, height: h)
                        .padding(.top, (geo.safeAreaInsets.top > 0 ? 16 : 48) + 28)

                    Spacer(minLength: 0)
                        .allowsHitTesting(false)

                    ZStack {
                        TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: false)) { timeline in
                            let t = timeline.date.timeIntervalSinceReferenceDate
                            fishSchoolLayer(width: w, height: h * 0.62, time: t)
                                .frame(maxWidth: .infinity)
                                .padding(.bottom, h * 0.06)
                        }

                        if weekSnapshots.isEmpty {
                            emptyStateBlock(maxWidth: min(w - 48, 320))
                                .allowsHitTesting(false)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    Spacer(minLength: bottomContentInset)
                        .allowsHitTesting(false)
                }
                .frame(width: w, height: h)
            }
            .frame(width: w, height: h)
            .onAppear {
                if particleShuffleSeed == 0 {
                    particleShuffleSeed = UInt64.random(in: 1 ... UInt64.max)
                }
            }
        }
        .ignoresSafeArea()
    }

    private func fishSchoolLayer(width w: CGFloat, height bandH: CGFloat, time t: Double) -> some View {
        let snaps = weekSnapshots
        let n = snaps.count
        let midY = bandH * 0.48
        let radius = min(w * 0.38, 168)

        return ZStack {
            ForEach(Array(snaps.enumerated()), id: \.offset) { idx, snap in
                fishOrb(
                    snap: snap,
                    index: idx,
                    count: max(n, 1),
                    width: w,
                    midY: midY,
                    radius: radius,
                    time: t,
                    onTap: onFishTap
                )
            }
        }
        .frame(height: bandH)
    }

    private func fishOrb(
        snap: ReefMoodSnapshot,
        index i: Int,
        count n: Int,
        width w: CGFloat,
        midY: CGFloat,
        radius: CGFloat,
        time t: Double,
        onTap: ((ReefMoodSnapshot) -> Void)?
    ) -> some View {
        let mood = snap.mood
        let spread = Double.pi * 0.92
        let start = Double.pi * 0.54
        let baseAngle = start + spread * (Double(i) / Double(max(n - 1, 1)))
        let wobble = sin(t * 1.15 + Double(i) * 1.9) * 9 + cos(t * 0.85 + Double(i) * 0.7) * 5
        let bob = sin(t * 1.4 + Double(i)) * 10

        let x = w * 0.5 + CGFloat(cos(baseAngle)) * radius + CGFloat(wobble)
        let y = midY + CGFloat(sin(baseAngle)) * (radius * 0.42) + CGFloat(bob)

        let fontSize = 26 + CGFloat(snap.intensity) * 10
        let tapSide = max(fontSize * 1.25, 44)

        let fish = Text(mood.emoji)
            .font(.system(size: fontSize))
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .shadow(color: mood.glow.opacity(0.85), radius: 9, y: 1)
            .shadow(color: mood.glow.opacity(0.55), radius: 18, y: 2)
            .shadow(color: mood.glow.opacity(0.35), radius: 26)

        return Group {
            if let onTap {
                fish
                    .frame(width: tapSide, height: tapSide)
                    .contentShape(Rectangle())
                    .position(x: x, y: y)
                    .onTapGesture {
                        ReefUISounds.shared.playButtonTap()
                        onTap(snap)
                    }
                    .accessibilityLabel(Text(mood.title))
                    .accessibilityHint(Text("Show mood details"))
                    .accessibilityAddTraits(.isButton)
            } else {
                fish
                    .position(x: x, y: y)
                    .accessibilityLabel(Text(mood.title))
            }
        }
    }

    private var mainGradient: some View {
        LinearGradient(
            stops: reefVisual.mainGradientStops,
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func aquariumLayer(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Image(reefBackdropAssetName)
                .resizable()
                .scaledToFill()
                .brightness(reefVisual.reefPhotoBrightness)
                .frame(width: width, height: height)
                .clipped()
                .overlay {
                    LinearGradient(
                        colors: reefVisual.reefMultiplyColors,
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .blendMode(.multiply)
                    .allowsHitTesting(false)
                }
        }
        .allowsHitTesting(false)
    }

    private func dayBadge(width w: CGFloat, height h: CGFloat) -> some View {
        let ref = AquariumDesign.canvas
        let sx = w / ref.width
        let sy = h / ref.height
        let s = min(sx, sy)
        let badgeW = AquariumDayBadgeDesign.width * sx
        let badgeH = AquariumDayBadgeDesign.height * sy
        let hairline = AquariumDayBadgeDesign.borderWidth * s

        return Text("Day \(currentDay) of \(streakDays)")
            .font(.custom(AquariumFont.regular16, size: 16 * s))
            .kerning(-0.3125)
            .foregroundStyle(Color.white)
            .multilineTextAlignment(.center)
            .lineLimit(1)
            .minimumScaleFactor(0.82)
            .frame(width: badgeW, height: badgeH)
            .background(Color.white.opacity(0.1), in: Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.2), lineWidth: hairline)
            )
            .frame(maxWidth: .infinity)
    }

    private func emptyStateBlock(maxWidth: CGFloat) -> some View {
        VStack(spacing: 16) {
            Text("Your reef is waiting…")
                .font(.custom(AquariumFont.regular20, size: 20))
                .kerning(-0.449219)
                .multilineTextAlignment(.center)
                .foregroundStyle(reefVisual.emptyPrimary)

            Text("Tap + to add your first mood")
                .font(.custom(AquariumFont.regular16, size: 16))
                .kerning(-0.3125)
                .multilineTextAlignment(.center)
                .foregroundStyle(reefVisual.emptySecondary)
        }
        .frame(maxWidth: maxWidth)
    }
}

private struct AquariumParticleCanvas: View {
    let designSize: CGSize
    let particles: [AquariumParticle]
    var particleOpacityMultiplier: Double = 1

    var body: some View {
        Canvas { context, size in
            let sx = size.width / designSize.width
            let sy = size.height / designSize.height
            let ms = min(sx, sy)
            for p in particles {
                let d = p.size * ms
                let cx = p.x * sx
                let cy = p.y * sy
                let r = CGRect(x: cx - d / 2, y: cy - d / 2, width: d, height: d)
                let a = 0.3 * p.opacity * particleOpacityMultiplier
                context.fill(Path(ellipseIn: r), with: .color(Color.white.opacity(a)))
            }
        }
        .allowsHitTesting(false)
    }
}

#Preview("Empty — Deep Water") {
    AquariumHomeView(
        bottomContentInset: 140,
        reefAppearancePreference: .dark,
        reefEnvironmentColorScheme: .dark
    )
}

#Preview("Empty — Light Reef") {
    AquariumHomeView(
        bottomContentInset: 140,
        reefAppearancePreference: .light,
        reefEnvironmentColorScheme: .light
    )
}

#Preview("Empty — Match System (light)") {
    AquariumHomeView(
        bottomContentInset: 140,
        reefAppearancePreference: .system,
        reefEnvironmentColorScheme: .light
    )
}

#Preview("School") {
    AquariumHomeView(
        currentDay: 3,
        weekSnapshots: [
            ReefMoodSnapshot(mood: .calm, note: "", intensity: 2),
            ReefMoodSnapshot(mood: .joy, note: "Hi", intensity: 5),
            ReefMoodSnapshot(mood: .overload, note: "", intensity: 4)
        ],
        onFishTap: { _ in },
        bottomContentInset: 140,
        ambientSceneMood: .joy,
        reefAppearancePreference: .dark,
        reefEnvironmentColorScheme: .dark
    )
}
