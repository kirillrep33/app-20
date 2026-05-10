import SwiftUI

private enum MoodDetailFont {
    static let semi18 = "Inter_18pt-SemiBold"
    static let regular18 = "Inter_18pt-Regular"
}

private enum MoodDetailPalette {
    static let teal = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violet = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
 
    static let intensityGold = Color(red: 1, green: 200 / 255, blue: 87 / 255)
}

private struct MoodDetailParticle {
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let opacity: Double
}


struct MoodFishDetailOverlay: View {
    let snapshot: ReefMoodSnapshot
    let onDismiss: () -> Void

    private let reefImageName = "Container-11"

    private let particles: [MoodDetailParticle] = [
        .init(x: 341.77, y: 581.87, size: 5, opacity: 0.05),
        .init(x: 310.95, y: -8.95, size: 5, opacity: 0.8),
        .init(x: 355.81, y: 621.61, size: 7, opacity: 0.75),
        .init(x: 153.03, y: 466.64, size: 4, opacity: 0.16),
        .init(x: 282.04, y: -38.01, size: 8, opacity: 0.35),
        .init(x: 369.38, y: 239.17, size: 3, opacity: 0.35),
        .init(x: 71.32, y: 531.24, size: 7, opacity: 0.4),
        .init(x: 299.02, y: 474.36, size: 4, opacity: 0.66),
        .init(x: 92.49, y: 465.11, size: 7, opacity: 0.17),
        .init(x: 247.13, y: 391.38, size: 8, opacity: 0.47),
        .init(x: 55.07, y: 707.8, size: 7, opacity: 0.6),
        .init(x: 2.9, y: 261.2, size: 4, opacity: 0.01),
        .init(x: 167.05, y: 63.1, size: 2, opacity: 0.04),
        .init(x: 279.13, y: 202.13, size: 6, opacity: 0.01),
        .init(x: 85.6, y: 366.72, size: 3, opacity: 0.2),
        .init(x: 23.16, y: 406.36, size: 5, opacity: 0.1),
        .init(x: 106.11, y: 650.33, size: 5, opacity: 0.06),
        .init(x: 117.58, y: 376.81, size: 6, opacity: 0.07),
        .init(x: 111.69, y: 379.21, size: 4, opacity: 0.4),
        .init(x: 385.43, y: 378.19, size: 8, opacity: 0.2),
        .init(x: 290.93, y: 499.51, size: 3, opacity: 0.79),
        .init(x: 64.21, y: 733, size: 8, opacity: 0.04),
        .init(x: 86.13, y: 749.94, size: 7, opacity: 0.38),
        .init(x: 308.33, y: 21.9, size: 3, opacity: 0.64),
        .init(x: 11.45, y: 344.45, size: 2, opacity: 0.19),
        .init(x: 75.91, y: 288.63, size: 7, opacity: 0.04),
        .init(x: 9.59, y: 101.01, size: 6, opacity: 0.2),
        .init(x: 42.34, y: 155.05, size: 5, opacity: 0.01),
        .init(x: 260.37, y: 350.97, size: 2, opacity: 0.2),
        .init(x: 84.17, y: 328.56, size: 5, opacity: 0.02),
        .init(x: 363.19, y: -34.89, size: 8, opacity: 0.4),
        .init(x: 272.45, y: 95.12, size: 8, opacity: 0.11),
        .init(x: 220.86, y: 773.55, size: 2, opacity: 0.46),
        .init(x: 264.57, y: 189.78, size: 3, opacity: 0.14),
        .init(x: 269.75, y: 751.06, size: 5, opacity: 0.13),
        .init(x: 165.47, y: 755.43, size: 6, opacity: 0.01),
        .init(x: 296.9, y: 87.55, size: 7, opacity: 0.65),
        .init(x: 117.15, y: 194.35, size: 7, opacity: 0.27),
        .init(x: 236.54, y: 588.95, size: 3, opacity: 0.02)
    ]

