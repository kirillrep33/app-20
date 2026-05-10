import SwiftUI


private enum MeditationDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let contentWidth: CGFloat = 345
    static let horizontalInset: CGFloat = 23.99
    static let blockTop: CGFloat = 226.76
    static let pillBorder: CGFloat = 0.629776
    static let reefImage = "Onboarding 12"
    static let navy = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
    static let tealTint = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violetTint = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
}

private enum MeditationFont {
    static let semi20 = "Inter_24pt-SemiBold"
    static let semi16 = "Inter_18pt-SemiBold"
    static let regular16 = "Inter_18pt-Regular"
}

private enum MeditationPalette {
    static let cyan = Color(red: 0, green: 212 / 255, blue: 1)
    static let teal = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let subtitle = Color.white.opacity(0.7)
    static let durationLabel = Color.white.opacity(0.5)
    static let pillInactiveFill = Color.white.opacity(0.05)
    static let pillInactiveBorder = Color.white.opacity(0.2)
    static let pillInactiveText = Color.white.opacity(0.7)
    static let particleBase = Color.white.opacity(0.3)
}

private struct MeditationParticleSpec: Identifiable {
    let id: Int
    let left: CGFloat
    let top: CGFloat
    let size: CGFloat
    let opacity: CGFloat
}


private let meditationParticleSpecs: [MeditationParticleSpec] = [
    MeditationParticleSpec(id: 0, left: 72.05, top: 27.91, size: 4, opacity: 0.05),
    MeditationParticleSpec(id: 1, left: 224.74, top: 146.89, size: 7, opacity: 0.13),
    MeditationParticleSpec(id: 2, left: 112.49, top: 516.74, size: 5, opacity: 0.12),
    MeditationParticleSpec(id: 3, left: 157.91, top: 216.97, size: 7, opacity: 0.32),
    MeditationParticleSpec(id: 4, left: 190.21, top: 70.27, size: 8, opacity: 0.01)
]

struct MeditationModeView: View {
    var bottomContentInset: CGFloat = 140

    @State private var selectedMinutes: Int = 5
    @State private var activeSessionMinutes: Int?

    private let durations: [(minutes: Int, widthRef: CGFloat)] = [
        (3, 91.18),
        (5, 91.08),
        (10, 98.98)
    ]

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / MeditationDesign.refWidth
            let sy = geo.size.height / MeditationDesign.refHeight
            let s = min(sx, sy)

            ZStack(alignment: .top) {
                meditationBackground(width: geo.size.width, height: geo.size.height)

                particleField(width: geo.size.width, height: geo.size.height, sx: sx, sy: sy, s: s)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        mainColumn(sx: sx, sy: sy, s: s)
                            .frame(width: MeditationDesign.contentWidth * sx)
                            .padding(.top, geo.safeAreaInsets.top + MeditationDesign.blockTop * sy)

                        Spacer(minLength: bottomContentInset)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, MeditationDesign.horizontalInset * sx)
                }

                if let mins = activeSessionMinutes {
                    MeditationActiveView(
                        durationMinutes: mins,
                        onDismiss: { activeSessionMinutes = nil },
                        bottomContentInset: bottomContentInset,
                        safeAreaTop: geo.safeAreaInsets.top
                    )
                    .transition(.opacity)
                    .zIndex(20)
                }
            }
            .animation(.easeOut(duration: 0.25), value: activeSessionMinutes)
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }

    private func meditationBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            MeditationDesign.navy

            LinearGradient(
                stops: [
                    .init(color: MeditationDesign.navy, location: 0),
                    .init(color: MeditationDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: MeditationDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(MeditationDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: MeditationDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: MeditationDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: MeditationDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: MeditationDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: MeditationDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: MeditationDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }

    private func particleField(width: CGFloat, height: CGFloat, sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(meditationParticleSpecs) { spec in
                Circle()
                    .fill(MeditationPalette.particleBase.opacity(spec.opacity))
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

    private func mainColumn(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let titleToSubtitle: CGFloat = (61.98 - 29.99) * sy
        let subtitleToDuration: CGFloat = (141.97 - 61.98 - 48) * sy
        let durationToCTA: CGFloat = (263.21 - 141.97 - 89.24) * sy
        let pillGap: CGFloat = 15.99 * sx
        let rowHPadding: CGFloat = 15.89 * sx

        return VStack(spacing: 0) {
            Text("Meditation Mode")
                .font(.custom(MeditationFont.semi20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            Spacer().frame(height: titleToSubtitle)

            Text("Find your calm through guided breathing with gentle fish animations")
                .font(.custom(MeditationFont.regular16, size: 16 * s))
                .kerning(-0.3125)
                .foregroundStyle(MeditationPalette.subtitle)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Spacer().frame(height: subtitleToDuration)

            VStack(spacing: 15.99 * sy) {
                Text("Select Duration")
                    .font(.custom(MeditationFont.regular16, size: 16 * s))
                    .kerning(-0.3125)
                    .foregroundStyle(MeditationPalette.durationLabel)
                    .frame(maxWidth: .infinity)

                HStack(spacing: pillGap) {
                    ForEach(durations, id: \.minutes) { item in
                        durationButton(
                            minutes: item.minutes,
                            width: item.widthRef * sx,
                            height: 49.25 * sy,
                            sx: sx,
                            sy: sy,
                            s: s,
                            selected: selectedMinutes == item.minutes
                        ) {
                            selectedMinutes = item.minutes
                        }
                    }
                }
                .padding(.horizontal, rowHPadding)
            }

            Spacer().frame(height: durationToCTA)

            startMeditationButton(sx: sx, sy: sy, s: s, onStart: {
                activeSessionMinutes = selectedMinutes
            })
        }
    }

    private func durationButton(
        minutes: Int,
        width: CGFloat,
        height: CGFloat,
        sx: CGFloat,
        sy: CGFloat,
        s: CGFloat,
        selected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text("\(minutes) min")
                .font(.custom(MeditationFont.semi16, size: 16 * s))
                .kerning(-0.3125)
                .foregroundStyle(selected ? MeditationPalette.cyan : MeditationPalette.pillInactiveText)
                .frame(width: width, height: height)
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
        .background(
            Capsule()
                .fill(selected ? MeditationPalette.cyan.opacity(0.2) : MeditationPalette.pillInactiveFill)
        )
        .overlay(
            Capsule()
                .stroke(selected ? MeditationPalette.cyan : MeditationPalette.pillInactiveBorder, lineWidth: MeditationDesign.pillBorder)
        )
    }

    private func startMeditationButton(sx: CGFloat, sy: CGFloat, s: CGFloat, onStart: @escaping () -> Void) -> some View {
        HStack {
            Spacer(minLength: 0)
            Button(action: onStart) {
                HStack(spacing: 12 * sx) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 17 * s, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 23.99 * s, height: 23.99 * s)

                    Text("Start Meditation")
                        .font(.custom(MeditationFont.semi16, size: 16 * s))
                        .kerning(-0.3125)
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 47.99 * sx)
                .padding(.vertical, 16 * sy)
                .frame(width: 254.79 * sx, height: 55.98 * sy)
                .background(
                    LinearGradient(
                        colors: [MeditationPalette.cyan, MeditationPalette.teal],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Capsule())
                .shadow(color: MeditationPalette.cyan.opacity(0.5), radius: 15 * s, y: 0)
            }
            .buttonStyle(ReefSoundPlainButtonStyle())
            Spacer(minLength: 0)
        }
    }
}

#Preview {
    MeditationModeView(bottomContentInset: 200)
}
