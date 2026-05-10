import SwiftUI

/// Water + chrome colors for the Reef tab from **Appearance** + system scheme.
/// Explicit **Light Reef** and **Match System** on a light device use different palettes so they are visually distinct.
enum ReefAquariumVisualTheme {

    struct Tokens {
        let mainGradientStops: [Gradient.Stop]
        let reefMultiplyColors: [Color]
        let reefPhotoBrightness: CGFloat
        let softLightBlendOpacity: Double
        let emptyPrimary: Color
        let emptySecondary: Color
        let particleOpacityMultiplier: Double
    }

    static func tokens(
        appearancePreference: FishMoodAppearancePreference,
        environmentScheme: ColorScheme
    ) -> Tokens {
        switch appearancePreference {
        case .light:
            return lightReef
        case .dark:
            return deepWater
        case .system:
            switch environmentScheme {
            case .light:
                return systemLightLagoon
            case .dark:
                return deepWater
            @unknown default:
                return deepWater
            }
        }
    }

    // MARK: - Deep Water (existing navy reef)

    private static let deepWater = Tokens(
        mainGradientStops: [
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
        reefMultiplyColors: [
            Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255),
            Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255).opacity(0.1),
            Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255).opacity(0.1)
        ],
        reefPhotoBrightness: 0,
        softLightBlendOpacity: 0.82,
        emptyPrimary: Color.white.opacity(0.7),
        emptySecondary: Color.white.opacity(0.5),
        particleOpacityMultiplier: 1
    )

    // MARK: - Light Reef (shallow tropical water)

    private static let lightReef = Tokens(
        mainGradientStops: [
            .init(color: Color(red: 214 / 255, green: 248 / 255, blue: 252 / 255), location: 0),
            .init(color: Color(red: 186 / 255, green: 236 / 255, blue: 245 / 255), location: 0.125),
            .init(color: Color(red: 156 / 255, green: 220 / 255, blue: 232 / 255), location: 0.25),
            .init(color: Color(red: 124 / 255, green: 202 / 255, blue: 216 / 255), location: 0.375),
            .init(color: Color(red: 98 / 255, green: 186 / 255, blue: 202 / 255), location: 0.5),
            .init(color: Color(red: 78 / 255, green: 172 / 255, blue: 188 / 255), location: 0.625),
            .init(color: Color(red: 62 / 255, green: 158 / 255, blue: 174 / 255), location: 0.75),
            .init(color: Color(red: 52 / 255, green: 142 / 255, blue: 162 / 255), location: 0.875),
            .init(color: Color(red: 44 / 255, green: 128 / 255, blue: 148 / 255), location: 1)
        ],
        reefMultiplyColors: [
            Color(red: 120 / 255, green: 210 / 255, blue: 224 / 255).opacity(0.42),
            Color(red: 20 / 255, green: 170 / 255, blue: 150 / 255).opacity(0.14),
            Color(red: 160 / 255, green: 130 / 255, blue: 255 / 255).opacity(0.09)
        ],
        reefPhotoBrightness: 0.14,
        softLightBlendOpacity: 0.5,
        emptyPrimary: Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255).opacity(0.72),
        emptySecondary: Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255).opacity(0.48),
        particleOpacityMultiplier: 1.15
    )

    // MARK: - System light (neutral lagoon — when Match System + device Light)

    private static let systemLightLagoon = Tokens(
        mainGradientStops: [
            .init(color: Color(red: 228 / 255, green: 238 / 255, blue: 242 / 255), location: 0),
            .init(color: Color(red: 205 / 255, green: 224 / 255, blue: 232 / 255), location: 0.125),
            .init(color: Color(red: 176 / 255, green: 208 / 255, blue: 220 / 255), location: 0.25),
            .init(color: Color(red: 148 / 255, green: 188 / 255, blue: 204 / 255), location: 0.375),
            .init(color: Color(red: 122 / 255, green: 170 / 255, blue: 188 / 255), location: 0.5),
            .init(color: Color(red: 102 / 255, green: 154 / 255, blue: 172 / 255), location: 0.625),
            .init(color: Color(red: 88 / 255, green: 140 / 255, blue: 158 / 255), location: 0.75),
            .init(color: Color(red: 76 / 255, green: 126 / 255, blue: 144 / 255), location: 0.875),
            .init(color: Color(red: 66 / 255, green: 114 / 255, blue: 132 / 255), location: 1)
        ],
        reefMultiplyColors: [
            Color(red: 100 / 255, green: 140 / 255, blue: 168 / 255).opacity(0.38),
            Color(red: 40 / 255, green: 150 / 255, blue: 140 / 255).opacity(0.11),
            Color(red: 120 / 255, green: 110 / 255, blue: 190 / 255).opacity(0.06)
        ],
        reefPhotoBrightness: 0.06,
        softLightBlendOpacity: 0.44,
        emptyPrimary: Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255).opacity(0.68),
        emptySecondary: Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255).opacity(0.44),
        particleOpacityMultiplier: 1.02
    )
}
