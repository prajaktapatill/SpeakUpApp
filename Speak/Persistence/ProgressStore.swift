import Foundation
import SwiftUI

@Observable
final class ProgressStore {
    private let key = "speakProgress_v1"

    private var saveURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("speakProgress_v1.json")
    }

    /// Additional safety-net snapshot in the Documents directory.
    /// Survives every Xcode reinstall as long as the bundle ID stays the same.
    static var autoBackupURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("speakup-auto-backup.json")
    }

    static var lastAutoBackupDate: Date? {
        let path = autoBackupURL.path
        guard FileManager.default.fileExists(atPath: path) else { return nil }
        let attrs = try? FileManager.default.attributesOfItem(atPath: path)
        return attrs?[.modificationDate] as? Date
    }

    static var hasAutoBackup: Bool { lastAutoBackupDate != nil }

    /// Restore from the auto-backup snapshot. Returns true on success.
    func restoreFromAutoBackup() -> Bool {
        guard let data = try? Data(contentsOf: Self.autoBackupURL) else { return false }
        do {
            _ = try SpeakBackup.importData(data)
            reload()
            return true
        } catch {
            return false
        }
    }

    var checked: Set<String> = []          // exercise ids "d3e2"
    var startDate: Date? = nil
    var userName: String = ""
    var hasOnboarded: Bool = false
    // Daily warmup tracking — resets each calendar day
    var warmupChecked: Set<String> = []     // step ids like "01" "02"
    var warmupCheckedDate: Date? = nil
    // Explicitly finished days — user taps "Finish day" to advance
    var finishedDays: Set<Int> = []

    init() {
        load()
        rolloverWarmupIfNeeded()
    }

    /// Re-read from disk — call this after an Import.
    func reload() {
        load()
        rolloverWarmupIfNeeded()
    }

    /// Public save trigger — call from app-lifecycle hooks (scenePhase .background)
    /// so progress is flushed before the OS suspends us.
    func saveNow() { save() }

    // MARK: - Persistence

    private struct Persisted: Codable {
        var checked: [String]
        var startDate: Date?
        var userName: String
        var hasOnboarded: Bool
        var warmupChecked: [String]?
        var warmupCheckedDate: Date?
        var finishedDays: [Int]?
    }

    private func load() {
        // Prefer file (survives simulator reinstalls); fall back to UserDefaults.
        let data: Data? = (try? Data(contentsOf: saveURL)) ?? UserDefaults.standard.data(forKey: key)
        guard
            let data,
            let p = try? JSONDecoder().decode(Persisted.self, from: data)
        else { return }
        apply(p)
    }

    private func apply(_ p: Persisted) {
        checked = Set(p.checked)
        startDate = p.startDate
        userName = p.userName
        hasOnboarded = p.hasOnboarded
        warmupChecked = Set(p.warmupChecked ?? [])
        warmupCheckedDate = p.warmupCheckedDate
        finishedDays = Set(p.finishedDays ?? [])
    }

    func saveNow() { save() }

    private func save() {
        let p = Persisted(
            checked: Array(checked),
            startDate: startDate,
            userName: userName,
            hasOnboarded: hasOnboarded,
            warmupChecked: Array(warmupChecked),
            warmupCheckedDate: warmupCheckedDate,
            finishedDays: Array(finishedDays)
        )
        guard let data = try? JSONEncoder().encode(p) else { return }
        UserDefaults.standard.set(data, forKey: key)
        try? data.write(to: saveURL, options: .atomic)
        // Auto-backup snapshot in Documents (with envelope) for cross-install survival.
        if let snapshot = try? SpeakBackup.exportData() {
            try? snapshot.write(to: Self.autoBackupURL, options: .atomic)
        }
    }

    /// Wipe warmup checks if the stored date is not today.
    private func rolloverWarmupIfNeeded() {
        if let d = warmupCheckedDate, !Calendar.current.isDateInToday(d) {
            warmupChecked.removeAll()
            warmupCheckedDate = nil
            save()
        } else if warmupCheckedDate == nil && !warmupChecked.isEmpty {
            warmupChecked.removeAll()
            save()
        }
    }

    // MARK: - Mutations

    func toggle(_ id: String) {
        if checked.contains(id) { checked.remove(id) } else { checked.insert(id) }
        save()
    }

    func setOnboarded(name: String) {
        userName = name
        hasOnboarded = true
        if startDate == nil { startDate = .now }
        save()
    }

    func resetAll() {
        checked.removeAll()
        warmupChecked.removeAll()
        warmupCheckedDate = nil
        finishedDays.removeAll()
        startDate = .now
        save()
    }

    // MARK: - Finish day

    func isFinished(_ day: PlanDay) -> Bool { finishedDays.contains(day.num) }

    func finishDay(_ day: PlanDay) {
        finishedDays.insert(day.num)
        save()
    }

    func unfinishDay(_ day: PlanDay) {
        finishedDays.remove(day.num)
        save()
    }

    // MARK: - Warmup

    func toggleWarmup(_ id: String) {
        rolloverWarmupIfNeeded()
        if warmupChecked.contains(id) {
            warmupChecked.remove(id)
        } else {
            warmupChecked.insert(id)
        }
        warmupCheckedDate = .now
        save()
    }

    func isWarmupChecked(_ id: String) -> Bool {
        rolloverWarmupIfNeeded()
        return warmupChecked.contains(id)
    }

    var warmupDoneCount: Int {
        rolloverWarmupIfNeeded()
        return warmupChecked.count
    }

    var warmupTotal: Int { PlanData.warmupSteps.count }

    var warmupProgress: Double {
        guard warmupTotal > 0 else { return 0 }
        return Double(warmupDoneCount) / Double(warmupTotal)
    }

    var isWarmupCompleteToday: Bool {
        warmupDoneCount == warmupTotal && warmupTotal > 0
    }

    func resetWarmupToday() {
        warmupChecked.removeAll()
        warmupCheckedDate = nil
        save()
    }

    // MARK: - Reads

    func isChecked(_ id: String) -> Bool { checked.contains(id) }

    func doneCount(in day: PlanDay) -> Int {
        day.exercises.filter { checked.contains($0.id) }.count
    }

    func progress(in day: PlanDay) -> Double {
        let total = day.exercises.count
        guard total > 0 else { return 0 }
        return Double(doneCount(in: day)) / Double(total)
    }

    /// A day counts as "completed" once the user taps Finish, OR ≥ 50% of exercises are done.
    func isCompleted(_ day: PlanDay) -> Bool {
        finishedDays.contains(day.num) || progress(in: day) >= 0.5
    }

    var totalChecked: Int { checked.count }
    var totalExercises: Int { PlanData.days.reduce(0) { $0 + $1.exercises.count } }
    var overallProgress: Double {
        let t = totalExercises
        guard t > 0 else { return 0 }
        return Double(totalChecked) / Double(t)
    }

    var completedDayNumbers: Set<Int> {
        Set(PlanData.days.filter { isCompleted($0) }.map(\.num))
    }

    var completedDaysCount: Int { completedDayNumbers.count }

    /// Suggested "today" — first day the user hasn't explicitly finished.
    /// Tapping "Finish day" is what advances this — checking off all exercises does NOT auto-advance.
    var todayDay: PlanDay {
        PlanData.days.first(where: { !finishedDays.contains($0.num) }) ?? PlanData.days.last!
    }

    /// Consecutive day-numbers completed leading up to the highest completed day.
    var currentStreak: Int {
        let completed = completedDayNumbers
        guard let highest = completed.max() else { return 0 }
        var streak = 0
        var n = highest
        while completed.contains(n) {
            streak += 1
            n -= 1
        }
        return streak
    }

    var bestStreak: Int {
        let sorted = completedDayNumbers.sorted()
        guard !sorted.isEmpty else { return 0 }
        var best = 1, cur = 1
        for i in 1..<sorted.count {
            if sorted[i] == sorted[i-1] + 1 { cur += 1; best = max(best, cur) } else { cur = 1 }
        }
        return best
    }
}
