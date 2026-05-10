import SwiftUI
import UIKit



private enum ProfileDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let contentWidth: CGFloat = 345
    static let horizontalInset: CGFloat = 23.9905
    static let profileTopPad: CGFloat = 74
    static let subpageTopPad: CGFloat = 23.9905
    static let sectionGap: CGFloat = 23.99
    static let rowGap: CGFloat = 12
    static let cardCornerLarge: CGFloat = 24
    static let cardCorner: CGFloat = 16
    static let hairline: CGFloat = 0.629776
    static let glassFill = Color.white.opacity(0.1)
    static let glassStroke = Color.white.opacity(0.2)
    static let reefImage = "Container-11"
    static let navy = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
    static let tealTint = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violetTint = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)

    static let cyan = Color(red: 0, green: 212 / 255, blue: 1)
    static let gold = Color(red: 1, green: 200 / 255, blue: 87 / 255)
    static let emerald = Color(red: 16 / 255, green: 185 / 255, blue: 129 / 255)
    static let violet = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
    static let coral = Color(red: 1, green: 107 / 255, blue: 129 / 255)

    static let avatarGradient = LinearGradient(
        colors: [
            Color(red: 0, green: 212 / 255, blue: 1),
            Color(red: 4 / 255, green: 204 / 255, blue: 229 / 255),
            Color(red: 8 / 255, green: 198 / 255, blue: 210 / 255),
            Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let ctaGradient = LinearGradient(
        colors: [cyan, tealTint],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

private enum ProfileFont {
    static let semi20 = "Inter_24pt-SemiBold"
    static let semi18 = "Inter_18pt-SemiBold"
    static let semi16 = "Inter_18pt-SemiBold"
    static let semi14 = "Inter_18pt-SemiBold"
    static let regular16 = "Inter_18pt-Regular"
    static let regular14 = "Inter_18pt-Regular"
    static let regular12 = "Inter_18pt-Regular"
    static let regular24 = "Inter_24pt-Regular"
}

private enum ProfileRoute: Hashable {
    case editProfile
    case notifications
    case helpSupport
    case settings
}


struct ProfileTabView: View {
    var bottomContentInset: CGFloat = 140

    @EnvironmentObject private var reefStore: ReefMoodStore

    @AppStorage(ProfileDisplayStore.displayNameKey) private var storedProfileDisplayName = ""
    @AppStorage(ProfileDisplayStore.emailKey) private var storedProfileEmail = ""
    @AppStorage(ProfileDisplayStore.bioKey) private var storedProfileBio = ""

    @State private var path = NavigationPath()
    @State private var showSignOutConfirm = false

    var body: some View {
        NavigationStack(path: $path) {
            GeometryReader { geo in
                let sx = geo.size.width / ProfileDesign.refWidth
                let sy = geo.size.height / ProfileDesign.refHeight
                let s = min(sx, sy)

                ZStack(alignment: .top) {
                    profileBackground(width: geo.size.width, height: geo.size.height)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: ProfileDesign.sectionGap * sy) {
                            profileHeroCard(
                                sx: sx, sy: sy, s: s,
                                displayName: heroDisplayName,
                                email: heroDisplayEmail,
                                bio: storedProfileBio,
                                totalMoods: reefStore.entries.count,
                                streak: reefStore.moodLoggingStreak()
                            )

                            menuRowsColumn(sx: sx, sy: sy, s: s)

                            footerBlock(s: s)
                                .padding(.top, ProfileDesign.rowGap * sy)

                            Spacer(minLength: bottomContentInset)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, ProfileDesign.horizontalInset * sx)
                        .padding(.top, geo.safeAreaInsets.top + ProfileDesign.profileTopPad * sy)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .ignoresSafeArea()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ProfileRoute.self) { route in
                switch route {
                case .editProfile:
                    ProfileEditProfileView(bottomContentInset: bottomContentInset, onBack: { path.removeLast() })
                case .notifications:
                    ProfileNotificationsSettingsView(bottomContentInset: bottomContentInset, onBack: { path.removeLast() })
                case .helpSupport:
                    ProfileHelpSupportView(bottomContentInset: bottomContentInset, onBack: { path.removeLast() })
                case .settings:
                    ProfileSettingsSubview(
                        onPop: { path.removeLast() },
                        bottomContentInset: bottomContentInset
                    )
                }
            }
        }
        .tint(.white)
        .alert("Sign Out", isPresented: $showSignOutConfirm) {
            Button("Cancel", role: .cancel) {
                ReefUISounds.shared.playButtonTap()
            }
            Button("Sign Out", role: .destructive) {
                ReefUISounds.shared.playButtonTap()
                ProfileDisplayStore.clear()
                reefStore.clearAllMoods()
            }
        } message: {
            Text("Your profile name, email, and bio will be cleared. Local mood history will also be removed from this device.")
        }
    }

    private var heroDisplayName: String {
        let t = storedProfileDisplayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? "Ocean Explorer" : t
    }

    private var heroDisplayEmail: String {
        let t = storedProfileEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? ProfileDisplayStore.defaultEmail : t
    }

   

    private func profileBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            ProfileDesign.navy

            LinearGradient(
                stops: [
                    .init(color: ProfileDesign.navy, location: 0),
                    .init(color: ProfileDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: ProfileDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(ProfileDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: ProfileDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: ProfileDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: ProfileDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: ProfileDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: ProfileDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: ProfileDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }

  

    private func profileHeroCard(
        sx: CGFloat, sy: CGFloat, s: CGFloat,
        displayName: String,
        email: String,
        bio: String,
        totalMoods: Int,
        streak: Int
    ) -> some View {
        let cardH = 315.19 * sy
        let avatarBox = 95.99 * sx
        let iconInAvatar = 47.99 * sx
        let trimmedBio = bio.trimmingCharacters(in: .whitespacesAndNewlines)

        return ZStack {
            RoundedRectangle(cornerRadius: ProfileDesign.cardCornerLarge * s, style: .continuous)
                .fill(ProfileDesign.glassFill)
                .overlay(
                    RoundedRectangle(cornerRadius: ProfileDesign.cardCornerLarge * s, style: .continuous)
                        .stroke(ProfileDesign.glassStroke, lineWidth: ProfileDesign.hairline)
                )

            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(ProfileDesign.avatarGradient)
                        .frame(width: avatarBox, height: avatarBox)
                    Image("Icon-124")
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: iconInAvatar, height: iconInAvatar)
                }
                .padding(.top, 32.62 * sy)

                VStack(spacing: 2 * sy) {
                    Text(displayName)
                        .font(.custom(ProfileFont.semi20, size: 20 * s))
                        .kerning(-0.449219)
                        .foregroundStyle(.white)

                    Text(verbatim: email)
                        .font(.custom(ProfileFont.regular16, size: 16 * s))
                        .kerning(-0.3125)
                        .foregroundStyle(Color.white.opacity(0.4))
                        .tint(Color.white.opacity(0.4))
                        .textSelection(.disabled)

                    if !trimmedBio.isEmpty {
                        Text(trimmedBio)
                            .font(.custom(ProfileFont.regular14, size: 14 * s))
                            .kerning(-0.150391)
                            .foregroundStyle(.white.opacity(0.55))
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                            .padding(.top, 4 * sy)
                    }
                }
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.top, 16 * sy)

                HStack(spacing: 31.99 * sx) {
                    statColumn(value: "\(totalMoods)", label: "Total Moods", s: s, sy: sy)
                    statColumn(value: "\(streak)", label: "Logging streak", s: s, sy: sy)
                }
                .padding(.top, 18 * sy)
                .padding(.bottom, 28 * sy)
            }
        }
        .frame(height: cardH)
        .frame(maxWidth: .infinity)
    }

    private func statColumn(value: String, label: String, s: CGFloat, sy: CGFloat) -> some View {
        VStack(spacing: 2 * sy) {
            Text(value)
                .font(.custom(ProfileFont.regular24, size: 24 * s))
                .kerning(0.0703125)
                .foregroundStyle(.white)
            Text(label)
                .font(.custom(ProfileFont.regular14, size: 14 * s))
                .kerning(-0.150391)
                .foregroundStyle(.white.opacity(0.5))
        }
        .frame(minWidth: 70 * s)
    }

 

    private func menuRowsColumn(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        VStack(spacing: ProfileDesign.rowGap * sy) {
            NavigationLink(value: ProfileRoute.editProfile) {
                profileMenuRow(
                    sx: sx, sy: sy, s: s,
                    assetName: "Icon-125",
                    iconBackdrop: ProfileDesign.cyan.opacity(0.125),
                    title: "Edit Profile"
                )
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            NavigationLink(value: ProfileRoute.notifications) {
                profileMenuRow(
                    sx: sx, sy: sy, s: s,
                    assetName: "Icon-126",
                    iconBackdrop: ProfileDesign.gold.opacity(0.125),
                    title: "Notifications"
                )
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            NavigationLink(value: ProfileRoute.settings) {
                profileMenuRow(
                    sx: sx, sy: sy, s: s,
                    assetName: "Icon-128",
                    iconBackdrop: ProfileDesign.violet.opacity(0.125),
                    title: "Settings"
                )
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            NavigationLink(value: ProfileRoute.helpSupport) {
                profileMenuRow(
                    sx: sx, sy: sy, s: s,
                    assetName: "Icon-127",
                    iconBackdrop: ProfileDesign.emerald.opacity(0.125),
                    title: "Help & Support"
                )
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            Button {
                showSignOutConfirm = true
            } label: {
                profileMenuRow(
                    sx: sx, sy: sy, s: s,
                    assetName: "Icon-129",
                    iconBackdrop: ProfileDesign.coral.opacity(0.125),
                    title: "Sign Out"
                )
            }
            .buttonStyle(ReefSoundPlainButtonStyle())
        }
    }

    private func profileMenuRow(
        sx: CGFloat,
        sy: CGFloat,
        s: CGFloat,
        assetName: String,
        iconBackdrop: Color,
        title: String
    ) -> some View {
        let rowH = 89.23 * sy
        let circle = 47.98 * sx
        let padH = 19.9954 * sx
        let iconSide = 23.99 * sx

        return HStack(spacing: 15.99 * sx) {
            ZStack {
                Circle()
                    .fill(iconBackdrop)
                    .frame(width: circle, height: circle)
                Image(assetName)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: iconSide, height: iconSide)
            }

            Text(title)
                .font(.custom(ProfileFont.semi16, size: 16 * s))
                .kerning(-0.3125)
                .foregroundStyle(.white)

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 13 * s, weight: .semibold))
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.horizontal, padH)
        .padding(.vertical, 20 * sy)
        .frame(minHeight: rowH)
        .background(
            RoundedRectangle(cornerRadius: ProfileDesign.cardCorner * s, style: .continuous)
                .fill(ProfileDesign.glassFill)
                .overlay(
                    RoundedRectangle(cornerRadius: ProfileDesign.cardCorner * s, style: .continuous)
                        .stroke(ProfileDesign.glassStroke, lineWidth: ProfileDesign.hairline)
                )
        )
    }

    private func footerBlock(s: CGFloat) -> some View {
        VStack(spacing: 7.99 * s) {
            Text("Fish Mood Reef v1.0.0")
                .font(.custom(ProfileFont.regular14, size: 14 * s))
                .kerning(-0.150391)
                .foregroundStyle(.white.opacity(0.5))
                .frame(maxWidth: .infinity)

            Text("Track your emotions, build your reef")
                .font(.custom(ProfileFont.regular12, size: 12 * s))
                .foregroundStyle(.white.opacity(0.3))
                .frame(maxWidth: .infinity)
        }
        .multilineTextAlignment(.center)
    }
}



private struct ProfileSubpageChrome<Content: View>: View {
    let title: String
    let bottomInset: CGFloat
    let onBack: () -> Void
    @ViewBuilder let content: (_ scale: CGFloat, _ sx: CGFloat, _ sy: CGFloat) -> Content

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / ProfileDesign.refWidth
            let sy = geo.size.height / ProfileDesign.refHeight
            let s = min(sx, sy)

            ZStack(alignment: .top) {
                profileBg(width: geo.size.width, height: geo.size.height)
                    .ignoresSafeArea(edges: [.top, .bottom])

                topSafeAreaBlend(safeTop: geo.safeAreaInsets.top, sy: sy)
                    .ignoresSafeArea(edges: .top)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: ProfileDesign.sectionGap * sy) {
                        headerRow(title: title, s: s, sy: sy, onBack: onBack)

                        content(s, sx, sy)

                        Spacer(minLength: bottomInset + geo.safeAreaInsets.bottom)
                    }
                    .padding(.horizontal, ProfileDesign.horizontalInset * sx)
                    .padding(.top, geo.safeAreaInsets.top + ProfileDesign.subpageTopPad * sy)
                }
                .scrollContentBackground(.hidden)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .toolbar(.hidden, for: .navigationBar)
    }


    private func topSafeAreaBlend(safeTop: CGFloat, sy: CGFloat) -> some View {
        let featherH = safeTop + 88 * sy
        return LinearGradient(
            stops: [
                .init(color: ProfileDesign.navy.opacity(0.92), location: 0),
                .init(color: ProfileDesign.navy.opacity(0.55), location: 0.28),
                .init(color: ProfileDesign.navy.opacity(0.22), location: 0.58),
                .init(color: ProfileDesign.tealTint.opacity(0.06), location: 0.82),
                .init(color: Color.clear, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: featherH)
        .frame(maxWidth: .infinity, alignment: .top)
        .allowsHitTesting(false)
    }

    private func profileBg(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            ProfileDesign.navy
            LinearGradient(
                stops: [
                    .init(color: ProfileDesign.navy, location: 0),
                    .init(color: ProfileDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: ProfileDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            Image(ProfileDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)
            LinearGradient(
                stops: [
                    .init(color: ProfileDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: ProfileDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: ProfileDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            LinearGradient(
                stops: [
                    .init(color: ProfileDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: ProfileDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: ProfileDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }

    private func headerRow(title: String, s: CGFloat, sy: CGFloat, onBack: @escaping () -> Void) -> some View {
        HStack(spacing: 15.99 * s) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17 * s, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 39.97 * s, height: 39.97 * s)
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            Text(title)
                .font(.custom(ProfileFont.semi20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundStyle(.white)
            Spacer(minLength: 0)
        }
        .padding(.bottom, 4 * sy)
    }
}



private struct ActivityShareSheet: UIViewControllerRepresentable {
    var activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

private struct ProfileSettingsSubview: View {
    var onPop: () -> Void
    var bottomContentInset: CGFloat = 140

    @EnvironmentObject private var reefStore: ReefMoodStore
    @State private var showShare = false
    @State private var shareURL: URL?
    @State private var clearConfirm = false
    @State private var showPrivacySheet = false

    var body: some View {
        ProfileSubpageChrome(title: "Settings", bottomInset: bottomContentInset, onBack: onPop) { s, _, _ in
            VStack(spacing: 12 * s) {
                NavigationLink {
                    ProfileAppearanceSettingsView(bottomContentInset: bottomContentInset)
                } label: {
                    settingsRow(icon: "paintpalette.fill", title: "Appearance", subtitle: "Match system or choose reef theme", s: s)
                }
                .buttonStyle(ReefSoundPlainButtonStyle())

                privacyRow(s: s)

                NavigationLink {
                    ProfilePermissionsSettingsView(bottomContentInset: bottomContentInset)
                } label: {
                    settingsRow(icon: "hand.raised.fill", title: "Permissions", subtitle: "Notifications and reminders", s: s)
                }
                .buttonStyle(ReefSoundPlainButtonStyle())
            }
            .sheet(isPresented: $showShare) {
                if let url = shareURL {
                    ActivityShareSheet(activityItems: [url])
                }
            }
            .fullScreenCover(isPresented: $showPrivacySheet) {
                PrivacyDataActionsSheet(
                    onDismiss: { showPrivacySheet = false },
                    onExportMoods: {
                        prepareExportMoodEntries()
                        showPrivacySheet = false
                        if shareURL != nil { showShare = true }
                    },
                    onExportSettings: {
                        prepareExportAppSettingsBundle()
                        showPrivacySheet = false
                        if shareURL != nil { showShare = true }
                    },
                    onExportArchives: {
                        prepareExportWeekArchives()
                        showPrivacySheet = false
                        if shareURL != nil { showShare = true }
                    },
                    onClearHistory: {
                        showPrivacySheet = false
                        clearConfirm = true
                    }
                )
            }
            .confirmationDialog("Clear all mood history?", isPresented: $clearConfirm, titleVisibility: .visible) {
                Button("Clear all", role: .destructive) {
                    ReefUISounds.shared.playButtonTap()
                    reefStore.clearAllMoods()
                }
                Button("Cancel", role: .cancel) {
                    ReefUISounds.shared.playButtonTap()
                }
            }
        }
    }

    private func privacyRow(s: CGFloat) -> some View {
        Button {
            showPrivacySheet = true
        } label: {
            settingsRowLabel(icon: "lock.fill", title: "Privacy & Data", subtitle: "Export or clear local mood history", s: s)
                .padding(18 * s)
                .background(
                    RoundedRectangle(cornerRadius: ProfileDesign.cardCorner * s, style: .continuous)
                        .fill(ProfileDesign.glassFill)
                        .overlay(
                            RoundedRectangle(cornerRadius: ProfileDesign.cardCorner * s, style: .continuous)
                                .stroke(ProfileDesign.glassStroke, lineWidth: ProfileDesign.hairline)
                        )
                )
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
    }

    private func prepareExportMoodEntries() {
        guard let data = reefStore.exportJSONData() else {
            shareURL = nil
            return
        }
        writeShare(data: data, filename: "fish-mood-reef-moods.json")
    }

    private func prepareExportAppSettingsBundle() {
        let data = FishMoodAppSettingsExport.encodedCurrentBundle(
            archivedWeekCount: reefStore.archivedWeeks.count,
            weekCursor: reefStore.aquariumWeekCursorTimestampForExport()
        )
        guard let data else {
            shareURL = nil
            return
        }
        writeShare(data: data, filename: "fish-mood-reef-app-settings.json")
    }

    private func prepareExportWeekArchives() {
        guard let data = reefStore.exportArchivedWeeksJSON() else {
            shareURL = nil
            return
        }
        writeShare(data: data, filename: "fish-mood-reef-week-archives.json")
    }

    private func writeShare(data: Data, filename: String) {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try? data.write(to: url, options: [.atomic])
        shareURL = url
    }

    private func settingsRow(icon: String, title: String, subtitle: String, s: CGFloat) -> some View {
        settingsRowLabel(icon: icon, title: title, subtitle: subtitle, s: s)
            .padding(18 * s)
            .background(
                RoundedRectangle(cornerRadius: ProfileDesign.cardCorner * s, style: .continuous)
                    .fill(ProfileDesign.glassFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: ProfileDesign.cardCorner * s, style: .continuous)
                            .stroke(ProfileDesign.glassStroke, lineWidth: ProfileDesign.hairline)
                    )
            )
    }

    private func settingsRowLabel(icon: String, title: String, subtitle: String, s: CGFloat) -> some View {
        HStack(spacing: 14 * s) {
            ZStack {
                Circle()
                    .fill(ProfileDesign.violet.opacity(0.125))
                    .frame(width: 44 * s, height: 44 * s)
                Image(systemName: icon)
                    .font(.system(size: 18 * s, weight: .semibold))
                    .foregroundStyle(ProfileDesign.violet)
            }
            VStack(alignment: .leading, spacing: 4 * s) {
                Text(title)
                    .font(.custom(ProfileFont.semi16, size: 16 * s))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.custom(ProfileFont.regular14, size: 14 * s))
                    .foregroundStyle(.white.opacity(0.5))
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.white.opacity(0.35))
        }
    }
}

private struct PrivacyDataActionsSheet: View {
    var onDismiss: () -> Void
    var onExportMoods: () -> Void
    var onExportSettings: () -> Void
    var onExportArchives: () -> Void
    var onClearHistory: () -> Void

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / ProfileDesign.refWidth
            let sy = geo.size.height / ProfileDesign.refHeight
            let s = min(sx, sy)

            ZStack {
                privacyFullScreenBackground(width: geo.size.width, height: geo.size.height)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 18 * sy) {
                        Text("Your mood history stays on this device. Export a JSON backup or wipe local data.")
                            .font(.custom(ProfileFont.regular14, size: 14 * s))
                            .kerning(-0.150391)
                            .foregroundStyle(.white.opacity(0.55))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, ProfileDesign.horizontalInset * sx)
                            .padding(.top, 8 * sy)

                        VStack(spacing: 12 * sy) {
                            privacyActionButton(
                                s: s,
                                icon: "square.and.arrow.up",
                                title: "Export mood entries",
                                subtitle: "fish-mood-reef-moods.json",
                                accent: ProfileDesign.cyan,
                                action: onExportMoods
                            )
                            privacyActionButton(
                                s: s,
                                icon: "gearshape",
                                title: "Export app settings",
                                subtitle: "fish-mood-reef-app-settings.json",
                                accent: ProfileDesign.violet,
                                action: onExportSettings
                            )
                            privacyActionButton(
                                s: s,
                                icon: "archivebox",
                                title: "Export week archives",
                                subtitle: "fish-mood-reef-week-archives.json",
                                accent: ProfileDesign.emerald,
                                action: onExportArchives
                            )

                            Button(role: .destructive, action: onClearHistory) {
                                HStack(spacing: 14 * s) {
                                    ZStack {
                                        Circle()
                                            .fill(ProfileDesign.coral.opacity(0.18))
                                            .frame(width: 44 * s, height: 44 * s)
                                        Image(systemName: "trash")
                                            .font(.system(size: 18 * s, weight: .semibold))
                                            .foregroundStyle(ProfileDesign.coral)
                                    }
                                    VStack(alignment: .leading, spacing: 4 * s) {
                                        Text("Clear all mood history")
                                            .font(.custom(ProfileFont.semi16, size: 16 * s))
                                            .foregroundStyle(.white)
                                        Text("Removes entries on this device only")
                                            .font(.custom(ProfileFont.regular14, size: 14 * s))
                                            .foregroundStyle(.white.opacity(0.45))
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(18 * s)
                                .background(
                                    RoundedRectangle(cornerRadius: ProfileDesign.cardCorner * s, style: .continuous)
                                        .fill(ProfileDesign.glassFill)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: ProfileDesign.cardCorner * s, style: .continuous)
                                                .stroke(ProfileDesign.coral.opacity(0.35), lineWidth: ProfileDesign.hairline)
                                        )
                                )
                            }
                            .buttonStyle(ReefSoundPlainButtonStyle())
                        }
                        .padding(.horizontal, ProfileDesign.horizontalInset * sx)

                        Spacer(minLength: geo.safeAreaInsets.bottom + 24 * sy)
                    }
                }
                .padding(.top, geo.safeAreaInsets.top + 52 * sy)

                VStack {
                    HStack(spacing: 15.99 * s) {
                        Button(action: onDismiss) {
                            Image(systemName: "xmark")
                                .font(.system(size: 15 * s, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 39.97 * s, height: 39.97 * s)
                                .background(Circle().fill(Color.white.opacity(0.12)))
                        }
                        .buttonStyle(ReefSoundPlainButtonStyle())

                        Text("Privacy & Data")
                            .font(.custom(ProfileFont.semi20, size: 20 * s))
                            .kerning(-0.449219)
                            .foregroundStyle(.white)

                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, ProfileDesign.horizontalInset * sx)
                    .padding(.top, geo.safeAreaInsets.top + 6 * sy)

                    Spacer()
                }
            }
            .ignoresSafeArea()
        }
    }

    private func privacyFullScreenBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            ProfileDesign.navy

            LinearGradient(
                stops: [
                    .init(color: ProfileDesign.navy, location: 0),
                    .init(color: ProfileDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: ProfileDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(ProfileDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: ProfileDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: ProfileDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: ProfileDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: ProfileDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: ProfileDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: ProfileDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }

    private func privacyActionButton(
        s: CGFloat,
        icon: String,
        title: String,
        subtitle: String,
        accent: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14 * s) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.15))
                        .frame(width: 44 * s, height: 44 * s)
                    Image(systemName: icon)
                        .font(.system(size: 18 * s, weight: .semibold))
                        .foregroundStyle(accent)
                }
                VStack(alignment: .leading, spacing: 4 * s) {
                    Text(title)
                        .font(.custom(ProfileFont.semi16, size: 16 * s))
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.custom(ProfileFont.regular14, size: 14 * s))
                        .foregroundStyle(.white.opacity(0.45))
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13 * s, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.35))
            }
            .padding(18 * s)
            .background(
                RoundedRectangle(cornerRadius: ProfileDesign.cardCorner * s, style: .continuous)
                    .fill(ProfileDesign.glassFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: ProfileDesign.cardCorner * s, style: .continuous)
                            .stroke(ProfileDesign.glassStroke, lineWidth: ProfileDesign.hairline)
                    )
            )
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
    }
}

#Preview {
    ProfileTabView(bottomContentInset: 200)
        .environmentObject(ReefMoodStore())
}
