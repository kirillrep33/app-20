import SwiftUI

private enum AppFont {
    static let heading = "Inter_24pt-SemiBold"
    static let body = "Inter_18pt-Regular"
    static let button = "Inter_18pt-SemiBold"
}


private enum OnboardingDesign {
    static let canvasSize = CGSize(width: 392.98, height: 852.72)
}


private struct OnboardingMetrics {
    let width: CGFloat
    let height: CGFloat

    private static let ref = OnboardingDesign.canvasSize

    var widthScale: CGFloat {
        min(1, width / Self.ref.width)
    }

    var heightScale: CGFloat {
        min(1, height / Self.ref.height)
    }

    
    var layoutScale: CGFloat {
        min(widthScale, heightScale)
    }

  
    var horizontalPadding: CGFloat {
        if width < Self.ref.width - 1 {
            return max(14, width * 0.045)
        }
        return max(16, 32 * widthScale)
    }

    var contentWidth: CGFloat {
        max(0, width - horizontalPadding * 2)
    }

    func padded(_ designPoints: CGFloat) -> CGFloat {
        max(0, designPoints * layoutScale)
    }

  
    func widthPadded(_ designPoints: CGFloat) -> CGFloat {
        max(0, designPoints * widthScale)
    }

    func font(_ designPoints: CGFloat, minimum: CGFloat = 11) -> CGFloat {
        max(minimum, designPoints * layoutScale)
    }
}


private enum OnboardingVisual {
    static let emojiGlowRadius: CGFloat = 10
    static let primaryButtonShadowRadius: CGFloat = 8
}


private struct OnboardingBackdrop: View {
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        ZStack {
            Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
            LinearGradient(
                colors: [
                    Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255),
                    Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255).opacity(0.2),
                    Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255).opacity(0.2)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            Image("Onboarding 12")
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [
                            Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255).opacity(0.72),
                            Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255).opacity(0.2),
                            Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255).opacity(0.2)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
        .frame(width: width, height: height)
    }
}


private struct ParticleLayer: View {
    let designSize: CGSize
    let particles: [Particle]

    var body: some View {
        Canvas { context, size in
            let sx = size.width / designSize.width
            let sy = size.height / designSize.height
            let minScale = min(sx, sy)
            for particle in particles {
                let d = particle.size * minScale
                let cx = particle.x * sx
                let cy = particle.y * sy
                let rect = CGRect(x: cx - d / 2, y: cy - d / 2, width: d, height: d)
                context.fill(Path(ellipseIn: rect), with: .color(Color.white.opacity(0.3 * particle.opacity)))
            }
        }
        .allowsHitTesting(false)
    }
}

struct OnboardingScreensView: View {
    private let onboardingScreenNumber: Int
    private let onFinished: () -> Void
    @State private var selectedOnboardingScreen: Int

    init(onboardingScreenNumber: Int = 1, onFinished: @escaping () -> Void = {}) {
        self.onboardingScreenNumber = onboardingScreenNumber
        self.onFinished = onFinished
        let clamped = min(max(onboardingScreenNumber, 1), 4)
        _selectedOnboardingScreen = State(initialValue: clamped)
    }

    var body: some View {
        Group {
            switch selectedOnboardingScreen {
            case 1:
                OnboardingFirstScreen(
                    onNext: {
                        selectedOnboardingScreen = min(selectedOnboardingScreen + 1, 4)
                    },
                    onSkip: {
                        selectedOnboardingScreen = 4
                    }
                )
            case 2:
                OnboardingSecondScreen(
                    onNext: {
                        selectedOnboardingScreen = 3
                    },
                    onSkip: {
                        selectedOnboardingScreen = 4
                    }
                )
            case 3:
                OnboardingThirdScreen(
                    onNext: {
                        selectedOnboardingScreen = 4
                    },
                    onSkip: {
                        selectedOnboardingScreen = 4
                    }
                )
            case 4:
                OnboardingFourthScreen(onEnter: onFinished)
            default:
                OnboardingFirstScreen(
                    onNext: {
                        selectedOnboardingScreen = 2
                    },
                    onSkip: {
                        selectedOnboardingScreen = 4
                    }
                )
            }
        }
    }
}

