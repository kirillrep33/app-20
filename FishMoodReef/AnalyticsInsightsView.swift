import SwiftUI


private enum AnalyticsDesign {
    static let refWidth: CGFloat = 392.98
    static let refHeight: CGFloat = 852.72
    static let contentWidth: CGFloat = 345
    static let horizontalInset: CGFloat = 23.9905
    static let titleTopPad: CGFloat = 74
    static let sectionGap: CGFloat = 23.99
    static let cardCorner: CGFloat = 24
    static let cardBorder: CGFloat = 0.629776
    static let glassFill = Color.white.opacity(0.1)
    static let glassStroke = Color.white.opacity(0.2)
    static let reefImage = "Container-11"
   
    static let iconAvgIntensity = "Icon-121"
    static let iconStreak = "Icon-122"
    static let iconEntries = "Icon-123"
    static let dominantEmotionArt = "Container-15"
    static let highlightCalmArt = "Container-16"
    static let highlightIntenseArt = "Container-17"
    static let navy = Color(red: 10 / 255, green: 37 / 255, blue: 64 / 255)
    static let tealTint = Color(red: 20 / 255, green: 184 / 255, blue: 166 / 255)
    static let violetTint = Color(red: 139 / 255, green: 92 / 255, blue: 246 / 255)
    /// Matches calendar month chevrons (`WeeklyCalendarDesign.navButton`).
    static let monthNavButton: CGFloat = 39.97
}

private enum AnalyticsFont {
    static let semi20 = "Inter_24pt-SemiBold"
    static let semi18 = "Inter_18pt-SemiBold"
    static let semi16 = "Inter_18pt-SemiBold"
    static let regular14 = "Inter_18pt-Regular"
    static let regular16 = "Inter_18pt-Regular"
    static let regular20 = "Inter_18pt-Regular"
    static let regular24 = "Inter_24pt-Regular"
    static let chart12 = "Inter_18pt-Regular"
}

private enum AnalyticsPalette {
    static let cyan = Color(red: 0, green: 212 / 255, blue: 1)
    static let gold = Color(red: 1, green: 200 / 255, blue: 87 / 255)
    static let coral = Color(red: 1, green: 107 / 255, blue: 129 / 255)
    static let emerald = Color(red: 16 / 255, green: 185 / 255, blue: 129 / 255)
    static let mutedLabel = Color.white.opacity(0.5)
    static let gridDash = Color.white.opacity(0.1)
    static let axisLine = Color.white.opacity(0.5)
}

private enum InsightsPeriod: String, CaseIterable {
    case month = "Month"
    case year = "Year"
}

struct AnalyticsInsightsView: View {
    var bottomContentInset: CGFloat = 140

    @EnvironmentObject private var reefStore: ReefMoodStore

    @State private var insightsMonth = AnalyticsInsightsView.monthStart(containing: Date())
    @State private var insightsYear = Calendar.current.component(.year, from: Date())
    @State private var insightsPeriod: InsightsPeriod = .month

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / AnalyticsDesign.refWidth
            let sy = geo.size.height / AnalyticsDesign.refHeight
            let s = min(sx, sy)
            let scopeEntries: [PersistedMoodEntry] = {
                switch insightsPeriod {
                case .month:
                    return reefStore.entries(inMonthContaining: insightsMonth)
                case .year:
                    var c = DateComponents()
                    c.year = insightsYear
                    c.month = 1
                    c.day = 1
                    let d = Calendar.current.date(from: c) ?? Date()
                    return reefStore.entries(inYearContaining: d)
                }
            }()

