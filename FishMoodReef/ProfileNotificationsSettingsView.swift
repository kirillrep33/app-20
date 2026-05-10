import SwiftUI

private enum NotificationSettingsDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let horizontalInset: CGFloat = 23.9905
    static let topPad: CGFloat = 23.9905
    static let sectionGap: CGFloat = 23.99
    static let cardGap: CGFloat = 15.99
    static let cardCorner: CGFloat = 16
    static let hairline: CGFloat = 0.629776
    static let glassFill = Color.white.opacity(0.1)
    static let glassStroke = Color.white.opacity(0.2)
    static let reefImage = "Container-11"
    static let navy = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
    static let tealTint = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violetTint = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
    static let toggleW: CGFloat = 55.99
    static let toggleH: CGFloat = 31.99
    static let cardInnerPad: CGFloat = 20.6252
   
    static let toggleAssetOn = "Button-2"
    static let toggleAssetOff = "Button-3"
}

private enum NotificationSettingsFont {
    static let semi20 = "Inter_24pt-SemiBold"
    static let semi16 = "Inter_18pt-SemiBold"
    static let semi14 = "Inter_18pt-SemiBold"
    static let regular14 = "Inter_18pt-Regular"
}

private enum NotificationReminderTimeFormat {
    static let hhmm: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        f.locale = Locale(identifier: "en_GB")
        return f
    }()
}

struct ProfileNotificationsSettingsView: View {
    var bottomContentInset: CGFloat = 140
    var onBack: () -> Void

    @State private var dailyOn = true
    @State private var weeklyOn = true
    @State private var meditationOn = false
    @State private var streakOn = true
    @State private var reminderTime = Calendar.current.date(from: DateComponents(hour: 20, minute: 0)) ?? Date()
    @State private var showDailyReminderTimePanel = false

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / NotificationSettingsDesign.refWidth
            let sy = geo.size.height / NotificationSettingsDesign.refHeight
            let s = min(sx, sy)