private struct OnboardingFirstScreen: View {
    private let particles: [Particle] = [
        .init(x: 49.25, y: 724.43, size: 5, opacity: 0.12),
        .init(x: 315.19, y: 322.55, size: 6, opacity: 0.03),
        .init(x: 167.1, y: 609.61, size: 5, opacity: 0.6),
        .init(x: 259.75, y: 742.96, size: 7, opacity: 0.17),
        .init(x: 174.69, y: 562.21, size: 7, opacity: 0.09),
        .init(x: 327.61, y: 156.26, size: 4, opacity: 0.33),
        .init(x: 247.56, y: 355.68, size: 8, opacity: 0.72),
        .init(x: 374.49, y: 760.88, size: 5, opacity: 0.13),
        .init(x: 275.03, y: 146.65, size: 7, opacity: 0.0),
        .init(x: 57.27, y: 318.54, size: 6, opacity: 0.22),
        .init(x: 39.5, y: 737.61, size: 5, opacity: 0.3),
        .init(x: 95.65, y: 186.21, size: 6, opacity: 0.06),
        .init(x: 51.92, y: 192.72, size: 8, opacity: 0.66),
        .init(x: 160.61, y: 535.89, size: 3, opacity: 0.56),
        .init(x: 197.02, y: 354.85, size: 5, opacity: 0.01),
        .init(x: 279.72, y: 829.56, size: 5, opacity: 0.08),
        .init(x: 275.08, y: 742.86, size: 5, opacity: 0.01),
        .init(x: 259.51, y: -58.7, size: 5, opacity: 0.31),
        .init(x: 219, y: -23.22, size: 7, opacity: 0.62),
        .init(x: 133.35, y: 609.7, size: 6, opacity: 0.05),
        .init(x: 215.89, y: 25.84, size: 7, opacity: 0.43),
        .init(x: 349.41, y: 931.04, size: 6, opacity: 0.22),
        .init(x: 26.99, y: 95.12, size: 7, opacity: 0.36),
        .init(x: 326.29, y: 748.86, size: 5, opacity: 0.23),
        .init(x: 327.9, y: 554.49, size: 3, opacity: 0.13),
        .init(x: 65.93, y: 505.37, size: 5, opacity: 0.29),
        .init(x: 47.12, y: 668.26, size: 7, opacity: 0.59),
        .init(x: 37.45, y: -39.24, size: 7, opacity: 0.71),
        .init(x: 208.8, y: 602.27, size: 2, opacity: 0.01),
        .init(x: 253.66, y: 644.27, size: 4, opacity: 0.01)
    ]

    let onNext: () -> Void
    let onSkip: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let m = OnboardingMetrics(width: width, height: height)
            let s = m.layoutScale
            let sx = m.widthScale

