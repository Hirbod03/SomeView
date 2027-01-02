import Foundation

/// The next time to tell someone that there are questions to review.
///
/// There's only ever one, and it doesn't repeat. Someone who ignores it isn't reminded
/// again until they've opened the app.
struct ReviewReminder: Equatable {
    /// Minutes after midnight, for someone who hasn't chosen a time.
    static let standardTime = 18 * 60

    let date: Date
    /// How many questions are waiting by then.
    let count: Int

    /// Nil if nothing is going to come back. `time` is in minutes after midnight.
    init?(for progress: ProgressStore, at time: Int, after now: Date, calendar: Calendar = .current) {
        let isWaiting = !progress.waitingQuestions(on: now).isEmpty
        guard let day = isWaiting ? now : progress.nextReview(after: now),
              var date = Self.date(at: time, on: day, calendar) else { return nil }
        // After a flight east, a question can be due in the middle of a day, and so after
        // the chosen time.
        if date <= now || progress.waitingQuestions(on: date).isEmpty {
            guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: day),
                  let later = Self.date(at: time, on: tomorrow, calendar) else { return nil }
            date = later
        }
        self.date = date
        count = progress.waitingQuestions(on: date).count
    }

    var text: String {
        count == 1 ? "1 question is ready for review." : "\(count) questions are ready for review."
    }

    static func date(at time: Int, on day: Date, _ calendar: Calendar = .current) -> Date? {
        calendar.date(bySettingHour: time / 60 % 24, minute: time % 60, second: 0, of: day)
    }

    static func time(of date: Date, _ calendar: Calendar = .current) -> Int {
        calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)
    }
}
