import SwiftUI

private enum ReefTab: CaseIterable, Hashable {
    case reef
    case calendar
    case stats
    case favorites
    case profile


    var designLeading: CGFloat {
        switch self {
        case .reef: return 40.09
        case .calendar: return 112.29
        case .stats: return 184.48
        case .favorites: return 256.69
        case .profile: return 328.89
        }
    }

    var assetName: String {
        switch self {
        case .reef: return "Icon-117"
        case .calendar: return "Button"
        case .stats: return "Icon-118"
        case .favorites: return "Icon-119"
        case .profile: return "Icon-120"
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .reef: return "Reef"
        case .calendar: return "Calendar"
        case .stats: return "Stats"
        case .favorites: return "Favorites"
        case .profile: return "Profile"
        }
    }
}

private enum ReefChrome {
    static let designWidth: CGFloat = 392.98

    static let barOuterHeight: CGFloat = 79.99
   
    static let borderTopHeight: CGFloat = 0.63
   
    static let iconTopInset: CGFloat = 27.68
   
    static let iconBox: CGFloat = 23.99

    static let cyan = Color(red: 0, green: 212 / 255, blue: 1)
    static let inactiveStroke = Color.white.opacity(0.5)
    static let barBackground = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255).opacity(0.8)
    static let fabGradientTop = Color(red: 0, green: 212 / 255, blue: 1)
    static let fabGradientBottom = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)


    static let fabGapAboveTabBarTop: CGFloat = 15.99

    static let fabSize: CGFloat = 72
}

struct MainTabShellView: View {
    @StateObject private var reefStore = ReefMoodStore()

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var environmentColorScheme

    @AppStorage(FishMoodLaunchFlags.didPromptNotificationPermissionKey)
    private var didPromptNotificationPermission = false

    @AppStorage(FishMoodAppearancePreference.userDefaultsKey)
    private var appearancePreferenceRaw = FishMoodAppearancePreference.system.rawValue

    @State private var tab: ReefTab = .reef
    @State private var showMoodPicker = false
    
    @State private var moodBeingRecorded: ReefMoodKind?
    
    @State private var showMoodFishDetail = false
    
    @State private var showCalendarFishDetail = false
    @State private var calendarFishDetailDate = Date()
    @State private var showNewWeekCelebration = false
    @State private var celebrationEmojis: [String] = []
    @State private var moodDetailSnapshot: ReefMoodSnapshot?

 
    private func fabButtonBottomPadding(safeBottom: CGFloat) -> CGFloat {
        safeBottom + ReefChrome.barOuterHeight + ReefChrome.fabGapAboveTabBarTop
    }

    private var aquariumHeroSnapshot: ReefMoodSnapshot? {
        reefStore.heroSnapshotForAquarium()
    }

 
    private var aquariumBackdropAssetName: String {
        let names = ["Container-11", "Container-12", "Container-13", "Container-14"]
        let weekStart = reefStore.reefWeekIntervalStart(for: Date())
        let weekBucket = abs(Int(weekStart.timeIntervalSince1970 / 86400)) % names.count
        if let mood = reefStore.latestMoodKindInCurrentReefWeek() {
            let idx = (mood.reefBackdropVariantIndex + weekBucket) % names.count
            return names[idx]
        }
        return names[weekBucket % names.count]
    }

    private var reefAppearancePreferenceResolved: FishMoodAppearancePreference {
        FishMoodAppearancePreference(rawValue: appearancePreferenceRaw) ?? .system
    }