            ZStack {
                OnboardingBackdrop(width: width, height: height)

                ParticleLayer(designSize: OnboardingDesign.canvasSize, particles: particles)

                VStack {
                    onboardingProgress(scale: s)
                        .padding(.top, m.padded(64))

                    Spacer(minLength: m.padded(8))

                    VStack(spacing: 0) {
                        VStack(spacing: m.padded(15.99)) {
                            Text("Your Mood. Your Reef. Your\nRhythm.")
                                .font(.custom(AppFont.heading, size: m.font(24, minimum: 20)))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white)
                                .kerning(0.0703125)
                                .lineSpacing(m.padded(12))
                                .frame(maxWidth: m.contentWidth, alignment: .center)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("Track emotions through living fish in your personal reef")
                                .font(.custom(AppFont.body, size: m.font(16, minimum: 13)))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Color.white.opacity(0.7))
                                .kerning(-0.3125)
                                .lineSpacing(m.padded(8))
                                .frame(maxWidth: m.contentWidth, alignment: .center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.bottom, m.padded(140))

                        ZStack {
                            emoji("🐠", size: m.font(64, minimum: 44), glow: Color(red: 1, green: 247 / 255, blue: 0), x: -67.49 * sx, y: -110 * s)
                            emoji("🐡", size: m.font(64, minimum: 44), glow: Color(red: 1, green: 128 / 255, blue: 0), x: -2.99 * sx, y: 55 * s, mirrored: true)
                            emoji("🦀", size: m.font(64, minimum: 44), glow: Color(red: 1, green: 85 / 255, blue: 0), x: 57 * sx, y: -40 * s, rotation: 45.93)
                            emoji("🐢", size: m.font(64, minimum: 44), glow: Color(red: 111 / 255, green: 1, blue: 0), x: 74.51 * sx, y: 141 * s)
                            emoji("🪼", size: m.font(64, minimum: 44), glow: Color(red: 47 / 255, green: 0, blue: 1), x: -97.99 * sx, y: 101 * s)
                        }
                        .frame(width: min(OnboardingDesign.canvasSize.width * m.widthScale, m.contentWidth), height: m.padded(320))
                        .offset(y: -m.padded(90))
                    }
                    .offset(y: m.padded(104))

                    Spacer(minLength: m.padded(8))

                    VStack(spacing: m.padded(10)) {
                        Button(action: onNext) {
                            HStack(spacing: m.widthPadded(12)) {
                                Text("Next")
                                    .font(.custom(AppFont.button, size: m.font(18, minimum: 15)))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: m.font(17, minimum: 14), weight: .semibold))
                            }
                            .foregroundStyle(.white)
                            .padding(.vertical, m.padded(18))
                            .padding(.horizontal, m.widthPadded(56))
                            .frame(minWidth: m.widthPadded(185), minHeight: m.padded(62))
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 0, green: 212 / 255, blue: 1), Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Capsule())
                            .shadow(color: Color(red: 0, green: 212 / 255, blue: 1).opacity(0.5), radius: OnboardingVisual.primaryButtonShadowRadius)
                        }
                        .buttonStyle(ReefSoundPlainButtonStyle())

                        Button("Skip", action: onSkip)
                            .font(.custom(AppFont.button, size: m.font(16, minimum: 14)))
                            .foregroundStyle(Color.white.opacity(0.85))
                            .buttonStyle(ReefSoundPlainButtonStyle())
                    }
                    .padding(.bottom, m.padded(64))
                }
                .padding(.horizontal, m.horizontalPadding)
            }
            .frame(width: width, height: height, alignment: .center)
        }
        .ignoresSafeArea()
    }

    private func onboardingProgress(scale s: CGFloat) -> some View {
        let capsuleW = max(36, 48 * s)
        let capsuleH = max(3, 4 * s)
        let spacing = max(6, 8 * s)
        let stackW = max(160, 216 * s)
        return HStack(spacing: spacing) {
            Capsule().fill(Color(red: 0, green: 212 / 255, blue: 1)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
        }
        .frame(width: stackW, height: capsuleH)
    }

    private func emoji(
        _ value: String,
        size: CGFloat,
        glow: Color,
        x: CGFloat,
        y: CGFloat,
        mirrored: Bool = false,
        rotation: Double = 0
    ) -> some View {
        Text(value)
            .font(.system(size: size))
            .shadow(color: glow.opacity(0.6), radius: OnboardingVisual.emojiGlowRadius)
            .scaleEffect(x: mirrored ? -1 : 1, y: 1)
            .rotationEffect(.degrees(rotation))
            .offset(x: x, y: y)
    }
}

