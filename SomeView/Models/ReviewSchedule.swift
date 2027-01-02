import Foundation

/// When to ask a question again after a correct answer.
///
/// Each correct answer on or after the due day makes the next gap longer. Answering
/// earlier is fine but changes nothing, because remembering something for five minutes
/// says little about next week.
struct ReviewSchedule: Codable, Equatable {
    /// Days until the next review, from the first correct answer on. The last one repeats.
    static let gaps = [1, 3, 7, 14, 30, 60]

    /// Index into `gaps` of the gap that's running.
    private(set) var level: Int
    /// The start of the day on which it's due, so the time of an answer doesn't matter.
    private(set) var due: Date

    init(answeredOn date: Date, calendar: Calendar = .current) {
        level = 0
        due = Self.day(Self.gaps[0], after: date, calendar)
    }

    func isDue(on date: Date) -> Bool { due <= date }

    /// The day of the answer that set the due day. It isn't saved, but follows from the two.
    func lastAnswer(calendar: Calendar = .current) -> Date {
        let gap = Self.gaps[min(max(level, 0), Self.gaps.count - 1)]
        return calendar.date(byAdding: .day, value: -gap, to: due) ?? due
    }

    /// Call for another correct answer.
    mutating func answered(on date: Date, calendar: Calendar = .current) {
        guard isDue(on: date) else { return }
        level = min(max(level, 0) + 1, Self.gaps.count - 1)
        due = Self.day(Self.gaps[level], after: date, calendar)
    }

    private static func day(_ days: Int, after date: Date, _ calendar: Calendar) -> Date {
        let today = calendar.startOfDay(for: date)
        return calendar.date(byAdding: .day, value: days, to: today) ?? today
    }
}