    var body: some View {
        GeometryReader { geo in
            let safeBottom = geo.safeAreaInsets.bottom
            let bottomInset = shellBottomContentInset(safeBottom: safeBottom)

            ZStack {
                Group {
                    switch tab {
                        case .reef:
                            AquariumHomeView(
                                currentDay: reefStore.ordinalDayInAquariumWeek(),
                                weekSnapshots: reefStore.weekMoodSnapshotsOrdered(),
                                onFishTap: { snap in
                                    moodDetailSnapshot = snap
                                    showMoodFishDetail = true
                                },
                                bottomContentInset: bottomInset,
                                ambientSceneMood: reefStore.latestMoodKindInCurrentReefWeek(),
                                reefBackdropAssetName: aquariumBackdropAssetName,
                                reefAppearancePreference: reefAppearancePreferenceResolved,
                                reefEnvironmentColorScheme: environmentColorScheme
                            )
                    case .calendar:
                        WeeklyCalendarView(
                            bottomContentInset: bottomInset,
                            onFishDaySelected: { date in
                                calendarFishDetailDate = date
                                showCalendarFishDetail = true
                            }
                        )
                        .environmentObject(reefStore)
                    case .stats:
                        AnalyticsInsightsView(bottomContentInset: bottomInset)
                            .environmentObject(reefStore)
                    case .favorites:
                        MeditationModeView(bottomContentInset: bottomInset)
                    case .profile:
                        ProfileTabView(bottomContentInset: bottomInset)
                            .environmentObject(reefStore)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)

                if tab == .calendar, showCalendarFishDetail,
                   let snap = reefStore.snapshot(onDayContaining: calendarFishDetailDate)
                {
                    CalendarFishDayDetailOverlay(
                        snapshot: snap,
                        date: calendarFishDetailDate,
                        onDismiss: { showCalendarFishDetail = false }
                    )
                    .transition(.opacity)
                    .zIndex(10)
                }

                if tab == .reef, showMoodFishDetail,
                   let snap = moodDetailSnapshot ?? aquariumHeroSnapshot
                {
                    GeometryReader { detailGeo in
                        let tabBarBlock = ReefChrome.barOuterHeight + detailGeo.safeAreaInsets.bottom
                        MoodFishDetailOverlay(snapshot: snap, onDismiss: {
                            showMoodFishDetail = false
                            moodDetailSnapshot = nil
                        })
                            .frame(width: detailGeo.size.width, height: detailGeo.size.height - tabBarBlock)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    }
                    .ignoresSafeArea(edges: .bottom)
                    .transition(.opacity)
                    .zIndex(2)
                }

                if let kind = moodBeingRecorded {
                    MoodRecordingSheetView(
                        mood: kind,
                        onBack: {
                            moodBeingRecorded = nil
                            showMoodPicker = true
                            showMoodFishDetail = false
                            showCalendarFishDetail = false
                        },
                        onDismiss: {
                            moodBeingRecorded = nil
                            showMoodPicker = false
                            showMoodFishDetail = false
                            showCalendarFishDetail = false
                        },
                        onAddToReef: { note, intensity in
                            let clamped = min(5, max(1, intensity))
                            reefStore.addOrReplaceEntry(mood: kind, note: note, intensity: clamped)
                            moodBeingRecorded = nil
                            showMoodPicker = false
                            showMoodFishDetail = false
                            showCalendarFishDetail = false
                        }
                    )
                    .transition(.opacity)
                    .zIndex(25)
                } else if showMoodPicker {
                    AddFishMoodPickerView(
                        onDismiss: {
                            showMoodPicker = false
                            moodBeingRecorded = nil
                            showMoodFishDetail = false
                            showCalendarFishDetail = false
                        },
                        onSelectMood: { mood in
                            moodBeingRecorded = mood
                            showMoodPicker = false
                            showMoodFishDetail = false
                            showCalendarFishDetail = false
                        }
                    )
                    .transition(.opacity)
                    .zIndex(25)
                }

                if showNewWeekCelebration {
                    NewWeekCelebrationOverlay(emojis: celebrationEmojis) {
                        reefStore.finalizeNewAquariumWeekRoll()
                        showNewWeekCelebration = false
                        ReefNotificationScheduler.shared.rescheduleFromSavedPrefs()
                    }
                    .transition(.opacity)
                    .zIndex(50)
                }


                bottomChrome(
                    safeBottom: safeBottom,
                    showFab: tab == .reef && !showMoodPicker && moodBeingRecorded == nil
                )
                    .zIndex(8)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea(edges: .bottom)
        .animation(.easeOut(duration: 0.2), value: showMoodPicker)
        .animation(.easeOut(duration: 0.2), value: moodBeingRecorded?.rawValue)
        .animation(.easeOut(duration: 0.2), value: showMoodFishDetail)
        .animation(.easeOut(duration: 0.2), value: showCalendarFishDetail)
        .environmentObject(reefStore)
        .onAppear {
            reefStore.ensureAquariumWeekCursorInitialized()
            evaluateWeekRollCelebrationIfNeeded()
            promptNotificationPermissionOnFirstLaunchIfNeeded()
            ReefNotificationScheduler.shared.rescheduleFromSavedPrefs()
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                reefStore.ensureAquariumWeekCursorInitialized()
                evaluateWeekRollCelebrationIfNeeded()
            }
        }
        .onChange(of: tab) { newTab in
            if newTab != .reef {
                showMoodFishDetail = false
                moodDetailSnapshot = nil
            }
            if newTab != .calendar {
                showCalendarFishDetail = false
            }
        }
    }

    private func evaluateWeekRollCelebrationIfNeeded() {
        guard reefStore.detectNewAquariumWeekTransition() else { return }
        celebrationEmojis = reefStore.emojiTrailForPendingWeekRoll()
        showNewWeekCelebration = true
    }

    private func promptNotificationPermissionOnFirstLaunchIfNeeded() {
        guard !didPromptNotificationPermission else { return }
        ReefNotificationScheduler.shared.requestAuthorization { _ in
            didPromptNotificationPermission = true
            ReefNotificationScheduler.shared.rescheduleFromSavedPrefs()
        }
    }


    private func shellBottomContentInset(safeBottom: CGFloat) -> CGFloat {
        tab == .reef
            ? reefTabBottomContentInset(safeBottom: safeBottom)
            : tabStripOnlyBottomInset(safeBottom: safeBottom)
    }

 
    private func reefTabBottomContentInset(safeBottom: CGFloat) -> CGFloat {
        fabButtonBottomPadding(safeBottom: safeBottom) + ReefChrome.fabSize + 28
    }

   
    private func tabStripOnlyBottomInset(safeBottom: CGFloat) -> CGFloat {
        safeBottom + ReefChrome.barOuterHeight + 24
    }

    private func tabPlaceholder(title: String) -> some View {
        ZStack {
            Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255).ignoresSafeArea()
            Text(title)
                .foregroundStyle(.white.opacity(0.6))
                .font(.title2)
        }
    }

    private func bottomChrome(safeBottom: CGFloat, showFab: Bool = true) -> some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                barStrip
                    .frame(height: ReefChrome.barOuterHeight)
                    .padding(.bottom, safeBottom)
            }