    private let designCanvas = CGSize(width: 392.98, height: 772.72)
    private let cardWidth: CGFloat = 195.4
    private let cardHeight: CGFloat = 268.2
    private let cardCorner: CGFloat = 24
    private let cardPad: CGFloat = 32.6204

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .top) {
                scenicLayer(width: w, height: h)

                Color(red: 0, green: 3 / 255, blue: 94 / 255)
                    .opacity(0.83)
                    .frame(width: w, height: h)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        ReefUISounds.shared.playButtonTap()
                        onDismiss()
                    }

                VStack(spacing: 0) {
                    Spacer(minLength: 0)

                    HStack {
                        Spacer(minLength: 0)
                        moodCard
                        Spacer(minLength: 0)
                    }

                    Spacer(minLength: 0)
                }
                .frame(width: w, height: h)
                .allowsHitTesting(true)
            }
            .frame(width: w, height: h)
        }
    }

    private func scenicLayer(width: CGFloat, height: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            mainGradient
                .frame(width: width, height: height)

            aquariumLayer(width: width, height: height)

            MoodDetailParticleCanvas(designSize: designCanvas, particles: particles)
                .frame(width: width, height: height)

            Text(snapshot.mood.emoji)
                .font(.system(size: 64))
                .lineLimit(1)
                .shadow(color: snapshot.mood.glow.opacity(0.6), radius: 12)
                .position(x: width * 0.31, y: height * 0.365)
        }
        .allowsHitTesting(false)
    }

    private var mainGradient: some View {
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

    private func aquariumLayer(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Image(reefImageName)
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipped()
                .overlay {
                    LinearGradient(
                        colors: [
                            Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255),
                            MoodDetailPalette.teal.opacity(0.1),
                            MoodDetailPalette.violet.opacity(0.1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .blendMode(.multiply)
                    .allowsHitTesting(false)
                }
        }
    }

    private var moodCard: some View {
        let m = snapshot.mood
        let level = min(5, max(1, snapshot.intensity))

        return VStack(spacing: 0) {
            Text(m.emoji)
                .font(.system(size: 64))
                .lineLimit(1)
                .shadow(color: m.glow.opacity(0.6), radius: 12)
                .padding(.bottom, 10)

            Text(m.title)
                .font(.custom(MoodDetailFont.semi18, size: 18))
                .kerning(-0.439453)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)

            Text(snapshot.detailSubtitle)
                .font(.custom(MoodDetailFont.regular18, size: 16))
                .kerning(-0.3125)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, 10)

            Spacer(minLength: 18)

            HStack(alignment: .center, spacing: 7.99) {
                Text("Intensity:")
                    .font(.custom(MoodDetailFont.regular18, size: 16))
                    .kerning(-0.3125)
                    .foregroundStyle(.white.opacity(0.5))

                HStack(alignment: .center, spacing: 4) {
                    ForEach(1 ... 5, id: \.self) { i in
                        Circle()
                            .fill(i <= level ? MoodDetailPalette.intensityGold : Color.white.opacity(0.18))
                            .frame(width: 7.99, height: 7.99)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 24)
        }
        .padding(.top, cardPad)
        .padding(.horizontal, cardPad)
        .padding(.bottom, cardPad + 0.63)
        .frame(width: cardWidth, height: cardHeight)
        .background(Color.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: cardCorner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cardCorner, style: .continuous)
                .stroke(Color.white.opacity(0.2), lineWidth: 0.63)
        )
    }
}

private struct MoodDetailParticleCanvas: View {
    let designSize: CGSize
    let particles: [MoodDetailParticle]

    var body: some View {
        Canvas { context, size in
            let sx = size.width / designSize.width
            let sy = size.height / designSize.height
            for p in particles {
                let d = p.size * min(sx, sy)
                let cx = p.x * sx
                let cy = p.y * sy
                let r = CGRect(x: cx - d / 2, y: cy - d / 2, width: d, height: d)
                context.fill(Path(ellipseIn: r), with: .color(Color.white.opacity(0.3 * p.opacity)))
            }
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    MoodFishDetailOverlay(
        snapshot: ReefMoodSnapshot(mood: .calm, note: "", intensity: 5),
        onDismiss: {}
    )
    .frame(height: 700)
}
