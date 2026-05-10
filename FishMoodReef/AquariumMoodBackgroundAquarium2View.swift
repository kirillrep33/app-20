import SwiftUI



private enum ReefChromeLayout {
    static let tabBarOuterHeight: CGFloat = 79.99
}

private enum AquariumSharedColors {
    static let teal = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violet = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
    static let pink = Color(red: 255 / 255, green: 107 / 255, blue: 129 / 255)
    static let rayCyan = Color(red: 0, green: 212 / 255, blue: 1)
   
    static let rayWarm = Color(red: 1, green: 248 / 255, blue: 220 / 255)
    
    static let rayGold = Color(red: 1, green: 236 / 255, blue: 200 / 255)
}

private extension Color {
    static func aquariumDeepened(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, factor: CGFloat = 0.9) -> Color {
        Color(red: (r / 255) * factor, green: (g / 255) * factor, blue: (b / 255) * factor)
    }
}


private struct AquariumBackdropShell<G: View, R: View>: View {
    var additionalBottomInset: CGFloat = 0
    private let gradient: G
    private let reefBuilder: (CGFloat, CGFloat) -> R

    init(
        additionalBottomInset: CGFloat = 0,
        @ViewBuilder gradient: () -> G,
        reef: @escaping (CGFloat, CGFloat) -> R
    ) {
        self.additionalBottomInset = additionalBottomInset
        self.gradient = gradient()
        self.reefBuilder = reef
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let bottomReserve =
                geo.safeAreaInsets.bottom + ReefChromeLayout.tabBarOuterHeight + additionalBottomInset
            let reefH = max(0, h - bottomReserve)

            ZStack(alignment: .top) {
                gradient.frame(width: w, height: h)
                reefBuilder(w, reefH).frame(width: w, height: reefH, alignment: .top)
            }
            .frame(width: w, height: h)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}



private func mood1MainGradient() -> LinearGradient {
    LinearGradient(
        stops: [
            .init(color: .aquariumDeepened(10, 37, 64), location: 0),
            .init(color: .aquariumDeepened(9, 35, 60), location: 0.0714),
            .init(color: .aquariumDeepened(8, 33, 57), location: 0.1429),
            .init(color: .aquariumDeepened(8, 30, 53), location: 0.2143),
            .init(color: .aquariumDeepened(7, 28, 49), location: 0.2857),
            .init(color: .aquariumDeepened(6, 26, 46), location: 0.3571),
            .init(color: .aquariumDeepened(6, 24, 42), location: 0.4286),
            .init(color: .aquariumDeepened(5, 22, 39), location: 0.5),
            .init(color: .aquariumDeepened(6, 24, 42), location: 0.5714),
            .init(color: .aquariumDeepened(6, 26, 46), location: 0.6429),
            .init(color: .aquariumDeepened(7, 28, 49), location: 0.7143),
            .init(color: .aquariumDeepened(8, 30, 53), location: 0.7857),
            .init(color: .aquariumDeepened(8, 33, 57), location: 0.8571),
            .init(color: .aquariumDeepened(9, 35, 60), location: 0.9286),
            .init(color: .aquariumDeepened(10, 37, 64), location: 1)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

private func mood1ReefComposite(width: CGFloat, height: CGFloat) -> some View {
    Image("Container-11")
        .resizable()
        .scaledToFill()
        .brightness(-0.055)
        .frame(width: width, height: height, alignment: .top)
        .clipped()
        .overlay {
            LinearGradient(
                stops: [
                    .init(color: Color(red: 8 / 255, green: 28 / 255, blue: 52 / 255).opacity(0.12), location: 0),
                    .init(color: Color(red: 8 / 255, green: 28 / 255, blue: 52 / 255).opacity(0.18), location: 0.38),
                    .init(color: Color(red: 4 / 255, green: 16 / 255, blue: 30 / 255).opacity(0.32), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .blendMode(.multiply)
        }
        .overlay {
            LinearGradient(
                stops: [
                    .init(color: Color.clear, location: 0),
                    .init(color: Color.clear, location: 0.4),
                    .init(color: AquariumSharedColors.teal.opacity(0.11), location: 0.56),
                    .init(color: AquariumSharedColors.violet.opacity(0.11), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .blendMode(.normal)
        }
}


struct AquariumMoodBackgroundAquarium2View: View {
    var additionalBottomInset: CGFloat = 0

    var body: some View {
        AquariumBackdropShell(additionalBottomInset: additionalBottomInset, gradient: mood1MainGradient) { w, h in
            mood1ReefComposite(width: w, height: h)
        }
    }
}


private func mood2MainGradient() -> LinearGradient {
    let f: CGFloat = 0.78
    return LinearGradient(
        stops: [
            .init(color: .aquariumDeepened(10, 37, 64, factor: f), location: 0),
            .init(color: .aquariumDeepened(9, 35, 60, factor: f), location: 0.0714),
            .init(color: .aquariumDeepened(8, 33, 57, factor: f), location: 0.1429),
            .init(color: .aquariumDeepened(8, 30, 53, factor: f), location: 0.2143),
            .init(color: .aquariumDeepened(7, 28, 49, factor: f), location: 0.2857),
            .init(color: .aquariumDeepened(6, 26, 46, factor: f), location: 0.3571),
            .init(color: .aquariumDeepened(6, 24, 42, factor: f), location: 0.4286),
            .init(color: .aquariumDeepened(5, 22, 39, factor: f), location: 0.5),
            .init(color: .aquariumDeepened(6, 24, 42, factor: f), location: 0.5714),
            .init(color: .aquariumDeepened(6, 26, 46, factor: f), location: 0.6429),
            .init(color: .aquariumDeepened(7, 28, 49, factor: f), location: 0.7143),
            .init(color: .aquariumDeepened(8, 30, 53, factor: f), location: 0.7857),
            .init(color: .aquariumDeepened(8, 33, 57, factor: f), location: 0.8571),
            .init(color: .aquariumDeepened(9, 35, 60, factor: f), location: 0.9286),
            .init(color: .aquariumDeepened(10, 37, 64, factor: f), location: 1)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

private struct Mood2Bubble {
    let ux: CGFloat
    let uy: CGFloat
    let diameter: CGFloat
    let opacity: Double
}

private let mood2Bubbles: [Mood2Bubble] = [
    .init(ux: 0.08, uy: 0.14, diameter: 3.5, opacity: 0.45),
    .init(ux: 0.22, uy: 0.22, diameter: 2.5, opacity: 0.28),
    .init(ux: 0.78, uy: 0.18, diameter: 4, opacity: 0.38),
    .init(ux: 0.91, uy: 0.28, diameter: 2, opacity: 0.22),
    .init(ux: 0.14, uy: 0.38, diameter: 3, opacity: 0.32),
    .init(ux: 0.52, uy: 0.32, diameter: 5, opacity: 0.18),
    .init(ux: 0.68, uy: 0.42, diameter: 2.5, opacity: 0.36),
    .init(ux: 0.35, uy: 0.48, diameter: 3.5, opacity: 0.24),
    .init(ux: 0.84, uy: 0.52, diameter: 3, opacity: 0.3),
    .init(ux: 0.06, uy: 0.58, diameter: 2, opacity: 0.2),
    .init(ux: 0.44, uy: 0.58, diameter: 4.5, opacity: 0.14),
    .init(ux: 0.72, uy: 0.62, diameter: 2.5, opacity: 0.34),
    .init(ux: 0.26, uy: 0.68, diameter: 3, opacity: 0.26),
    .init(ux: 0.58, uy: 0.72, diameter: 2, opacity: 0.18),
    .init(ux: 0.88, uy: 0.76, diameter: 3.5, opacity: 0.22),
    .init(ux: 0.18, uy: 0.82, diameter: 5, opacity: 0.12),
    .init(ux: 0.48, uy: 0.88, diameter: 3, opacity: 0.2),
    .init(ux: 0.92, uy: 0.88, diameter: 2.5, opacity: 0.16),
    .init(ux: 0.62, uy: 0.24, diameter: 2, opacity: 0.15),
    .init(ux: 0.38, uy: 0.14, diameter: 2.5, opacity: 0.2),
    .init(ux: 0.96, uy: 0.44, diameter: 3, opacity: 0.14),
    .init(ux: 0.30, uy: 0.62, diameter: 2.5, opacity: 0.22),
    .init(ux: 0.76, uy: 0.34, diameter: 3.5, opacity: 0.18),
    .init(ux: 0.12, uy: 0.72, diameter: 2, opacity: 0.12),
    .init(ux: 0.54, uy: 0.46, diameter: 2, opacity: 0.16)
]

private struct Mood2BubbleCanvas: View {
    let bubbles: [Mood2Bubble]

    var body: some View {
        Canvas { context, size in
            let ms = min(size.width, size.height) / 400
            for b in bubbles {
                let d = b.diameter * ms
                let cx = b.ux * size.width
                let cy = b.uy * size.height
                let r = CGRect(x: cx - d / 2, y: cy - d / 2, width: d, height: d)
                let cyan = Color(red: 0.75, green: 0.95, blue: 1)
                context.fill(Path(ellipseIn: r), with: .color(cyan.opacity(0.35 * b.opacity)))
                context.fill(Path(ellipseIn: r), with: .color(Color.white.opacity(0.45 * b.opacity)))
            }
        }
        .allowsHitTesting(false)
    }
}

private func mood2GodRays(width: CGFloat, height: CGFloat) -> some View {
    ZStack {
        RadialGradient(
            colors: [
                Color.white.opacity(0.14),
                AquariumSharedColors.rayCyan.opacity(0.07),
                Color.clear
            ],
            center: UnitPoint(x: 0.5, y: 0),
            startRadius: 2,
            endRadius: width * 0.72
        )
        .frame(height: height * 0.62)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .blendMode(.screen)

        ZStack {
            ForEach(Array(-5 ..< 6), id: \.self) { i in
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(0.11), location: 0),
                        .init(color: AquariumSharedColors.rayCyan.opacity(0.06), location: 0.22),
                        .init(color: Color.clear, location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(width: max(28, width * 0.065), height: height * 0.58)
                .rotationEffect(.degrees(Double(i) * 8), anchor: .top)
            }
        }
        .frame(width: width, height: height * 0.66, alignment: .top)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .blendMode(.screen)
    }
    .frame(width: width, height: height)
    .allowsHitTesting(false)
}

private func mood2ReefStack(width: CGFloat, height: CGFloat) -> some View {
    ZStack {
        Image("Container-12")
            .resizable()
            .scaledToFill()
            .brightness(-0.075)
            .frame(width: width, height: height, alignment: .top)
            .clipped()

            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 6 / 255, green: 22 / 255, blue: 44 / 255).opacity(0.18), location: 0),
                        .init(color: Color(red: 5 / 255, green: 18 / 255, blue: 38 / 255).opacity(0.26), location: 0.42),
                        .init(color: Color(red: 3 / 255, green: 10 / 255, blue: 24 / 255).opacity(0.42), location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .blendMode(.multiply)
            }
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: Color.clear, location: 0),
                        .init(color: Color.clear, location: 0.48),
                        .init(color: AquariumSharedColors.teal.opacity(0.09), location: 0.68),
                        .init(color: AquariumSharedColors.violet.opacity(0.14), location: 0.92),
                        .init(color: AquariumSharedColors.pink.opacity(0.12), location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .blendMode(.normal)
            }

        mood2GodRays(width: width, height: height)

        Mood2BubbleCanvas(bubbles: mood2Bubbles)
            .frame(width: width, height: height)

        LinearGradient(
            stops: [
                .init(color: Color.clear, location: 0),
                .init(color: Color.clear, location: 0.62),
                .init(color: AquariumSharedColors.violet.opacity(0.14), location: 0.88),
                .init(color: AquariumSharedColors.pink.opacity(0.18), location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .blendMode(.plusLighter)
        .allowsHitTesting(false)
    }
    .frame(width: width, height: height)
}


struct AquariumMoodBackgroundAquarium3View: View {
    var additionalBottomInset: CGFloat = 0

    var body: some View {
        AquariumBackdropShell(additionalBottomInset: additionalBottomInset, gradient: mood2MainGradient) { w, h in
            mood2ReefStack(width: w, height: h)
        }
    }
}



private func mood3MainGradient() -> LinearGradient {
    LinearGradient(
        stops: [
            .init(color: Color(red: 168 / 255, green: 236 / 255, blue: 230 / 255), location: 0),
            .init(color: Color(red: 120 / 255, green: 214 / 255, blue: 204 / 255), location: 0.22),
            .init(color: Color(red: 64 / 255, green: 168 / 255, blue: 158 / 255), location: 0.48),
            .init(color: Color(red: 42 / 255, green: 138 / 255, blue: 132 / 255), location: 0.68),
            .init(color: Color(red: 218 / 255, green: 204 / 255, blue: 186 / 255), location: 0.88),
            .init(color: Color(red: 228 / 255, green: 212 / 255, blue: 192 / 255), location: 1)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

private let mood3Bubbles: [Mood2Bubble] = [
    .init(ux: 0.14, uy: 0.26, diameter: 3, opacity: 0.22),
    .init(ux: 0.78, uy: 0.30, diameter: 2.5, opacity: 0.18),
    .init(ux: 0.42, uy: 0.34, diameter: 4, opacity: 0.14),
    .init(ux: 0.22, uy: 0.42, diameter: 2, opacity: 0.2),
    .init(ux: 0.88, uy: 0.46, diameter: 3.5, opacity: 0.16),
    .init(ux: 0.08, uy: 0.52, diameter: 2.5, opacity: 0.14),
    .init(ux: 0.56, uy: 0.50, diameter: 3, opacity: 0.18),
    .init(ux: 0.72, uy: 0.58, diameter: 2, opacity: 0.12),
    .init(ux: 0.34, uy: 0.54, diameter: 5, opacity: 0.1),
    .init(ux: 0.48, uy: 0.62, diameter: 2.5, opacity: 0.15),
    .init(ux: 0.92, uy: 0.56, diameter: 3, opacity: 0.12),
    .init(ux: 0.18, uy: 0.66, diameter: 2, opacity: 0.1),
    .init(ux: 0.64, uy: 0.38, diameter: 2.5, opacity: 0.14),
    .init(ux: 0.30, uy: 0.48, diameter: 3, opacity: 0.12)
]

private struct Mood3CausticsOverlay: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            Canvas { context, size in
                let baseY = size.height * 0.58
                for wave in 0 ..< 10 {
                    let phase = CGFloat(wave) * 0.7
                    var path = Path()
                    let y0 = baseY + CGFloat(wave % 4) * 14 + CGFloat(wave / 4) * 28
                    path.move(to: CGPoint(x: 0, y: y0))
                    let steps = Int(size.width / 6)
                    for s in 0 ... steps {
                        let x = CGFloat(s) * 6
                        let y = y0 + sin((x / 48) + phase) * 5 + sin((x / 22) + phase * 1.3) * 2
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                    context.stroke(
                        path,
                        with: .color(Color.white.opacity(0.07 + Double(wave % 3) * 0.025)),
                        lineWidth: 1.1
                    )
                }
            }
            .frame(width: w, height: h * 0.48)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .blendMode(.overlay)
            .allowsHitTesting(false)
        }
    }
}

private func mood3BrightGodRays(width: CGFloat, height: CGFloat) -> some View {
    ZStack {
        RadialGradient(
            colors: [
                AquariumSharedColors.rayWarm.opacity(0.38),
                Color.white.opacity(0.22),
                AquariumSharedColors.rayCyan.opacity(0.05),
                Color.clear
            ],
            center: UnitPoint(x: 0.5, y: 0),
            startRadius: 1,
            endRadius: width * 0.85
        )
        .frame(height: height * 0.72)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .blendMode(.screen)

        ZStack {
            ForEach(Array(-6 ..< 7), id: \.self) { i in
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(0.2), location: 0),
                        .init(color: AquariumSharedColors.rayWarm.opacity(0.14), location: 0.18),
                        .init(color: Color.white.opacity(0.06), location: 0.38),
                        .init(color: Color.clear, location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(width: max(36, width * 0.078), height: height * 0.62)
                .rotationEffect(.degrees(Double(i) * 7), anchor: .top)
            }
        }
        .frame(width: width, height: height * 0.7, alignment: .top)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .blendMode(.screen)
    }
    .frame(width: width, height: height)
    .allowsHitTesting(false)
}

private func mood3FabGlowOvals(width: CGFloat, height: CGFloat) -> some View {
    ZStack {
        Ellipse()
            .fill(
                RadialGradient(
                    colors: [
                        Color(red: 120 / 255, green: 210 / 255, blue: 1).opacity(0.22),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 8,
                    endRadius: width * 0.38
                )
            )
            .frame(width: width * 0.52, height: height * 0.38)
            .offset(x: -width * 0.26, y: height * 0.34)
            .blendMode(.screen)

        Ellipse()
            .fill(
                RadialGradient(
                    colors: [
                        AquariumSharedColors.violet.opacity(0.2),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 8,
                    endRadius: width * 0.36
                )
            )
            .frame(width: width * 0.48, height: height * 0.36)
            .offset(x: width * 0.28, y: height * 0.32)
            .blendMode(.screen)
    }
    .frame(width: width, height: height)
    .allowsHitTesting(false)
}

private func mood3ReefStack(width: CGFloat, height: CGFloat) -> some View {
    ZStack {
        Image("Container-13")
            .resizable()
            .scaledToFill()
            .brightness(0.03)
            .saturation(1.05)
            .frame(width: width, height: height, alignment: .top)
            .clipped()
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: Color.clear, location: 0),
                        .init(color: Color(red: 90 / 255, green: 200 / 255, blue: 190 / 255).opacity(0.06), location: 0.35),
                        .init(color: Color.clear, location: 0.62),
                        .init(color: Color(red: 255 / 255, green: 245 / 255, blue: 230 / 255).opacity(0.08), location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .blendMode(.softLight)
            }

        Mood3CausticsOverlay()

        mood3BrightGodRays(width: width, height: height)

        Mood2BubbleCanvas(bubbles: mood3Bubbles)
            .frame(width: width, height: height)

        mood3FabGlowOvals(width: width, height: height)
    }
    .frame(width: width, height: height)
}


struct AquariumMoodBackgroundAquarium4View: View {
    var additionalBottomInset: CGFloat = 0

    var body: some View {
        AquariumBackdropShell(additionalBottomInset: additionalBottomInset, gradient: mood3MainGradient) { w, h in
            mood3ReefStack(width: w, height: h)
        }
    }
}



private func mood4MainGradient() -> LinearGradient {
    LinearGradient(
        stops: [
            .init(color: Color(red: 198 / 255, green: 242 / 255, blue: 236 / 255), location: 0),
            .init(color: Color(red: 150 / 255, green: 220 / 255, blue: 215 / 255), location: 0.14),
            .init(color: Color(red: 72 / 255, green: 168 / 255, blue: 175 / 255), location: 0.38),
            .init(color: Color(red: 28 / 255, green: 98 / 255, blue: 118 / 255), location: 0.62),
            .init(color: Color(red: 12 / 255, green: 48 / 255, blue: 78 / 255), location: 0.82),
            .init(color: Color(red: 7 / 255, green: 26 / 255, blue: 46 / 255), location: 1)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

private let mood4Bubbles: [Mood2Bubble] = [
    .init(ux: 0.12, uy: 0.12, diameter: 2.5, opacity: 0.26),
    .init(ux: 0.84, uy: 0.16, diameter: 3.5, opacity: 0.22),
    .init(ux: 0.48, uy: 0.20, diameter: 3, opacity: 0.2),
    .init(ux: 0.26, uy: 0.28, diameter: 4, opacity: 0.18),
    .init(ux: 0.72, uy: 0.32, diameter: 2.5, opacity: 0.24),
    .init(ux: 0.06, uy: 0.38, diameter: 3, opacity: 0.16),
    .init(ux: 0.56, uy: 0.42, diameter: 5, opacity: 0.12),
    .init(ux: 0.92, uy: 0.46, diameter: 2.5, opacity: 0.18),
    .init(ux: 0.34, uy: 0.52, diameter: 3.5, opacity: 0.16),
    .init(ux: 0.18, uy: 0.58, diameter: 2, opacity: 0.2),
    .init(ux: 0.78, uy: 0.54, diameter: 4, opacity: 0.14),
    .init(ux: 0.44, uy: 0.62, diameter: 2.5, opacity: 0.15),
    .init(ux: 0.66, uy: 0.68, diameter: 3, opacity: 0.14),
    .init(ux: 0.22, uy: 0.74, diameter: 3.5, opacity: 0.12),
    .init(ux: 0.88, uy: 0.72, diameter: 2.5, opacity: 0.1),
    .init(ux: 0.50, uy: 0.34, diameter: 2, opacity: 0.14),
    .init(ux: 0.38, uy: 0.18, diameter: 2.5, opacity: 0.16),
    .init(ux: 0.62, uy: 0.48, diameter: 2, opacity: 0.12)
]

private func mood4GoldenGodRays(width: CGFloat, height: CGFloat) -> some View {
    ZStack {
        RadialGradient(
            colors: [
                AquariumSharedColors.rayGold.opacity(0.48),
                Color.white.opacity(0.32),
                AquariumSharedColors.rayWarm.opacity(0.14),
                AquariumSharedColors.rayCyan.opacity(0.06),
                Color.clear
            ],
            center: UnitPoint(x: 0.5, y: 0),
            startRadius: 1,
            endRadius: width * 0.92
        )
        .frame(height: height * 0.78)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .blendMode(.screen)

        ZStack {
            ForEach(Array(-7 ..< 8), id: \.self) { i in
                LinearGradient(
                    stops: [
                        .init(color: AquariumSharedColors.rayGold.opacity(0.22), location: 0),
                        .init(color: Color.white.opacity(0.18), location: 0.12),
                        .init(color: AquariumSharedColors.rayWarm.opacity(0.1), location: 0.32),
                        .init(color: Color.clear, location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(width: max(32, width * 0.072), height: height * 0.66)
                .rotationEffect(.degrees(Double(i) * 6.5), anchor: .top)
            }
        }
        .frame(width: width, height: height * 0.74, alignment: .top)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .blendMode(.screen)
    }
    .frame(width: width, height: height)
    .allowsHitTesting(false)
}

private struct Mood4CausticsOverlay: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            Canvas { context, size in
                let baseY = size.height * 0.54
                for wave in 0 ..< 11 {
                    let phase = CGFloat(wave) * 0.65
                    var path = Path()
                    let y0 = baseY + CGFloat(wave % 4) * 13 + CGFloat(wave / 4) * 26
                    path.move(to: CGPoint(x: 0, y: y0))
                    let steps = Int(size.width / 5)
                    for s in 0 ... steps {
                        let x = CGFloat(s) * 5
                        let y = y0 + sin((x / 44) + phase) * 4.5 + sin((x / 20) + phase * 1.2) * 2
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                    context.stroke(
                        path,
                        with: .color(Color.white.opacity(0.06 + Double(wave % 4) * 0.018)),
                        lineWidth: 1
                    )
                }
            }
            .frame(width: w, height: h * 0.52)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .blendMode(.softLight)
            .allowsHitTesting(false)
        }
    }
}

private func mood4ReefStack(width: CGFloat, height: CGFloat) -> some View {
    ZStack {
        Image("Container-14")
            .resizable()
            .scaledToFill()
            .brightness(0.02)
            .frame(width: width, height: height, alignment: .top)
            .clipped()
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: Color.clear, location: 0),
                        .init(color: Color.clear, location: 0.42),
                        .init(color: Color(red: 14 / 255, green: 52 / 255, blue: 82 / 255).opacity(0.14), location: 0.78),
                        .init(color: Color(red: 5 / 255, green: 20 / 255, blue: 38 / 255).opacity(0.28), location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .blendMode(.multiply)
            }
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: Color.clear, location: 0),
                        .init(color: AquariumSharedColors.teal.opacity(0.05), location: 0.55),
                        .init(color: AquariumSharedColors.violet.opacity(0.06), location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .blendMode(.normal)
            }

        Mood4CausticsOverlay()

        mood4GoldenGodRays(width: width, height: height)

        Mood2BubbleCanvas(bubbles: mood4Bubbles)
            .frame(width: width, height: height)
    }
    .frame(width: width, height: height)
}


struct AquariumMoodBackgroundAquarium5View: View {
    var additionalBottomInset: CGFloat = 0

    var body: some View {
        AquariumBackdropShell(additionalBottomInset: additionalBottomInset, gradient: mood4MainGradient) { w, h in
            mood4ReefStack(width: w, height: h)
        }
    }
}



#Preview("Mood 1 — Container-11") {
    AquariumMoodBackgroundAquarium2View()
}

#Preview("Mood 2 — Container-12") {
    AquariumMoodBackgroundAquarium3View()
}

#Preview("Mood 3 — Container-13") {
    AquariumMoodBackgroundAquarium4View()
}

#Preview("Mood 4 — Container-14") {
    AquariumMoodBackgroundAquarium5View()
}