private struct OnboardingSecondScreen: View {
    private let particles: [Particle] = [
        .init(x: 270.06, y: 727.04, size: 4, opacity: 0.17),
        .init(x: 127.11, y: 523.52, size: 7, opacity: 0.03),
        .init(x: 91.14, y: 428.02, size: 2, opacity: 0.09),
        .init(x: 290.06, y: 745.79, size: 3, opacity: 0.2),
        .init(x: 244.48, y: 368.69, size: 5, opacity: 0.14),
        .init(x: 112.15, y: 98.33, size: 7, opacity: 0.68),
        .init(x: 177.81, y: 684.57, size: 7, opacity: 0.01),
        .init(x: 240.01, y: 410.68, size: 4, opacity: 0.06),
        .init(x: 246.72, y: 241.33, size: 8, opacity: 0.68),
        .init(x: 8.94, y: 699.05, size: 4, opacity: 0.61),
        .init(x: 3.26, y: 247.42, size: 6, opacity: 0.06),
        .init(x: 279.34, y: 340.23, size: 3, opacity: 0.39),
        .init(x: 367.6, y: 806.96, size: 5, opacity: 0.1),
        .init(x: 193.94, y: 367.25, size: 5, opacity: 0.18),
        .init(x: 259.89, y: 654.7, size: 3, opacity: 0.28),
        .init(x: 31.51, y: 483.92, size: 2, opacity: 0.03),
        .init(x: 92.21, y: 730.56, size: 6, opacity: 0.16),
        .init(x: 305.49, y: 703.62, size: 2, opacity: 0.01),
        .init(x: 188.78, y: 525.37, size: 8, opacity: 0.19),
        .init(x: 391.75, y: 496.93, size: 4, opacity: 0.02),
        .init(x: 255.6, y: 133.82, size: 4, opacity: 0.01),
        .init(x: 52.54, y: 701.18, size: 3, opacity: 0.01),
        .init(x: 363.92, y: 354.68, size: 4, opacity: 0.66),
        .init(x: 257.1, y: 60.98, size: 7, opacity: 0.16),
        .init(x: 165.66, y: 63.12, size: 7, opacity: 0.0),
        .init(x: 225.07, y: 58.78, size: 8, opacity: 0.07),
        .init(x: 61.27, y: 643.62, size: 4, opacity: 0.01),
        .init(x: 211.68, y: 597.56, size: 6, opacity: 0.04),
        .init(x: 154.03, y: 136.19, size: 2, opacity: 0.0),
        .init(x: 183.48, y: 200.42, size: 8, opacity: 0.62)
    ]

    let onNext: () -> Void
    let onSkip: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let m = OnboardingMetrics(width: width, height: height)
            let s = m.layoutScale

            ZStack {
                OnboardingBackdrop(width: width, height: height)

                ParticleLayer(designSize: OnboardingDesign.canvasSize, particles: particles)

                VStack {
                    secondProgress(scale: s)
                        .padding(.top, m.padded(64))

                    Spacer(minLength: m.padded(8))

                    VStack(spacing: m.padded(31.99)) {
                        VStack(spacing: m.padded(15.99)) {
                            Text("Emotions Become Fish")
                                .font(.custom(AppFont.heading, size: m.font(24, minimum: 20)))
                                .kerning(0.0703125)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white)
                                .frame(maxWidth: m.contentWidth, alignment: .center)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("Each day builds your personal reef")
                                .font(.custom(AppFont.body, size: m.font(16, minimum: 13)))
                                .kerning(-0.3125)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Color.white.opacity(0.7))
                                .frame(maxWidth: min(m.widthPadded(265), m.contentWidth), alignment: .center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: m.widthPadded(249.02))

                        ZStack {
                            Text("🐠")
                                .font(.system(size: m.font(128, minimum: 72)))
                                .shadow(color: Color(red: 1, green: 247 / 255, blue: 0).opacity(0.6), radius: OnboardingVisual.emojiGlowRadius)
                        }
                        .frame(width: min(m.widthPadded(329), m.contentWidth), height: m.padded(255.99))
                    }
                    .offset(y: m.padded(24))

                    Spacer(minLength: m.padded(8))

                    VStack(spacing: m.padded(10)) {
                        Button(action: onNext) {
                            HStack(spacing: m.widthPadded(12)) {
                                Text("Next")
                                    .font(.custom(AppFont.button, size: m.font(18, minimum: 15)))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: m.font(17, minimum: 14), weight: .semibold))
                            }
                            .foregroundStyle(.white)
                            .padding(.vertical, m.padded(18))
                            .padding(.horizontal, m.widthPadded(56))
                            .frame(minWidth: m.widthPadded(185), minHeight: m.padded(62))
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 0, green: 212 / 255, blue: 1), Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Capsule())
                            .shadow(color: Color(red: 0, green: 212 / 255, blue: 1).opacity(0.5), radius: OnboardingVisual.primaryButtonShadowRadius)
                        }
                        .buttonStyle(ReefSoundPlainButtonStyle())

                        Button("Skip", action: onSkip)
                            .font(.custom(AppFont.button, size: m.font(16, minimum: 14)))
                            .foregroundStyle(Color.white.opacity(0.85))
                            .buttonStyle(ReefSoundPlainButtonStyle())
                    }
                    .padding(.bottom, m.padded(64))
                }
                .padding(.horizontal, m.horizontalPadding)
            }
            .frame(width: width, height: height, alignment: .center)
        }
        .ignoresSafeArea()
    }

    private func secondProgress(scale s: CGFloat) -> some View {
        let capsuleW = max(36, 48 * s)
        let capsuleH = max(3, 4 * s)
        let spacing = max(6, 8 * s)
        let stackW = max(160, 216 * s)
        return HStack(spacing: spacing) {
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color(red: 0, green: 212 / 255, blue: 1)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
        }
        .frame(width: stackW, height: capsuleH)
    }
}