            if showFab {
                Button {
                    moodBeingRecorded = nil
                    showMoodFishDetail = false
                    moodDetailSnapshot = nil
                    showCalendarFishDetail = false
                    showMoodPicker = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: ReefChrome.fabSize, height: ReefChrome.fabSize)
                        .background(
                            LinearGradient(
                                colors: [ReefChrome.fabGradientTop, ReefChrome.fabGradientBottom],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Circle())
                        .shadow(color: Color(red: 0, green: 212 / 255, blue: 1).opacity(0.6), radius: 20)
                        .shadow(color: Color.black.opacity(0.3), radius: 12, y: 8)
                }
                .buttonStyle(ReefSoundPlainButtonStyle())
                .padding(.bottom, fabButtonBottomPadding(safeBottom: safeBottom))
                .accessibilityLabel("Add mood")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea(edges: .bottom)
    }

    private var barStrip: some View {
        ZStack(alignment: .top) {
            ReefChrome.barBackground

            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(height: ReefChrome.borderTopHeight)

                GeometryReader { geo in
                    let sx = geo.size.width / ReefChrome.designWidth
                    let stackMidY = ReefChrome.iconTopInset + (ReefChrome.iconBox + 4 + 4) / 2

                    ZStack(alignment: .topLeading) {
                        ForEach(ReefTab.allCases, id: \.self) { tabCase in
                            cssTabItem(tabCase)
                                .position(
                                    x: tabCase.designLeading * sx + ReefChrome.iconBox / 2,
                                    y: stackMidY
                                )
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                .frame(height: ReefChrome.barOuterHeight - ReefChrome.borderTopHeight)
                .background(ReefChrome.barBackground)
            }
        }
        .frame(height: ReefChrome.barOuterHeight)
    }

    @ViewBuilder
    private func cssTabItem(_ tabCase: ReefTab) -> some View {
        let active = tab == tabCase
        Button {
            tab = tabCase
        } label: {
            VStack(spacing: 4) {
                Image(tabCase.assetName)
                    .renderingMode(.template)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: ReefChrome.iconBox, height: ReefChrome.iconBox)
                    .foregroundStyle(active ? ReefChrome.cyan : ReefChrome.inactiveStroke)

                Capsule()
                    .fill(active ? ReefChrome.cyan : Color.clear)
                    .frame(width: 31.99, height: 4)
            }
            .accessibilityLabel(Text(tabCase.accessibilityLabel))
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
    }
}

#Preview {
    MainTabShellView()
}