            ZStack(alignment: .top) {
                notificationsBackground(width: geo.size.width, height: geo.size.height)
                    .ignoresSafeArea(edges: [.top, .bottom])

                topSafeAreaBlend(safeTop: geo.safeAreaInsets.top, sy: sy)
                    .ignoresSafeArea(edges: .top)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: NotificationSettingsDesign.sectionGap * sy) {
                        headerRow(s: s, sy: sy)

                        VStack(spacing: NotificationSettingsDesign.cardGap * sy) {
                            dailyMoodCard(sx: sx, s: s)
                            compactReminderCard(
                                sx: sx, s: s,
                                title: "Weekly Reset Reminder",
                                subtitle: "Your reef is ready for a new week",
                                isOn: $weeklyOn
                            )
                            compactReminderCard(
                                sx: sx, s: s,
                                title: "Meditation Reminder",
                                subtitle: "Optional gentle reminder to meditate",
                                isOn: $meditationOn
                            )
                            compactReminderCard(
                                sx: sx, s: s,
                                title: "Streak Alerts",
                                subtitle: "You're on a 5-day streak 🔥",
                                isOn: $streakOn
                            )
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, NotificationSettingsDesign.horizontalInset * sx)
                    .padding(.top, geo.safeAreaInsets.top + NotificationSettingsDesign.topPad * sy)
                    .padding(.bottom, bottomContentInset + geo.safeAreaInsets.bottom)
                }
                .scrollContentBackground(.hidden)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .toolbar(.hidden, for: .navigationBar)
        .tint(.white)
        .fullScreenCover(isPresented: $showDailyReminderTimePanel) {
            NotificationDailyReminderTimePanel(
                selection: $reminderTime,
                onDismiss: { showDailyReminderTimePanel = false }
            )
        }
        .onAppear(perform: loadNotificationPrefsIntoState)
        .onChange(of: dailyOn) { _ in persistNotificationPrefs() }
        .onChange(of: weeklyOn) { _ in persistNotificationPrefs() }
        .onChange(of: meditationOn) { _ in persistNotificationPrefs() }
        .onChange(of: streakOn) { _ in persistNotificationPrefs() }
        .onChange(of: reminderTime) { _ in persistNotificationPrefs() }
    }

    private func loadNotificationPrefsIntoState() {
        let snap = NotificationPrefsStorage.load()
        dailyOn = snap.dailyOn
        weeklyOn = snap.weeklyOn
        meditationOn = snap.meditationOn
        streakOn = snap.streakOn
        if let d = Calendar.current.date(from: DateComponents(hour: snap.reminderHour, minute: snap.reminderMinute)) {
            reminderTime = d
        }
    }

    private func persistNotificationPrefs() {
        let c = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        NotificationPrefsStorage.save(
            NotificationPrefsSnapshot(
                dailyOn: dailyOn,
                weeklyOn: weeklyOn,
                meditationOn: meditationOn,
                streakOn: streakOn,
                reminderHour: c.hour ?? 20,
                reminderMinute: c.minute ?? 0
            )
        )
        ReefNotificationScheduler.shared.requestAuthorizationIfNotDetermined { _ in
            ReefNotificationScheduler.shared.rescheduleFromSavedPrefs()
        }
    }

    private func topSafeAreaBlend(safeTop: CGFloat, sy: CGFloat) -> some View {
        let featherH = safeTop + 88 * sy
        return LinearGradient(
            stops: [
                .init(color: NotificationSettingsDesign.navy.opacity(0.92), location: 0),
                .init(color: NotificationSettingsDesign.navy.opacity(0.55), location: 0.28),
                .init(color: NotificationSettingsDesign.navy.opacity(0.22), location: 0.58),
                .init(color: NotificationSettingsDesign.tealTint.opacity(0.06), location: 0.82),
                .init(color: Color.clear, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: featherH)
        .frame(maxWidth: .infinity, alignment: .top)
        .allowsHitTesting(false)
    }

    private func notificationsBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            NotificationSettingsDesign.navy

            LinearGradient(
                stops: [
                    .init(color: NotificationSettingsDesign.navy, location: 0),
                    .init(color: NotificationSettingsDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: NotificationSettingsDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(NotificationSettingsDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: NotificationSettingsDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: NotificationSettingsDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: NotificationSettingsDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: NotificationSettingsDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: NotificationSettingsDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: NotificationSettingsDesign.violetTint.opacity(0.1), location: 1)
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
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17 * s, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 39.97 * s, height: 39.97 * s)
                    .contentShape(Circle())
            }
            .buttonStyle(ReefSoundPlainButtonStyle())

            Text("Notifications")
                .font(.custom(NotificationSettingsFont.semi20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundColor(.white)

            Spacer(minLength: 0)
        }
        .frame(height: 39.97 * s)
    }

    private func assetToggle(isOn: Binding<Bool>, sx: CGFloat) -> some View {
        let w = NotificationSettingsDesign.toggleW * sx
        let h = NotificationSettingsDesign.toggleH * sx
        return Button {
            isOn.wrappedValue.toggle()
        } label: {
            Image(isOn.wrappedValue ? NotificationSettingsDesign.toggleAssetOn : NotificationSettingsDesign.toggleAssetOff)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: w, height: h)
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
        .accessibilityLabel(Text(isOn.wrappedValue ? "On" : "Off"))
    }

    private func glassCard(corner: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: corner, style: .continuous)
            .fill(NotificationSettingsDesign.glassFill)
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(NotificationSettingsDesign.glassStroke, lineWidth: NotificationSettingsDesign.hairline)
            )
    }

    private func reminderTimePickerRow(sx: CGFloat, s: CGFloat) -> some View {
        let cornerR = 20 * sx

        return Button {
            showDailyReminderTimePanel = true
        } label: {
            HStack(spacing: 12 * s) {
                Image(systemName: "clock")
                    .font(.system(size: 16 * s, weight: .semibold))
                    .foregroundStyle(Color(red: 0, green: 212 / 255, blue: 1))

                Text(NotificationReminderTimeFormat.hhmm.string(from: reminderTime))
                    .font(.custom(NotificationSettingsFont.semi14, size: 16 * s))
                    .kerning(-0.150391)
                    .foregroundColor(.white)

                Spacer(minLength: 0)

                Text("Change")
                    .font(.custom(NotificationSettingsFont.semi14, size: 14 * s))
                    .kerning(-0.150391)
                    .foregroundColor(.white.opacity(0.45))

                Image(systemName: "chevron.right")
                    .font(.system(size: 13 * s, weight: .semibold))
                    .foregroundColor(.white.opacity(0.35))
            }
            .padding(.horizontal, 16 * s)
            .padding(.vertical, 14 * s)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: cornerR, style: .continuous)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerR, style: .continuous)
                            .stroke(Color.white.opacity(0.2), lineWidth: NotificationSettingsDesign.hairline)
                    )
            )
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
    }

    private func dailyMoodCard(sx: CGFloat, s: CGFloat) -> some View {
        let pad = NotificationSettingsDesign.cardInnerPad * s
        return VStack(alignment: .leading, spacing: NotificationSettingsDesign.cardGap * s) {
            HStack(alignment: .top, spacing: 12 * s) {
                VStack(alignment: .leading, spacing: 4 * s) {
                    Text("Daily Mood Reminder")
                        .font(.custom(NotificationSettingsFont.semi16, size: 16 * s))
                        .kerning(-0.3125)
                        .foregroundColor(.white)
                    Text("Get reminded to log your mood every day")
                        .font(.custom(NotificationSettingsFont.regular14, size: 14 * s))
                        .kerning(-0.150391)
                        .foregroundColor(.white.opacity(0.5))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                assetToggle(isOn: $dailyOn, sx: sx)
                    .padding(.top, 2 * s)
            }

            if dailyOn {
                VStack(alignment: .leading, spacing: 10 * s) {
                    Rectangle()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: NotificationSettingsDesign.hairline)

                    Text("Reminder Time")
                        .font(.custom(NotificationSettingsFont.semi14, size: 14 * s))
                        .kerning(-0.150391)
                        .foregroundColor(.white.opacity(0.7))

                    reminderTimePickerRow(sx: sx, s: s)
                }
            }
        }
        .padding(.horizontal, pad)
        .padding(.top, pad)
        .padding(.bottom, pad + NotificationSettingsDesign.hairline)
        .background(glassCard(corner: NotificationSettingsDesign.cardCorner * s))
    }

    private func compactReminderCard(
        sx: CGFloat,
        s: CGFloat,
        title: String,
        subtitle: String,
        isOn: Binding<Bool>
    ) -> some View {
        let pad = NotificationSettingsDesign.cardInnerPad * s
        return HStack(alignment: .center, spacing: 12 * s) {
            VStack(alignment: .leading, spacing: 4 * s) {
                Text(title)
                    .font(.custom(NotificationSettingsFont.semi16, size: 16 * s))
                    .kerning(-0.3125)
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.custom(NotificationSettingsFont.regular14, size: 14 * s))
                    .kerning(-0.150391)
                    .foregroundColor(.white.opacity(0.5))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            assetToggle(isOn: isOn, sx: sx)
        }
        .padding(.horizontal, pad)
        .padding(.top, pad)
        .padding(.bottom, pad + NotificationSettingsDesign.hairline)
        .background(glassCard(corner: NotificationSettingsDesign.cardCorner * s))
    }
}