private struct OnboardingThirdScreen: View {
    private let particles: [Particle] = [
        .init(x: 323.82, y: 242.72, size: 6, opacity: 0.01),
        .init(x: 309.53, y: 112.19, size: 6, opacity: 0.0),
        .init(x: 191.52, y: 298.24, size: 6, opacity: 0.03),
        .init(x: 299.01, y: 842, size: 2, opacity: 0.02),
        .init(x: 0, y: 837.16, size: 7, opacity: 0.06),
        .init(x: 18.41, y: 344.05, size: 6, opacity: 0.68),
        .init(x: 294.82, y: 699.23, size: 7, opacity: 0.29),
        .init(x: 234.29, y: 579.01, size: 2, opacity: 0.75),
        .init(x: 248.18, y: 801.94, size: 3, opacity: 0.04),
        .init(x: 15.39, y: 408.71, size: 8, opacity: 0.73),
        .init(x: 29.31, y: -22.92, size: 8, opacity: 0.79),
        .init(x: 145.86, y: 751.08, size: 5, opacity: 0.06),
        .init(x: 236.84, y: 214, size: 3, opacity: 0.03),
        .init(x: 68.83, y: 685.93, size: 2, opacity: 0.06),
        .init(x: 137.57, y: 360.35, size: 3, opacity: 0.02),
        .init(x: 208.02, y: 131.36, size: 3, opacity: 0.02),
        .init(x: 29.68, y: 674.45, size: 4, opacity: 0.0),
        .init(x: 379.66, y: 853.54, size: 4, opacity: 0.22),
        .init(x: 79.29, y: 560.03, size: 6, opacity: 0.03),
        .init(x: 220.38, y: 76.49, size: 7, opacity: 0.1),
        .init(x: 214.78, y: 671.68, size: 5, opacity: 0.2),
        .init(x: 222.25, y: 407.36, size: 8, opacity: 0.4),
        .init(x: 346.42, y: 313.83, size: 6, opacity: 0.66),
        .init(x: 160.67, y: 386.69, size: 5, opacity: 0.01),
        .init(x: 134.19, y: 151.06, size: 3, opacity: 0.13),
        .init(x: 187.58, y: 299, size: 2, opacity: 0.01),
        .init(x: 221.79, y: 884.75, size: 3, opacity: 0.14),
        .init(x: 40.87, y: 665.32, size: 2, opacity: 0.11),
        .init(x: 330.97, y: 383.64, size: 3, opacity: 0.34),
        .init(x: 124.67, y: -53.68, size: 4, opacity: 0.66)
    ]

    let onNext: () -> Void
    let onSkip: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let m = OnboardingMetrics(width: width, height: height)
            let s = m.layoutScale
            let sx = m.widthScale

