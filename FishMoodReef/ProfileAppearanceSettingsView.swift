import SwiftUI

private enum AppearanceScreenDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let horizontalInset: CGFloat = 23.9905
    static let topPad: CGFloat = 23.9905
    static let sectionGap: CGFloat = 23.99
    static let cardCorner: CGFloat = 16
    static let hairline: CGFloat = 0.629776
    static let glassFill = Color.white.opacity(0.1)
    static let glassStroke = Color.white.opacity(0.2)
    static let reefImage = "Container-11"
    static let navy = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
    static let tealTint = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violetTint = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
}

private enum AppearanceScreenFont {
    static let semi20 = "Inter_24pt-SemiBold"
    static let semi16 = "Inter_18pt-SemiBold"
    static let regular14 = "Inter_18pt-Regular"
}


struct ProfileAppearanceSettingsView: View {
    var bottomContentInset: CGFloat = 140

    @Environment(\.dismiss) private var dismiss

    @AppStorage(FishMoodAppearancePreference.userDefaultsKey)
    private var appearanceRaw = FishMoodAppearancePreference.system.rawValue

    private var selection: FishMoodAppearancePreference {
        FishMoodAppearancePreference(rawValue: appearanceRaw) ?? .system
    }

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / AppearanceScreenDesign.refWidth
            let sy = geo.size.height / AppearanceScreenDesign.refHeight
            let s = min(sx, sy)

            ZStack(alignment: .top) {
                appearanceBackground(width: geo.size.width, height: geo.size.height)
                    .ignoresSafeArea(edges: [.top, .bottom])

                topSafeAreaBlend(safeTop: geo.safeAreaInsets.top, sy: sy)
                    .ignoresSafeArea(edges: .top)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: AppearanceScreenDesign.sectionGap * sy) {
                        headerRow(s: s, sy: sy)

                        VStack(spacing: 10 * sy) {
                            ForEach(FishMoodAppearancePreference.allCases, id: \.rawValue) { mode in
                                appearanceOptionRow(mode: mode, sx: sx, sy: sy, s: s)
                            }
                        }
                        .padding(AppearanceScreenDesign.cardCorner * s)
                        .background(glassCard(corner: AppearanceScreenDesign.cardCorner * s))

                        Text("Applies to menus and sheets. Reef: Light Reef is bright tropical water; Deep Water is navy; Match System uses lagoon tones when your device is light and deep water when dark.")
                            .font(.custom(AppearanceScreenFont.regular14, size: 14 * s))
                            .kerning(-0.150391)
                            .foregroundColor(.white.opacity(0.45))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppearanceScreenDesign.horizontalInset * sx)
                    .padding(.top, geo.safeAreaInsets.top + AppearanceScreenDesign.topPad * sy)
                    .padding(.bottom, bottomContentInset + geo.safeAreaInsets.bottom)
                }
                .scrollContentBackground(.hidden)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .toolbar(.hidden, for: .navigationBar)
        .tint(.white)
    }

    private func topSafeAreaBlend(safeTop: CGFloat, sy: CGFloat) -> some View {
        let featherH = safeTop + 88 * sy
        return LinearGradient(
            stops: [
                .init(color: AppearanceScreenDesign.navy.opacity(0.92), location: 0),
                .init(color: AppearanceScreenDesign.navy.opacity(0.55), location: 0.28),
                .init(color: AppearanceScreenDesign.navy.opacity(0.22), location: 0.58),
                .init(color: AppearanceScreenDesign.tealTint.opacity(0.06), location: 0.82),
                .init(color: Color.clear, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: featherH)
        .frame(maxWidth: .infinity, alignment: .top)
        .allowsHitTesting(false)
    }

    private func appearanceBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            AppearanceScreenDesign.navy

            LinearGradient(
                stops: [
                    .init(color: AppearanceScreenDesign.navy, location: 0),
                    .init(color: AppearanceScreenDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: AppearanceScreenDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(AppearanceScreenDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: AppearanceScreenDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: AppearanceScreenDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: AppearanceScreenDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: AppearanceScreenDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: AppearanceScreenDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: AppearanceScreenDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }

    private func headerRow(s: CGFloat, sy: CGFloat) -> some View {
        HStack(spacing: 15.99 * s) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17 * s, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 39.97 * s, height: 39.97 * s)
                    .contentShape(Circle())
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            Text("Appearance")
                .font(.custom(AppearanceScreenFont.semi20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundColor(.white)

            Spacer(minLength: 0)
        }
        .frame(height: 39.97 * s)
    }

    private func glassCard(corner: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: corner, style: .continuous)
            .fill(AppearanceScreenDesign.glassFill)
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(AppearanceScreenDesign.glassStroke, lineWidth: AppearanceScreenDesign.hairline)
            )
    }

    private func appearanceOptionRow(mode: FishMoodAppearancePreference, sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let on = selection == mode
        return Button {
            appearanceRaw = mode.rawValue
        } label: {
            HStack(spacing: 12 * sx) {
                VStack(alignment: .leading, spacing: 4 * sy) {
                    Text(mode.title)
                        .font(.custom(AppearanceScreenFont.semi16, size: 16 * s))
                        .kerning(-0.3125)
                        .foregroundColor(.white)
                    Text(detailCopy(for: mode))
                        .font(.custom(AppearanceScreenFont.regular14, size: 13 * s))
                        .kerning(-0.150391)
                        .foregroundColor(.white.opacity(0.45))
                }
                Spacer(minLength: 0)
                Image(systemName: on ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20 * s, weight: .semibold))
                    .foregroundColor(on ? Color(red: 0, green: 212 / 255, blue: 1) : .white.opacity(0.35))
            }
            .padding(.vertical, 12 * sy)
            .contentShape(Rectangle())
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
    }

    private func detailCopy(for mode: FishMoodAppearancePreference) -> String {
        switch mode {
        case .system: return "Reef palette follows device Light / Dark."
        case .light: return "Bright UI and shallow turquoise reef water."
        case .dark: return "Dark chrome and navy-deep reef water."
        }
    }
}
