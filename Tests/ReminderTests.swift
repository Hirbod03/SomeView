import Foundation
import Testing
@testable import SomeViewLogic

@Suite("The reminder to review")
struct ReminderTests {
    /// Its clock starts at noon.
    private let phone = Phone()
    private let menu = LessonLibrary.lesson(.menu).question
    private let sheet = LessonLibrary.lesson(.sheet).question

    private func reminder(at time: Int, _ progress: ProgressStore) -> ReviewReminder? {
        ReviewReminder(for: progress, at: time, after: phone.now)
    }

    private func date(daysFromNow days: Int, hour: Int, minute: Int = 0) -> Date {
        let day = Calendar.current.date(byAdding: .day, value: days, to: phone.now)!
        return Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: day)!
    }

    @Test("There's none without anything to review")
    func nothing() {
        #expect(reminder(at: 18 * 60, phone.launch()) == nil)
    }

    @Test("Comes on the day that a question is due, at the chosen time", arguments: [0, 9 * 60 + 30, 18 * 60, 23 * 60 + 59])
    func dueDay(time: Int) {
        let progress = phone.launch()
        progress.answer(menu, correct: true)
        let reminder = reminder(at: time, progress)
        #expect(reminder?.date == date(daysFromNow: 1, hour: time / 60, minute: time % 60))
        #expect(reminder?.count == 1)
    }

    @Test("For questions that are waiting already, it's today, or tomorrow if that time has passed")
    func waiting() {
        let progress = phone.launch()
        progress.answer(menu, correct: false)
        #expect(reminder(at: 18 * 60, progress)?.date == date(daysFromNow: 0, hour: 18))
        #expect(reminder(at: 9 * 60, progress)?.date == date(daysFromNow: 1, hour: 9))
        // Noon is now, and a reminder can't be in the past.
        #expect(reminder(at: 12 * 60, progress)?.date == date(daysFromNow: 1, hour: 12))
    }

    @Test("Counts what's waiting by then, and not only now")
    func count() {
        let progress = phone.launch()
        progress.answer(menu, correct: false)
        progress.answer(sheet, correct: true)
        #expect(reminder(at: 18 * 60, progress)?.text == "1 question is ready for review.")
        #expect(reminder(at: 9 * 60, progress)?.text == "2 questions are ready for review.")
    }

    @Test("Never comes before the questions do, even in another time zone", arguments: [-3, 3])
    func travel(hours: Int) throws {
        let progress = phone.launch()
        progress.answer(menu, correct: true)
        var abroad = Calendar.current
        let offset = TimeZone.current.secondsFromGMT(for: phone.now) + hours * 3600
        abroad.timeZone = try #require(TimeZone(secondsFromGMT: offset))
        for hour in 0..<24 {
            let reminder = try #require(ReviewReminder(for: progress, at: hour * 60, after: phone.now, calendar: abroad))
            #expect(reminder.count == 1)
            #expect(reminder.date > phone.now)
        }
    }

    @Test("A time survives being shown in a date picker", arguments: [0, 1, 750, 1439])
    func roundTrip(time: Int) throws {
        let date = try #require(ReviewReminder.date(at: time, on: phone.now))
        #expect(ReviewReminder.time(of: date) == time)
    }
}