            ZStack {
                OnboardingBackdrop(width: width, height: height)

                ParticleLayer(designSize: OnboardingDesign.canvasSize, particles: particles)

                VStack {
                    thirdProgress(scale: s).padding(.top, m.padded(64))
                    Spacer(minLength: m.padded(8))

                    VStack(spacing: m.padded(31.99)) {
                        VStack(spacing: m.padded(15.99)) {
                            Text("Log Your Mood in Seconds")
                                .font(.custom(AppFont.heading, size: m.font(24, minimum: 20)))
                                .kerning(0.0703125)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white)
                                .frame(maxWidth: min(m.widthPadded(310), m.contentWidth), alignment: .center)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("Tap, select, and watch your fish come alive")
                                .font(.custom(AppFont.body, size: m.font(16, minimum: 13)))
                                .kerning(-0.3125)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Color.white.opacity(0.7))
                                .frame(maxWidth: min(m.widthPadded(313), m.contentWidth), alignment: .center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: m.widthPadded(309.68))

                        ZStack {
                            HStack(spacing: m.widthPadded(16)) {
                                moodTile("🐠", bg: Color(red: 1, green: 200 / 255, blue: 87 / 255).opacity(0.2), glow: Color(red: 1, green: 247 / 255, blue: 0), layoutS: s, widthS: sx)
                                moodTile("🐡", bg: Color(red: 1, green: 107 / 255, blue: 129 / 255).opacity(0.2), glow: Color(red: 1, green: 128 / 255, blue: 0), layoutS: s, widthS: sx)
                                moodTile("🐬", bg: Color(red: 0, green: 212 / 255, blue: 1).opacity(0.2), glow: .clear, layoutS: s, widthS: sx)
                                moodTile("🐙", bg: Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255).opacity(0.2), glow: Color(red: 1, green: 0, blue: 4 / 255), layoutS: s, widthS: sx)
                            }
                            .offset(y: -m.padded(43.13))

                            HStack(spacing: m.widthPadded(16)) {
                                moodTile("🦈", bg: Color(red: 99 / 255, green: 102 / 255, blue: 241 / 255).opacity(0.2), glow: Color(red: 0, green: 119 / 255, blue: 1), layoutS: s, widthS: sx)
                                moodTile("🐢", bg: Color(red: 16 / 255, green: 185 / 255, blue: 129 / 255).opacity(0.2), glow: Color(red: 111 / 255, green: 1, blue: 0), layoutS: s, widthS: sx)
                                moodTile("🦀", bg: Color(red: 239 / 255, green: 68 / 255, blue: 68 / 255).opacity(0.2), glow: Color(red: 1, green: 85 / 255, blue: 0), layoutS: s, widthS: sx)
                                moodTile("🪼", bg: Color(red: 167 / 255, green: 139 / 255, blue: 250 / 255).opacity(0.2), glow: Color(red: 47 / 255, green: 0, blue: 1), layoutS: s, widthS: sx)
                            }
                            .offset(y: m.padded(43.13))
                        }
                        .frame(width: min(m.widthPadded(329), m.contentWidth), height: m.padded(156.51))
                    }
                    .offset(y: m.padded(24))

                    Spacer(minLength: m.padded(8))

                    VStack(spacing: m.padded(10)) {
                        Button(action: onNext) {
                            HStack(spacing: m.widthPadded(12)) {
                                Text("Next").font(.custom(AppFont.button, size: m.font(18, minimum: 15)))
                                Image(systemName: "arrow.right").font(.system(size: m.font(17, minimum: 14), weight: .semibold))
                            }
                            .foregroundStyle(.white)
                            .padding(.vertical, m.padded(18))
                            .padding(.horizontal, m.widthPadded(56))
                            .frame(minWidth: m.widthPadded(185), minHeight: m.padded(62))
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 0, green: 212 / 255, blue: 1), Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Capsule())
                            .shadow(color: Color(red: 0, green: 212 / 255, blue: 1).opacity(0.5), radius: OnboardingVisual.primaryButtonShadowRadius)
                        }
                        .buttonStyle(ReefSoundPlainButtonStyle())

                        Button("Skip", action: onSkip)
                            .font(.custom(AppFont.button, size: m.font(16, minimum: 14)))
                            .foregroundStyle(Color.white.opacity(0.85))
                            .buttonStyle(ReefSoundPlainButtonStyle())
                    }
                    .padding(.bottom, m.padded(64))
                }
                .padding(.horizontal, m.horizontalPadding)
            }
            .frame(width: width, height: height)
        }
        .ignoresSafeArea()
    }

    private func moodTile(_ emoji: String, bg: Color, glow: Color, layoutS: CGFloat, widthS: CGFloat) -> some View {
        let corner = max(14, 24 * widthS)
        let tile = max(52, 70.26 * widthS)
        let stroke = max(0.5, 0.63 * layoutS)
        return RoundedRectangle(cornerRadius: corner)
            .foregroundStyle(bg)
            .frame(width: tile, height: tile)
            .overlay(
                RoundedRectangle(cornerRadius: corner)
                    .stroke(Color.white.opacity(0.1), lineWidth: stroke)
            )
            .overlay(
                Text(emoji)
                    .font(.system(size: max(28, 40 * widthS)))
                    .kerning(-0.3125)
                    .shadow(color: glow.opacity(0.6), radius: OnboardingVisual.emojiGlowRadius)
            )
    }

    private func thirdProgress(scale s: CGFloat) -> some View {
        let capsuleW = max(36, 48 * s)
        let capsuleH = max(3, 4 * s)
        let spacing = max(6, 8 * s)
        let stackW = max(160, 216 * s)
        return HStack(spacing: spacing) {
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color(red: 0, green: 212 / 255, blue: 1)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
        }
        .frame(width: stackW, height: capsuleH)
    }
}

