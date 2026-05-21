import Foundation

struct PlanExercise: Identifiable, Hashable {
    let id: String           // e.g. "d1e2"
    let minutes: Int
    let name: String
    let tag: String          // optional pill like "NON-NEGOTIABLE"
    let desc: String
    let steps: [String]
    let tip: String
}

struct PlanDay: Identifiable, Hashable {
    let num: Int             // 1...28
    let type: String         // "structure", "voice", "story", "clarity", "integration", "study", "rest"
    let name: String         // e.g. "Monday — Structure Day"
    let focus: String        // e.g. "KILL THE RAMBLE"
    let why: String
    let exercises: [PlanExercise]

    var id: Int { num }
    var weekNum: Int { (num - 1) / 7 + 1 }
    var weekdayLabel: String { String(name.split(separator: "—").first ?? "").trimmingCharacters(in: .whitespaces) }
    var displayTitle: String {
        let parts = name.split(separator: "—", maxSplits: 1)
        return parts.count > 1 ? parts[1].trimmingCharacters(in: .whitespaces) : name
    }
}

struct WeekInfo: Identifiable, Hashable {
    let num: Int
    let colorTag: String     // "w1"..."w4"
    let title: String
    let theme: String
    let focusTags: [String]
    var id: Int { num }
}

struct WarmupStep: Identifiable, Hashable {
    let num: String
    let time: String
    let name: String
    let how: String
    var id: String { num }
}

struct PlanRule: Identifiable, Hashable {
    let num: Int
    let title: String
    let body: String
    var id: Int { num }
}