private struct NotificationDailyReminderTimePanel: View {
    @Binding var selection: Date
    var onDismiss: () -> Void

    @State private var draft: Date = Date()

    private let cyan = Color(red: 0, green: 212 / 255, blue: 1)
    private let teal = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / NotificationSettingsDesign.refWidth
            let sy = geo.size.height / NotificationSettingsDesign.refHeight
            let s = min(sx, sy)

            ZStack {
                notificationsPanelBackground(width: geo.size.width, height: geo.size.height)

                VStack(spacing: 0) {
                    HStack(spacing: 15.99 * s) {
                        Button(action: onDismiss) {
                            Image(systemName: "xmark")
                                .font(.system(size: 15 * s, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 39.97 * s, height: 39.97 * s)
                                .background(Circle().fill(Color.white.opacity(0.12)))
                        }
                        .buttonStyle(ReefSoundPlainButtonStyle())

                        VStack(alignment: .leading, spacing: 3 * s) {
                            Text("Reminder time")
                                .font(.custom(NotificationSettingsFont.semi20, size: 20 * s))
                                .kerning(-0.449219)
                                .foregroundColor(.white)
                            Text("Daily mood notification — 24h format")
                                .font(.custom(NotificationSettingsFont.regular14, size: 13 * s))
                                .kerning(-0.150391)
                                .foregroundColor(.white.opacity(0.5))
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, NotificationSettingsDesign.horizontalInset * sx)
                    .padding(.top, geo.safeAreaInsets.top + 12 * sy)

                    VStack(spacing: 20 * sy) {
                        VStack(spacing: 8 * sy) {
                            Text(NotificationReminderTimeFormat.hhmm.string(from: draft))
                                .font(.custom(NotificationSettingsFont.semi20, size: 36 * s))
                                .kerning(-0.5)
                                .foregroundColor(.white)
                                .monospacedDigit()

                            Text("Tap the wheel to set hour and minute")
                                .font(.custom(NotificationSettingsFont.regular14, size: 14 * s))
                                .foregroundColor(.white.opacity(0.45))
                        }
                        .padding(.top, 28 * sy)

                        VStack(spacing: 0) {
                            TimeOnlyWheelPicker(timeOnReferenceDay: $draft)
                                .frame(maxWidth: .infinity)
                                .frame(height: 220 * s)
                        }
                        .padding(.vertical, 12 * sy)
                        .padding(.horizontal, 8 * sx)
                        .background(
                            RoundedRectangle(cornerRadius: NotificationSettingsDesign.cardCorner * s, style: .continuous)
                                .fill(NotificationSettingsDesign.glassFill)
                                .overlay(
                                    RoundedRectangle(cornerRadius: NotificationSettingsDesign.cardCorner * s, style: .continuous)
                                        .stroke(NotificationSettingsDesign.glassStroke, lineWidth: NotificationSettingsDesign.hairline)
                                )
                        )
                        .padding(.horizontal, NotificationSettingsDesign.horizontalInset * sx)

                        Button {
                            selection = draft
                            onDismiss()
                        } label: {
                            Text("Save time")
                                .font(.custom(NotificationSettingsFont.semi16, size: 16 * s))
                                .kerning(-0.3125)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16 * sy)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [cyan, teal],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                )
                                .shadow(color: cyan.opacity(0.45), radius: 14, y: 0)
                        }
                        .buttonStyle(ReefSoundPlainButtonStyle())
                        .padding(.horizontal, NotificationSettingsDesign.horizontalInset * sx)
                        .padding(.top, 8 * sy)

                        Spacer(minLength: 0)
                    }

                    Spacer(minLength: geo.safeAreaInsets.bottom + 20 * sy)
                }
            }
            .ignoresSafeArea()
        }
        .onAppear {
            draft = selection
        }
    }

    private func notificationsPanelBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            NotificationSettingsDesign.navy

            LinearGradient(
                stops: [
                    .init(color: NotificationSettingsDesign.navy, location: 0),
                    .init(color: NotificationSettingsDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: NotificationSettingsDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(NotificationSettingsDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: NotificationSettingsDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: NotificationSettingsDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: NotificationSettingsDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: NotificationSettingsDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: NotificationSettingsDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: NotificationSettingsDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    NavigationStack {
        ProfileNotificationsSettingsView(bottomContentInset: 200, onBack: {})
    }
}