private struct OnboardingFourthScreen: View {
    private let particles: [Particle] = [
        .init(x: 280.05, y: 123.03, size: 5, opacity: 0.31),
        .init(x: 350.26, y: 211.72, size: 3, opacity: 0.09),
        .init(x: 87.27, y: 26.85, size: 5, opacity: 0.01),
        .init(x: 352.6, y: 403.85, size: 3, opacity: 0.04),
        .init(x: 168.12, y: 850.62, size: 3, opacity: 0.06),
        .init(x: 135.78, y: 678.11, size: 8, opacity: 0.78),
        .init(x: 306.73, y: 12.16, size: 7, opacity: 0.52),
        .init(x: 106.23, y: 359.31, size: 5, opacity: 0.31),
        .init(x: 123.86, y: 97.47, size: 4, opacity: 0.33),
        .init(x: 196.28, y: 162.95, size: 4, opacity: 0.51),
        .init(x: 344.01, y: 120.54, size: 8, opacity: 0.37),
        .init(x: 82.86, y: 374.79, size: 7, opacity: 0.03),
        .init(x: 148.89, y: 9.68, size: 7, opacity: 0.01),
        .init(x: 131.41, y: -13.59, size: 4, opacity: 0.79),
        .init(x: 212.78, y: 582.94, size: 4, opacity: 0.03),
        .init(x: 37.67, y: 685.02, size: 5, opacity: 0.23),
        .init(x: 67.02, y: 476.08, size: 5, opacity: 0.17),
        .init(x: 199.64, y: 37.58, size: 3, opacity: 0.74),
        .init(x: 116.2, y: 110.41, size: 6, opacity: 0.0),
        .init(x: 183.72, y: 802.72, size: 4, opacity: 0.66),
        .init(x: 350.52, y: 744.12, size: 3, opacity: 0.39),
        .init(x: 389.25, y: 722.62, size: 6, opacity: 0.25),
        .init(x: 261.97, y: 118.84, size: 8, opacity: 0.79),
        .init(x: 385.13, y: 355.48, size: 3, opacity: 0.31),
        .init(x: 67.42, y: 467.03, size: 8, opacity: 0.58),
        .init(x: 173.26, y: 369.64, size: 6, opacity: 0.24),
        .init(x: 34.45, y: 369.84, size: 6, opacity: 0.74),
        .init(x: 147.57, y: 785.79, size: 6, opacity: 0.74),
        .init(x: 305.33, y: 14.38, size: 3, opacity: 0.31),
        .init(x: 269.47, y: 418.34, size: 4, opacity: 0.46)
    ]

    let onEnter: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let m = OnboardingMetrics(width: width, height: height)
            let s = m.layoutScale