            ZStack(alignment: .top) {
                analyticsBackground(width: geo.size.width, height: geo.size.height)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: AnalyticsDesign.sectionGap * sy) {
                        Text("Your Reef Insights")
                            .font(.custom(AnalyticsFont.semi20, size: 20 * s))
                            .kerning(-0.449219)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Picker("Period", selection: $insightsPeriod) {
                            ForEach(InsightsPeriod.allCases, id: \.self) { p in
                                Text(p.rawValue).tag(p)
                            }
                        }
                        .pickerStyle(.segmented)
                        .tint(Color.white.opacity(0.35))

                        Group {
                            switch insightsPeriod {
                            case .month:
                                insightsMonthNavRow(sx: sx, sy: sy, s: s)
                            case .year:
                                insightsYearNavRow(sx: sx, sy: sy, s: s)
                            }
                        }

                        statCardsColumn(sx: sx, sy: sy, s: s, scopeEntries: scopeEntries, period: insightsPeriod)

                        dominantEmotionCard(sx: sx, sy: sy, s: s, scopeEntries: scopeEntries)

                        emotionalCompositionCard(sx: sx, sy: sy, s: s, scopeEntries: scopeEntries)

                        intensityByWeekdayCard(sx: sx, sy: sy, s: s)

                        highlightsColumn(sx: sx, sy: sy, s: s, scopeEntries: scopeEntries)

                        Spacer(minLength: bottomContentInset)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AnalyticsDesign.horizontalInset * sx)
                    .padding(.top, geo.safeAreaInsets.top + AnalyticsDesign.titleTopPad * sy)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }

    private static func monthStart(containing date: Date) -> Date {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: date)
        return cal.date(from: comps) ?? date
    }

    private var insightsMonthTitle: String {
        let cal = Calendar.current
        let y = cal.component(.year, from: insightsMonth)
        let m = cal.component(.month, from: insightsMonth)
        guard let anchor = cal.date(from: DateComponents(year: y, month: m, day: 1)) else { return "\(y)" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "MMMM"
        return "\(f.string(from: anchor)) \(y)"
    }

    private func shiftInsightsMonth(_ delta: Int) {
        guard let next = Calendar.current.date(byAdding: .month, value: delta, to: insightsMonth) else { return }
        insightsMonth = Self.monthStart(containing: next)
    }

    private func insightsMonthNavRow(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        HStack(spacing: 0) {
            insightsMonthNavButton(direction: -1, sx: sx, sy: sy)
            Spacer(minLength: 0)
            Text(insightsMonthTitle)
                .font(.custom(AnalyticsFont.semi20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundStyle(.white)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
            insightsMonthNavButton(direction: 1, sx: sx, sy: sy)
        }
        .frame(height: AnalyticsDesign.monthNavButton * sy)
    }

    private func insightsMonthNavButton(direction: Int, sx: CGFloat, sy: CGFloat) -> some View {
        Button {
            shiftInsightsMonth(direction)
        } label: {
            Image(systemName: direction < 0 ? "chevron.left" : "chevron.right")
                .font(.system(size: 14 * min(sx, sy), weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: AnalyticsDesign.monthNavButton * sx, height: AnalyticsDesign.monthNavButton * sy)
                .contentShape(Circle())
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
        .accessibilityLabel(direction < 0 ? "Previous month" : "Next month")
    }

    private func insightsYearNavRow(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        HStack(spacing: 0) {
            insightsYearNavButton(direction: -1, sx: sx, sy: sy)
            Spacer(minLength: 0)
            Text(verbatim: "\(insightsYear)")
                .font(.custom(AnalyticsFont.semi20, size: 20 * s))
                .kerning(-0.449219)
                .foregroundStyle(.white)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
            insightsYearNavButton(direction: 1, sx: sx, sy: sy)
        }
        .frame(height: AnalyticsDesign.monthNavButton * sy)
    }

    private func insightsYearNavButton(direction: Int, sx: CGFloat, sy: CGFloat) -> some View {
        Button {
            insightsYear += direction
        } label: {
            Image(systemName: direction < 0 ? "chevron.left" : "chevron.right")
                .font(.system(size: 14 * min(sx, sy), weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: AnalyticsDesign.monthNavButton * sx, height: AnalyticsDesign.monthNavButton * sy)
                .contentShape(Circle())
        }
        .buttonStyle(ReefSoundPlainButtonStyle())
        .accessibilityLabel(direction < 0 ? "Previous year" : "Next year")
    }

   

    private func analyticsBackground(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            AnalyticsDesign.navy

            LinearGradient(
                stops: [
                    .init(color: AnalyticsDesign.navy, location: 0),
                    .init(color: AnalyticsDesign.tealTint.opacity(0.1), location: 0.5),
                    .init(color: AnalyticsDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(AnalyticsDesign.reefImage)
                .resizable()
                .scaledToFill()
                .brightness(-0.06)
                .frame(width: width, height: height)
                .clipped()
                .blendMode(.multiply)
                .opacity(0.92)

            LinearGradient(
                stops: [
                    .init(color: AnalyticsDesign.navy.opacity(0.35), location: 0),
                    .init(color: Color.clear, location: 0.45),
                    .init(color: AnalyticsDesign.tealTint.opacity(0.08), location: 0.72),
                    .init(color: AnalyticsDesign.violetTint.opacity(0.06), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                stops: [
                    .init(color: AnalyticsDesign.navy, location: 0),
                    .init(color: Color.clear, location: 0.42),
                    .init(color: AnalyticsDesign.tealTint.opacity(0.1), location: 0.62),
                    .init(color: AnalyticsDesign.violetTint.opacity(0.1), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .allowsHitTesting(false)
    }

   

    private func statCardsColumn(
        sx: CGFloat, sy: CGFloat, s: CGFloat,
        scopeEntries: [PersistedMoodEntry],
        period: InsightsPeriod
    ) -> some View {
        let avgStr = reefStore.averageIntensity(allEntries: scopeEntries).map { String(format: "%.1f", $0) } ?? "—"
        let streakStr = "\(reefStore.moodLoggingStreak())"
        let totalStr = "\(scopeEntries.count)"
        let entriesTitle = period == .month ? "Entries This Month" : "Entries This Year"
        return VStack(spacing: (117.23 - 101.24) * sy) {
            insightStatRow(
                sx: sx, sy: sy, s: s,
                iconBg: AnalyticsPalette.cyan.opacity(0.2),
                title: "Avg Intensity",
                value: avgStr,
                assetName: AnalyticsDesign.iconAvgIntensity
            )
            insightStatRow(
                sx: sx, sy: sy, s: s,
                iconBg: AnalyticsPalette.gold.opacity(0.2),
                title: "Logging streak",
                value: streakStr,
                assetName: AnalyticsDesign.iconStreak
            )
            insightStatRow(
                sx: sx, sy: sy, s: s,
                iconBg: AnalyticsPalette.coral.opacity(0.2),
                title: entriesTitle,
                value: totalStr,
                assetName: AnalyticsDesign.iconEntries
            )
        }
    }

    private func insightStatRow(
        sx: CGFloat, sy: CGFloat, s: CGFloat,
        iconBg: Color,
        title: String,
        value: String,
        assetName: String
    ) -> some View {
        let rowH = 101.24 * sy
        let circle = 47.98 * sx
        let pad = EdgeInsets(
            top: 24 * sy,
            leading: 23.9905 * sx,
            bottom: 24 * sy,
            trailing: 24 * sx
        )

        return HStack(alignment: .center, spacing: 15.99 * sx) {
            ZStack {
                Circle()
                    .fill(iconBg)
                Image(assetName)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 23.99 * s, height: 23.99 * s)
            }
            .frame(width: circle, height: circle)

            VStack(alignment: .leading, spacing: 2 * sy) {
                Text(title)
                    .font(.custom(AnalyticsFont.regular14, size: 14 * s))
                    .kerning(-0.150391)
                    .foregroundStyle(AnalyticsPalette.mutedLabel)
                Text(value)
                    .font(.custom(AnalyticsFont.regular24, size: 24 * s))
                    .kerning(0.0703125)
                    .foregroundStyle(.white)
            }
            Spacer(minLength: 0)
        }
        .padding(pad)
        .frame(height: rowH)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AnalyticsDesign.glassFill)
        .overlay(
            RoundedRectangle(cornerRadius: AnalyticsDesign.cardCorner * sx, style: .continuous)
                .stroke(AnalyticsDesign.glassStroke, lineWidth: AnalyticsDesign.cardBorder)
        )
        .clipShape(RoundedRectangle(cornerRadius: AnalyticsDesign.cardCorner * sx, style: .continuous))
    }

 

    private func dominantEmotionCard(sx: CGFloat, sy: CGFloat, s: CGFloat, scopeEntries: [PersistedMoodEntry]) -> some View {
        let cardW = AnalyticsDesign.contentWidth * sx
        let pad = 24.6203 * sx
        let titleToBodyGap = 2 * sy
        let dominant = reefStore.dominantMood(in: scopeEntries)

        return VStack(alignment: .leading, spacing: titleToBodyGap) {
            Text("Dominant Emotion")
                .font(.custom(AnalyticsFont.semi18, size: 18 * s))
                .kerning(-0.439453)
                .foregroundStyle(.white)

            HStack(alignment: .center, spacing: 15.99 * sx) {
                Image(AnalyticsDesign.dominantEmotionArt)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 110 * s, height: 110 * s)
                    .shadow(color: AnalyticsPalette.emerald.opacity(0.6), radius: 22.5 * s)

                VStack(alignment: .leading, spacing: 0) {
                    Text(dominant?.0.title ?? "—")
                        .font(.custom(AnalyticsFont.regular20, size: 20 * s))
                        .kerning(-0.449219)
                        .foregroundStyle(.white)
                    Text(
                        dominant.map { $0.1 == 1 ? "1 entry" : "\($0.1) entries" }
                            ?? "No entries this period"
                    )
                        .font(.custom(AnalyticsFont.regular16, size: 16 * s))
                        .kerning(-0.3125)
                        .foregroundStyle(AnalyticsPalette.mutedLabel)
                        .padding(.top, 4 * sy)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, pad)
        .padding(.top, pad)
        .padding(.bottom, 0.629776 * sy)
        .frame(width: cardW, alignment: .leading)
        .background(AnalyticsDesign.glassFill)
        .overlay(
            RoundedRectangle(cornerRadius: AnalyticsDesign.cardCorner * sx, style: .continuous)
                .stroke(AnalyticsDesign.glassStroke, lineWidth: AnalyticsDesign.cardBorder)
        )
        .clipShape(RoundedRectangle(cornerRadius: AnalyticsDesign.cardCorner * sx, style: .continuous))
    }

   

    private func emotionalCompositionCard(sx: CGFloat, sy: CGFloat, s: CGFloat, scopeEntries: [PersistedMoodEntry]) -> some View {
        let chartH = 300 * sy
        let cardW = AnalyticsDesign.contentWidth * sx
        let pad = 24.6203 * sx
        let gap = 15.99 * sy
        let composition = reefStore.moodComposition(in: scopeEntries)
        let slices = pieSlices(from: composition)
        let tooltip = pieTooltipText(composition: composition, scopeEntries: scopeEntries)

        return VStack(alignment: .leading, spacing: gap) {
            Text("Emotional Composition")
                .font(.custom(AnalyticsFont.semi18, size: 18 * s))
                .kerning(-0.439453)
                .foregroundStyle(.white)

            ZStack(alignment: .topLeading) {
                EmotionalPieChart(s: s, slices: slices)
                    .frame(height: chartH)
                    .frame(maxWidth: .infinity)

               
                Text(tooltip)
                    .font(.custom(AnalyticsFont.regular16, size: 16 * s))
                    .kerning(-0.3125)
                    .foregroundStyle(.black)
                    .padding(.horizontal, 10.5 * sx)
                    .padding(.top, 10.5 * sy)
                    .padding(.bottom, 0.629776 * sy)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .stroke(Color(red: 204 / 255, green: 204 / 255, blue: 204 / 255), lineWidth: AnalyticsDesign.cardBorder)
                    )
                    .offset(x: (178.21 - 23.9905 - 24.6203) * sx, y: 125.48 * sy)
            }
            .frame(height: chartH)
        }
        .padding(.horizontal, pad)
        .padding(.top, pad)
        .padding(.bottom, 0.629776 * sy)
        .frame(width: cardW, alignment: .leading)
        .background(AnalyticsDesign.glassFill)
        .overlay(
            RoundedRectangle(cornerRadius: AnalyticsDesign.cardCorner * sx, style: .continuous)
                .stroke(AnalyticsDesign.glassStroke, lineWidth: AnalyticsDesign.cardBorder)
        )
        .clipShape(RoundedRectangle(cornerRadius: AnalyticsDesign.cardCorner * sx, style: .continuous))
    }

   

    private func intensityByWeekdayCard(sx: CGFloat, sy: CGFloat, s: CGFloat) -> some View {
        let chartH = 300 * sy
        let cardW = AnalyticsDesign.contentWidth * sx
        let pad = 24.6203 * sx
        let gap = 15.99 * sy
        let weekdayVals: [Double?] = {
            switch insightsPeriod {
            case .month:
                return reefStore.averageIntensityByWeekday(inMonthContaining: insightsMonth)
            case .year:
                var c = DateComponents()
                c.year = insightsYear
                c.month = 1
                c.day = 1
                let d = Calendar.current.date(from: c) ?? Date()
                return reefStore.averageIntensityByWeekday(inYearContaining: d)
            }
        }()

        return VStack(alignment: .leading, spacing: gap) {
            Text("Intensity by Weekday")
                .font(.custom(AnalyticsFont.semi18, size: 18 * s))
                .kerning(-0.439453)
                .foregroundStyle(.white)

            WeekdayIntensityLineChart(s: s, weekdayValues: weekdayVals)
                .frame(height: chartH)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, pad)
        .padding(.top, pad)
        .padding(.bottom, 0.629776 * sy)
        .frame(width: cardW, alignment: .leading)
        .background(AnalyticsDesign.glassFill)
        .overlay(
            RoundedRectangle(cornerRadius: AnalyticsDesign.cardCorner * sx, style: .continuous)
                .stroke(AnalyticsDesign.glassStroke, lineWidth: AnalyticsDesign.cardBorder)
        )
        .clipShape(RoundedRectangle(cornerRadius: AnalyticsDesign.cardCorner * sx, style: .continuous))
    }

    

    private func highlightsColumn(sx: CGFloat, sy: CGFloat, s: CGFloat, scopeEntries: [PersistedMoodEntry]) -> some View {
        let hi = reefStore.highlightCalmAndIntense(in: scopeEntries)

        return VStack(spacing: (145.22 - 129.23) * sy) {
            highlightCard(
                sx: sx, sy: sy, s: s,
                title: "Most Calm Day",
                mood: hi.calm?.mood ?? .calm,
                intensityLevel: hi.calm?.intensity,
                fallbackSubtitle: "No calm entries yet",
                iconAsset: AnalyticsDesign.highlightCalmArt,
                iconGlow: AnalyticsPalette.gold.opacity(0.6)
            )
            highlightCard(
                sx: sx, sy: sy, s: s,
                title: "Most Intense Day",
                mood: hi.intense?.mood ?? .joy,
                intensityLevel: hi.intense?.intensity,
                fallbackSubtitle: "No entries yet",
                iconAsset: AnalyticsDesign.highlightIntenseArt,
                iconGlow: AnalyticsPalette.cyan.opacity(0.6)
            )
        }
    }

   
    private func highlightIntensityRow(sx: CGFloat, sy: CGFloat, s: CGFloat, level: Int) -> some View {
        let clamped = min(5, max(1, level))
        return HStack(alignment: .center, spacing: 7.99 * sx) {
            Text("Intensity:")
                .font(.custom(AnalyticsFont.regular16, size: 16 * s))
                .kerning(-0.3125)
                .foregroundStyle(AnalyticsPalette.mutedLabel)

            HStack(alignment: .center, spacing: 4 * sx) {
                ForEach(1 ... 5, id: \.self) { i in
                    Circle()
                        .fill(i <= clamped ? AnalyticsPalette.gold : Color.white.opacity(0.2))
                        .frame(width: 7.99 * s, height: 7.99 * s)
                }
            }
        }
        .frame(height: 24 * sy)
    }

    private func pieSlices(from composition: [(kind: ReefMoodKind, fraction: Double)]) -> [(title: String, color: Color, fraction: Double)] {
        guard !composition.isEmpty else {
            return [("No data", Color.white.opacity(0.25), 1)]
        }
        let top = Array(composition.prefix(3))
        let sum = top.reduce(0.0) { $0 + $1.fraction }
        let scale = sum > 0 ? 1 / sum : 1.0
        return top.map { ($0.kind.title, $0.kind.accent, $0.fraction * scale) }
    }

    private func pieTooltipText(composition: [(kind: ReefMoodKind, fraction: Double)], scopeEntries: [PersistedMoodEntry]) -> String {
        guard let first = composition.first, !scopeEntries.isEmpty else {
            return "No data"
        }
        let count = scopeEntries.filter { $0.mood == first.kind }.count
        return "\(first.kind.title) : \(count)"
    }

    private func highlightCard(
        sx: CGFloat, sy: CGFloat, s: CGFloat,
        title: String,
        mood: ReefMoodKind,
        intensityLevel: Int?,
        fallbackSubtitle: String,
        iconAsset: String,
        iconGlow: Color
    ) -> some View {
        let cardW = AnalyticsDesign.contentWidth * sx
        let pad = 24.6204 * sx

        return VStack(alignment: .leading, spacing: 12 * sy) {
            Text(title)
                .font(.custom(AnalyticsFont.semi16, size: 16 * s))
                .kerning(-0.3125)
                .foregroundStyle(.white)

            HStack(alignment: .center, spacing: 12 * sx) {
                Image(iconAsset)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 61 * s, height: 61 * s)
                    .shadow(color: iconGlow, radius: 19 * s)

                VStack(alignment: .leading, spacing: 0) {
                    Text(mood.title)
                        .font(.custom(AnalyticsFont.regular16, size: 16 * s))
                        .kerning(-0.3125)
                        .foregroundStyle(.white)
                    if let intensityLevel {
                        highlightIntensityRow(sx: sx, sy: sy, s: s, level: intensityLevel)
                            .padding(.top, 4 * sy)
                    } else {
                        Text(fallbackSubtitle)
                            .font(.custom(AnalyticsFont.regular14, size: 14 * s))
                            .kerning(-0.150391)
                            .foregroundStyle(AnalyticsPalette.mutedLabel)
                            .padding(.top, 4 * sy)
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, pad)
        .padding(.top, pad)
        .padding(.bottom, 0.629776 * sy)
        .frame(width: cardW, alignment: .leading)
        .background(AnalyticsDesign.glassFill)
        .overlay(
            RoundedRectangle(cornerRadius: AnalyticsDesign.cardCorner * sx, style: .continuous)
                .stroke(AnalyticsDesign.glassStroke, lineWidth: AnalyticsDesign.cardBorder)
        )
        .clipShape(RoundedRectangle(cornerRadius: AnalyticsDesign.cardCorner * sx, style: .continuous))
    }
}


private struct EmotionalPieChart: View {
    let s: CGFloat

    let slices: [(title: String, color: Color, fraction: Double)]

    var body: some View {
        GeometryReader { geo in
            let r = min(geo.size.width, geo.size.height) * 0.24
            let c = CGPoint(x: geo.size.width * 0.48, y: geo.size.height * 0.5)
            ZStack {
                pieSegments(center: c, radius: r)
                Circle()
                    .stroke(Color.white, lineWidth: 1 * s)
                    .frame(width: r * 2, height: r * 2)
                    .position(c)

                legendOverlay(in: geo.size)
            }
        }
    }

    private func pieSegments(center: CGPoint, radius: CGFloat) -> some View {
        Canvas { context, _ in
            var start = Angle.degrees(-90)
            for slice in slices {
                let sweep = Angle.degrees(360 * slice.fraction)
                var path = Path()
                path.move(to: center)
                path.addArc(center: center, radius: radius, startAngle: start, endAngle: start + sweep, clockwise: false)
                path.closeSubpath()
                context.fill(path, with: .color(slice.color))
                context.stroke(path, with: .color(.white), lineWidth: 1 * s)
                start += sweep
            }
        }
    }

    private func legendOverlay(in size: CGSize) -> some View {
        let fs = 12 * s
        let slots: [(x: CGFloat, y: CGFloat)] = [
            (size.width * 0.78, size.height * 0.22),
            (size.width * 0.12, size.height * 0.52),
            (size.width * 0.78, size.height * 0.78)
        ]
        let top = Array(slices.prefix(3))
        return ZStack {
            ForEach(0 ..< min(top.count, slots.count), id: \.self) { idx in
                let slice = top[idx]
                Text(slice.title)
                    .font(.custom(AnalyticsFont.chart12, size: fs))
                    .foregroundStyle(slice.color)
                    .position(x: slots[idx].x, y: slots[idx].y)
            }
        }
    }
}



private struct WeekdayIntensityLineChart: View {
    let s: CGFloat
   
    let weekdayValues: [Double?]

    private let weekdayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        GeometryReader { geo in
            let plot = geo.size
            Canvas { context, _ in
                drawGrid(in: plot, context: &context)
                drawAxes(in: plot, context: &context)
                drawLine(in: plot, context: &context)
                drawPoints(in: plot, context: &context)
            }
            labelsOverlay(size: plot)
        }
    }

    private func plotRect(_ size: CGSize) -> CGRect {
        let left = size.width * 0.22
        let right = size.width * 0.02
        let top = size.height * 0.02
        let bottom = size.height * 0.14
        return CGRect(
            x: left,
            y: top,
            width: size.width - left - right,
            height: size.height - top - bottom
        )
    }

    private func drawGrid(in size: CGSize, context: inout GraphicsContext) {
        let r = plotRect(size)
        let dash: CGFloat = 4 * s
        for i in 0 ..< 5 {
            let t = CGFloat(i) / 4
            let y = r.maxY - t * r.height
            var p = Path()
            p.move(to: CGPoint(x: r.minX, y: y))
            p.addLine(to: CGPoint(x: r.maxX, y: y))
            context.stroke(p, with: .color(AnalyticsPalette.gridDash), style: StrokeStyle(lineWidth: 1 * s, dash: [dash, dash]))
        }
        for i in 1 ..< 7 {
            let t = CGFloat(i) / 7
            let x = r.minX + t * r.width
            var p = Path()
            p.move(to: CGPoint(x: x, y: r.minY))
            p.addLine(to: CGPoint(x: x, y: r.maxY))
            context.stroke(p, with: .color(AnalyticsPalette.gridDash), style: StrokeStyle(lineWidth: 1 * s, dash: [dash, dash]))
        }
    }

    private func drawAxes(in size: CGSize, context: inout GraphicsContext) {
        let r = plotRect(size)
        var bottom = Path()
        bottom.move(to: CGPoint(x: r.minX, y: r.maxY))
        bottom.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        context.stroke(bottom, with: .color(AnalyticsPalette.axisLine), lineWidth: 1 * s)

        var left = Path()
        left.move(to: CGPoint(x: r.minX, y: r.minY))
        left.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        context.stroke(left, with: .color(AnalyticsPalette.axisLine), lineWidth: 1 * s)
    }

    private func yForIntensity(_ v: Double, in r: CGRect) -> CGFloat {
        let clamped = min(5, max(1, v))
        let t = (clamped - 1) / 4
        return r.maxY - CGFloat(t) * r.height
    }

    private func weekdayPlotPoints(in r: CGRect) -> [CGPoint] {
        guard weekdayValues.count == 7 else { return [] }
        var pts: [CGPoint] = []
        for i in 0 ..< 7 {
            guard let v = weekdayValues[i] else { continue }
            let x = r.minX + (CGFloat(i) + 0.5) / 7 * r.width
            pts.append(CGPoint(x: x, y: yForIntensity(v, in: r)))
        }
        return pts
    }

    private func drawLine(in size: CGSize, context: inout GraphicsContext) {
        let r = plotRect(size)
        let pts = weekdayPlotPoints(in: r)
        guard pts.count >= 2 else { return }
        let stroke = StrokeStyle(lineWidth: 3 * s, lineCap: .round, lineJoin: .round)
        if pts.count == 2 {
            var p = Path()
            p.move(to: pts[0])
            p.addLine(to: pts[1])
            context.stroke(p, with: .color(AnalyticsPalette.cyan), style: stroke)
            return
        }
        let line = smoothCurveThrough(points: pts)
        context.stroke(line, with: .color(AnalyticsPalette.cyan), style: stroke)
    }


    private func smoothCurveThrough(points: [CGPoint]) -> Path {
        guard points.count >= 2 else { return Path() }
        var path = Path()
        path.move(to: points[0])
        guard points.count >= 3 else {
            path.addLine(to: points[1])
            return path
        }
        for i in 0 ..< (points.count - 1) {
            let p0 = i == 0 ? points[0] : points[i - 1]
            let p1 = points[i]
            let p2 = points[i + 1]
            let p3 = i + 2 < points.count ? points[i + 2] : points[i + 1]
            let c1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6)
            let c2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
            path.addCurve(to: p2, control1: c1, control2: c2)
        }
        return path
    }

    private func drawPoints(in size: CGSize, context: inout GraphicsContext) {
        let r = plotRect(size)
        for p in weekdayPlotPoints(in: r) {
            let dot = Path(ellipseIn: CGRect(x: p.x - 4 * s, y: p.y - 4 * s, width: 8 * s, height: 8 * s))
            context.fill(dot, with: .color(.white))
            context.stroke(dot, with: .color(AnalyticsPalette.cyan), lineWidth: 2 * s)
        }
    }

    private func labelsOverlay(size: CGSize) -> some View {
        let r = plotRect(size)
        let fs = 11 * s
        return ZStack {
            ForEach(0 ..< 5, id: \.self) { i in
                let t = CGFloat(i) / 4
                let y = r.maxY - t * r.height
                Text("\(5 - i)")
                    .font(.custom(AnalyticsFont.chart12, size: fs))
                    .foregroundStyle(AnalyticsPalette.mutedLabel)
                    .position(x: r.minX - 14 * s, y: y)
            }
            ForEach(0 ..< 7, id: \.self) { i in
                let x = r.minX + (CGFloat(i) + 0.5) / 7 * r.width
                Text(weekdayLabels[i])
                    .font(.custom(AnalyticsFont.chart12, size: fs))
                    .foregroundStyle(AnalyticsPalette.mutedLabel)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .frame(maxWidth: r.width / 8)
                    .position(x: x, y: r.maxY + 14 * s)
            }
        }
    }
}

#Preview {
    AnalyticsInsightsView(bottomContentInset: 200)
        .environmentObject(ReefMoodStore())
}
