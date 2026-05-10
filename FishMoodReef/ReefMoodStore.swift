import Combine
import Foundation


struct PersistedMoodEntry: Codable, Equatable, Identifiable {
    var id: UUID
   
    var dayStart: TimeInterval
    var moodRaw: String
    var note: String
    var intensity: Int

    var mood: ReefMoodKind {
        ReefMoodKind(rawValue: moodRaw) ?? .calm
    }

    var snapshot: ReefMoodSnapshot {
        let clamped = min(5, max(1, intensity))
        return ReefMoodSnapshot(mood: mood, note: note, intensity: clamped)
    }

    var date: Date {
        Date(timeIntervalSince1970: dayStart)
    }
}

struct ArchivedWeekSummary: Codable, Equatable, Identifiable {
    var id: UUID
    var weekStart: TimeInterval
    var dominantMoodRaw: String?
    var entryCount: Int
    var archivedAt: TimeInterval
}


final class ReefMoodStore: ObservableObject {
    private static let entriesKey = "fishMoodReef.moodEntries.v1"
    private static let archivesKey = "fishMoodReef.archivedWeeks.v1"
    private static let weekCursorKey = "fishMoodReef.lastAquariumWeekCursor.v1"

    @Published private(set) var entries: [PersistedMoodEntry] = []
    @Published private(set) var archivedWeeks: [ArchivedWeekSummary] = []

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
        loadArchives()
    }

    private var reefCalendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.locale = Locale.current
        c.firstWeekday = 1
        c.minimumDaysInFirstWeek = 1
        return c
    }

    func load() {
        guard let data = defaults.data(forKey: Self.entriesKey),
              let decoded = try? JSONDecoder().decode([PersistedMoodEntry].self, from: data)
        else {
            entries = []
            return
        }
        entries = decoded.sorted { $0.dayStart < $1.dayStart }
    }

    func save() {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        defaults.set(data, forKey: Self.entriesKey)
    }

    func addOrReplaceEntry(mood: ReefMoodKind, note: String, intensity: Int, on date: Date = Date()) {
        let day = reefCalendar.startOfDay(for: date)
        let ts = day.timeIntervalSince1970
        entries.removeAll {
            reefCalendar.isDate(Date(timeIntervalSince1970: $0.dayStart), inSameDayAs: day)
        }
        entries.append(
            PersistedMoodEntry(
                id: UUID(),
                dayStart: ts,
                moodRaw: mood.rawValue,
                note: note,
                intensity: min(5, max(1, intensity))
            )
        )
        entries.sort { $0.dayStart < $1.dayStart }
        save()
        objectWillChange.send()
    }

    func entry(onDayContaining date: Date) -> PersistedMoodEntry? {
        let day = reefCalendar.startOfDay(for: date)
        return entries.first {
            reefCalendar.isDate(Date(timeIntervalSince1970: $0.dayStart), inSameDayAs: day)
        }
    }

    func snapshot(onDayContaining date: Date) -> ReefMoodSnapshot? {
        entry(onDayContaining: date).map(\.snapshot)
    }

 
    func heroSnapshotForAquarium(referenceNow: Date = Date()) -> ReefMoodSnapshot? {
        let weekEntries = entries(inWeekContaining: referenceNow)
        let today = reefCalendar.startOfDay(for: referenceNow)
        if let hit = weekEntries.first(where: {
            reefCalendar.isDate(Date(timeIntervalSince1970: $0.dayStart), inSameDayAs: today)
        }) {
            return hit.snapshot
        }
        return weekEntries.last?.snapshot
    }

    func entries(inWeekContaining date: Date) -> [PersistedMoodEntry] {
        guard let interval = reefCalendar.dateInterval(of: .weekOfYear, for: date) else {
            return []
        }
        return entries.filter {
            let d = Date(timeIntervalSince1970: $0.dayStart)
            return d >= interval.start && d < interval.end
        }
    }

   
    func ordinalDayInAquariumWeek(for date: Date = Date()) -> Int {
        guard let interval = reefCalendar.dateInterval(of: .weekOfYear, for: date) else {
            return 1
        }
        let sod = reefCalendar.startOfDay(for: date)
        let days = reefCalendar.dateComponents([.day], from: interval.start, to: sod).day ?? 0
        return min(7, max(1, days + 1))
    }

   
    func moodLoggingStreak(referenceNow: Date = Date()) -> Int {
        var count = 0
        var d = reefCalendar.startOfDay(for: referenceNow)
        if entry(onDayContaining: d) == nil {
            guard let prev = reefCalendar.date(byAdding: .day, value: -1, to: d) else { return 0 }
            d = reefCalendar.startOfDay(for: prev)
        }
        while entry(onDayContaining: d) != nil {
            count += 1
            guard let prev = reefCalendar.date(byAdding: .day, value: -1, to: d) else { break }
            d = reefCalendar.startOfDay(for: prev)
        }
        return count
    }

    func entries(inMonthContaining date: Date) -> [PersistedMoodEntry] {
        guard let interval = reefCalendar.dateInterval(of: .month, for: date) else {
            return []
        }
        return entries.filter {
            let d = Date(timeIntervalSince1970: $0.dayStart)
            return d >= interval.start && d < interval.end
        }
    }

    func averageIntensity(allEntries: [PersistedMoodEntry]) -> Double? {
        guard !allEntries.isEmpty else { return nil }
        let sum = allEntries.reduce(0) { $0 + $1.intensity }
        return Double(sum) / Double(allEntries.count)
    }

    func dominantMood(in entries: [PersistedMoodEntry]) -> (ReefMoodKind, Int)? {
        guard !entries.isEmpty else { return nil }
        var counts: [ReefMoodKind: Int] = [:]
        for e in entries {
            counts[e.mood, default: 0] += 1
        }
        guard let best = counts.max(by: { $0.value < $1.value }) else { return nil }
        return (best.key, best.value)
    }

  
    func moodComposition(in entries: [PersistedMoodEntry]) -> [(kind: ReefMoodKind, fraction: Double)] {
        guard !entries.isEmpty else { return [] }
        var counts: [ReefMoodKind: Int] = [:]
        for e in entries {
            counts[e.mood, default: 0] += 1
        }
        let total = Double(entries.count)
        return counts
            .map { (kind: $0.key, fraction: Double($0.value) / total) }
            .sorted { $0.fraction > $1.fraction }
    }

    func averageIntensityByWeekday(inMonthContaining date: Date) -> [Double?] {
        aggregateIntensityByWeekday(entries(inMonthContaining: date))
    }

    func averageIntensityByWeekday(inYearContaining date: Date) -> [Double?] {
        aggregateIntensityByWeekday(entries(inYearContaining: date))
    }

    private func aggregateIntensityByWeekday(_ list: [PersistedMoodEntry]) -> [Double?] {
        var sum = Array(repeating: 0.0, count: 7)
        var count = Array(repeating: 0, count: 7)
        for e in list {
            let d = Date(timeIntervalSince1970: e.dayStart)
            let idx = mondayBasedWeekdayIndex(d)
            guard idx >= 0, idx < 7 else { continue }
            sum[idx] += Double(e.intensity)
            count[idx] += 1
        }
        return (0 ..< 7).map { count[$0] > 0 ? sum[$0] / Double(count[$0]) : nil }
    }

    private func mondayBasedWeekdayIndex(_ date: Date) -> Int {
        let wd = reefCalendar.component(.weekday, from: date)
        return (wd + 5) % 7
    }

    func entries(inYearContaining date: Date) -> [PersistedMoodEntry] {
        let y = reefCalendar.component(.year, from: date)
        return entries.filter {
            reefCalendar.component(.year, from: Date(timeIntervalSince1970: $0.dayStart)) == y
        }
    }


    func weekMoodSnapshotsOrdered(referenceNow: Date = Date()) -> [ReefMoodSnapshot] {
        entries(inWeekContaining: referenceNow)
            .sorted { $0.dayStart < $1.dayStart }
            .map(\.snapshot)
    }

    func highlightCalmAndIntense(inMonthContaining date: Date) -> (calm: PersistedMoodEntry?, intense: PersistedMoodEntry?) {
        highlightCalmAndIntense(in: entries(inMonthContaining: date))
    }

    func highlightCalmAndIntense(in entries: [PersistedMoodEntry]) -> (calm: PersistedMoodEntry?, intense: PersistedMoodEntry?) {
        let calmPool = entries.filter { $0.mood == .calm }
        let calm = calmPool.min(by: { $0.intensity < $1.intensity })
        let intense = entries.max(by: { $0.intensity < $1.intensity })
        return (calm, intense)
    }

    func exportJSONData() -> Data? {
        try? JSONEncoder().encode(entries)
    }

    func exportJSONString() -> String? {
        guard let data = exportJSONData() else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func exportArchivedWeeksJSON() -> Data? {
        try? JSONEncoder().encode(archivedWeeks)
    }

    func clearAllMoods() {
        entries = []
        save()
        objectWillChange.send()
    }

 

    func reefWeekIntervalStart(for date: Date) -> Date {
        reefCalendar.dateInterval(of: .weekOfYear, for: date)?.start
            ?? reefCalendar.startOfDay(for: date)
    }


    func ensureAquariumWeekCursorInitialized(referenceNow: Date = Date()) {
        if defaults.object(forKey: Self.weekCursorKey) != nil { return }
        let cur = reefWeekIntervalStart(for: referenceNow)
        defaults.set(cur.timeIntervalSince1970, forKey: Self.weekCursorKey)
    }

    func detectNewAquariumWeekTransition(referenceNow: Date = Date()) -> Bool {
        guard let raw = defaults.object(forKey: Self.weekCursorKey) as? TimeInterval, raw > 0 else {
            return false
        }
        let stored = Date(timeIntervalSince1970: raw)
        let cur = reefWeekIntervalStart(for: referenceNow)
        return cur > stored
    }

    func emojiTrailForPendingWeekRoll(referenceNow: Date = Date()) -> [String] {
        guard let raw = defaults.object(forKey: Self.weekCursorKey) as? TimeInterval, raw > 0 else {
            return ["🐠", "🐬", "🐡"]
        }
        let stored = Date(timeIntervalSince1970: raw)
        let cur = reefWeekIntervalStart(for: referenceNow)
        let slice = entries
            .filter {
                let d = Date(timeIntervalSince1970: $0.dayStart)
                return d >= stored && d < cur
            }
            .sorted { $0.dayStart < $1.dayStart }
        let emojis = slice.map(\.mood.emoji)
        return emojis.isEmpty ? ["🐠", "🐙", "🐬", "🐡"] : emojis
    }

    func finalizeNewAquariumWeekRoll(referenceNow: Date = Date()) {
        guard let raw = defaults.object(forKey: Self.weekCursorKey) as? TimeInterval, raw > 0 else {
            let cur = reefWeekIntervalStart(for: referenceNow)
            defaults.set(cur.timeIntervalSince1970, forKey: Self.weekCursorKey)
            return
        }
        let stored = Date(timeIntervalSince1970: raw)
        let cur = reefWeekIntervalStart(for: referenceNow)
        guard cur > stored else { return }

        let weekEntries = entries.filter {
            let d = Date(timeIntervalSince1970: $0.dayStart)
            return d >= stored && d < cur
        }
        let dominant = dominantMood(in: weekEntries)?.0

        let alreadyLogged = archivedWeeks.contains {
            abs($0.weekStart - stored.timeIntervalSince1970) < 2
        }
        if !alreadyLogged {
            let summary = ArchivedWeekSummary(
                id: UUID(),
                weekStart: stored.timeIntervalSince1970,
                dominantMoodRaw: dominant?.rawValue,
                entryCount: weekEntries.count,
                archivedAt: Date().timeIntervalSince1970
            )
            archivedWeeks.append(summary)
            archivedWeeks.sort { $0.weekStart < $1.weekStart }
            saveArchives()
        }

        defaults.set(cur.timeIntervalSince1970, forKey: Self.weekCursorKey)
        objectWillChange.send()
    }

    func dominantMoodInCurrentReefWeek(referenceNow: Date = Date()) -> ReefMoodKind? {
        dominantMood(in: entries(inWeekContaining: referenceNow))?.0
    }

    /// Latest logged mood this reef week — drives aquarium tint & backdrop (most recent emotional “weather”).
    func latestMoodKindInCurrentReefWeek(referenceNow: Date = Date()) -> ReefMoodKind? {
        let week = entries(inWeekContaining: referenceNow)
        guard let newest = week.max(by: { $0.dayStart < $1.dayStart }) else { return nil }
        return newest.mood
    }

    func aquariumWeekCursorTimestampForExport() -> Double? {
        defaults.object(forKey: Self.weekCursorKey) as? TimeInterval
    }

    private func loadArchives() {
        guard let data = defaults.data(forKey: Self.archivesKey),
              let decoded = try? JSONDecoder().decode([ArchivedWeekSummary].self, from: data)
        else {
            archivedWeeks = []
            return
        }
        archivedWeeks = decoded.sorted { $0.weekStart < $1.weekStart }
    }

    private func saveArchives() {
        guard let data = try? JSONEncoder().encode(archivedWeeks) else { return }
        defaults.set(data, forKey: Self.archivesKey)
    }
}