            ZStack {
                OnboardingBackdrop(width: width, height: height)

                ParticleLayer(designSize: OnboardingDesign.canvasSize, particles: particles)

                VStack {
                    fourthProgress(scale: s).padding(.top, m.padded(64))
                    Spacer(minLength: m.padded(8))

                    VStack(spacing: m.padded(31.99)) {
                        VStack(spacing: m.padded(15.99)) {
                            Text("Enter Your Reef")
                                .font(.custom(AppFont.heading, size: m.font(24, minimum: 20)))
                                .kerning(0.0703125)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white)
                                .frame(maxWidth: min(m.widthPadded(181), m.contentWidth), alignment: .center)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("Start your emotional journey today")
                                .font(.custom(AppFont.body, size: m.font(16, minimum: 13)))
                                .kerning(-0.3125)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Color.white.opacity(0.7))
                                .frame(maxWidth: min(m.widthPadded(252), m.contentWidth), alignment: .center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: m.widthPadded(249.6))

                        VStack(spacing: m.padded(24)) {
                            Text("Optional: Enable notifications to track your mood")
                                .font(.custom(AppFont.body, size: m.font(16, minimum: 13)))
                                .kerning(-0.3125)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Color.white.opacity(0.7))
                                .frame(maxWidth: min(m.widthPadded(329), m.contentWidth), alignment: .center)
                                .fixedSize(horizontal: false, vertical: true)

                            Button(action: requestNotificationsFromOnboarding) {
                                Text("Enable Notifications")
                                    .font(.custom(AppFont.button, size: m.font(16, minimum: 14)))
                                    .kerning(-0.3125)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, m.widthPadded(20))
                                    .frame(minWidth: m.widthPadded(217.13), minHeight: m.padded(49.25))
                                    .background(Color.white.opacity(0.1))
                                    .overlay(
                                        Capsule()
                                            .stroke(Color.white.opacity(0.2), lineWidth: max(0.5, 0.63 * s))
                                    )
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(ReefSoundPlainButtonStyle())
                        }
                        .frame(width: min(m.widthPadded(329), m.contentWidth))
                    }
                    .offset(y: m.padded(24))

                    Spacer(minLength: m.padded(8))

                    Button(action: onEnter) {
                        HStack(spacing: m.widthPadded(12)) {
                            Text("Enter Your Reef")
                                .font(.custom(AppFont.button, size: m.font(18, minimum: 15)))
                            Image(systemName: "arrow.right")
                                .font(.system(size: m.font(17, minimum: 14), weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .padding(.vertical, m.padded(18))
                        .padding(.horizontal, m.widthPadded(56))
                        .frame(minWidth: m.widthPadded(245.41), minHeight: m.padded(62))
                        .background(
                            LinearGradient(
                                colors: [Color(red: 0, green: 212 / 255, blue: 1), Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Capsule())
                        .shadow(color: Color(red: 0, green: 212 / 255, blue: 1).opacity(0.5), radius: OnboardingVisual.primaryButtonShadowRadius)
                    }
                    .buttonStyle(ReefSoundPlainButtonStyle())
                    .padding(.bottom, m.padded(64))
                }
                .padding(.horizontal, m.horizontalPadding)
            }
            .frame(width: width, height: height)
        }
        .ignoresSafeArea()
    }

    private func requestNotificationsFromOnboarding() {
        ReefNotificationScheduler.shared.requestAuthorization { _ in
            ReefNotificationScheduler.shared.rescheduleFromSavedPrefs()
        }
    }

    private func fourthProgress(scale s: CGFloat) -> some View {
        let capsuleW = max(36, 48 * s)
        let capsuleH = max(3, 4 * s)
        let spacing = max(6, 8 * s)
        let stackW = max(160, 216 * s)
        return HStack(spacing: spacing) {
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color.white.opacity(0.3)).frame(width: capsuleW, height: capsuleH)
            Capsule().fill(Color(red: 0, green: 212 / 255, blue: 1)).frame(width: capsuleW, height: capsuleH)
        }
        .frame(width: stackW, height: capsuleH)
    }
}

private struct OnboardingPlaceholderScreen: View {
    let title: String
    let onBack: () -> Void
    let onNext: () -> Void

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 24) {
                Text(title)
                    .font(.custom(AppFont.heading, size: 24))
                    .foregroundStyle(.white)

                HStack(spacing: 16) {
                    Button {
                        ReefUISounds.shared.playButtonTap()
                        onBack()
                    } label: {
                        Text("Back")
                            .font(.custom(AppFont.button, size: 16))
                    }
                    .buttonStyle(.bordered)

                    Button {
                        ReefUISounds.shared.playButtonTap()
                        onNext()
                    } label: {
                        Text("Next")
                            .font(.custom(AppFont.button, size: 16))
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
    }
}

private struct Particle {
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let opacity: Double
}

#Preview {
    OnboardingScreensView()
}
