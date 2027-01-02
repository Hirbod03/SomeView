import Foundation
import Testing
@testable import SomeViewLogic

@Suite("Backups")
struct BackupTests {
    private let old = Phone(), new = Phone()
    private let menu = LessonLibrary.lesson(.menu).question
    private let sheet = LessonLibrary.lesson(.sheet).question

    @Test("Everything arrives on another phone, and is still there after closing the app")
    func newPhone() throws {
        let before = old.launch()
        before.master(LessonLibrary.lesson(.toggle))
        before.finish(.chapter(.state))
        before.finish(.cafe)
        before.finish(.build(.profileCard))
        before.toggleSaved(.list)
        before.answer(sheet, correct: false)
        before.startRound(with: [menu], count: 1)
        before.play(correct: true)

        try new.launch().restore(from: before.backup())
        let after = new.launch()
        for step in [PathStep.lesson(.toggle), .chapter(.state), .cafe, .build(.profileCard)] {
            #expect(after.isFinished(step))
        }
        #expect(after.isSaved(.list))
        #expect(after.missedQuestions.map(\.id) == [sheet.id])
        #expect(after.roundsFinished == 1)
        #expect(after.lastRound == .init(score: 1, total: 1))
        new.wait(days: 1)
        #expect(after.dueQuestions(on: new.now).map(\.id).contains(menu.id))
    }

    @Test("Restoring adds to what's here, and doing it twice changes nothing more")
    func merging() throws {
        let other = old.launch()
        other.finishChapter(.state)
        let progress = new.launch()
        progress.finishChapter(.layout)
        progress.startRound(with: [menu, sheet], count: 2)

        let backup = try other.backup()
        try progress.restore(from: backup)
        #expect(progress.isFinished(.state))
        #expect(progress.isFinished(.layout))
        #expect(progress.round?.questions.count == 2)

        let once = try progress.backup()
        try progress.restore(from: backup)
        #expect(try progress.backup() == once)
    }

    @Test("What's known here about a question wins over the backup", arguments: [true, false])
    func conflicts(isCorrectHere: Bool) throws {
        let other = old.launch()
        other.answer(menu, correct: !isCorrectHere)
        let progress = new.launch()
        progress.answer(menu, correct: isCorrectHere)
        try progress.restore(from: other.backup())

        new.wait(days: 1)
        #expect(progress.missedQuestions.isEmpty == isCorrectHere)
        #expect(progress.dueQuestions(on: new.now).isEmpty != isCorrectHere)
    }

    @Test("If a question is scheduled on both sides, a backup with later reviews counts", arguments: [true, false])
    func laterAnswer(isBackupNewer: Bool) throws {
        let other = old.launch()
        other.answer(menu, correct: true)
        old.wait(days: 1)
        other.answer(menu, correct: true)
        // The other phone's next review is on day 4, and this one's a day after its answer.
        new.wait(days: isBackupNewer ? 0 : 2)
        let progress = new.launch()
        progress.answer(menu, correct: true)
        try progress.restore(from: other.backup())

        let days = isBackupNewer ? 4 : 1
        new.wait(days: days - 1)
        #expect(progress.dueQuestions(on: new.now).isEmpty)
        new.wait(days: 1)
        #expect(progress.dueQuestions(on: new.now).map(\.id) == [menu.id])
    }

    @Test("A first answer on another device doesn't undo what was learned here")
    func earlyAnswerElsewhere() throws {
        let progress = new.launch()
        for days in [0, 1, 3] {
            new.wait(days: days)
            progress.answer(menu, correct: true)
        }
        // The next review here is 7 days later. The other device asks for the first time the day after.
        old.wait(days: 5)
        let other = old.launch()
        other.answer(menu, correct: true)
        try progress.restore(from: other.backup())

        new.wait(days: 6)
        #expect(progress.dueQuestions(on: new.now).isEmpty)
        new.wait(days: 1)
        #expect(progress.dueQuestions(on: new.now).map(\.id) == [menu.id])
    }

    @Test("Refuses a file that isn't a backup, and leaves the progress alone", arguments: [
        "", "hello", "[]", "{}", #"{"challenges": ["toggle.0"]}"#,
        #"{"app": "Other", "format": 1, "progress": {}}"#,
        #"{"app": "SomeView", "format": 1, "progress": {"challenges": 5}}"#
    ])
    func otherFiles(content: String) throws {
        let progress = new.launch()
        progress.finishChapter(.layout)
        let before = try progress.backup()
        #expect(throws: BackupError.notABackup) { try progress.restore(from: Data(content.utf8)) }
        #expect(try progress.backup() == before)
    }

    @Test("Says so when a backup is from a newer version")
    func newerFormat() {
        let json = #"{"app": "SomeView", "format": 2, "progress": {"challenges": 5}}"#
        #expect(throws: BackupError.tooNew) { try new.launch().restore(from: Data(json.utf8)) }
    }

    /// Files that people already have. Make the app read them, and don't change the JSON.
    @Test("Reads a backup from 0.5")
    func firstFormat() throws {
        let progress = new.launch()
        try progress.restore(from: Data("""
        {"app": "SomeView", "format": 1, "progress": {
          "basics": ["system"], "builds": ["profileCard.0"], "challenges": ["button.0"], "inspected": ["title"],
          "lastRound": {"score": 5, "total": 8}, "missed": ["slider"], "questions": ["button"],
          "reviews": {"button": {"due": 820540800, "level": 2}}, "roundsFinished": 2, "saved": ["sheet"]}}
        """.utf8))
        #expect(progress.isFinished(.system))
        #expect(progress.isBuildStepDone(0, of: .profileCard))
        #expect(progress.missedQuestions.map(\.id) == ["slider"])
        #expect(progress.dueQuestions(on: .distantFuture).map(\.id) == ["button"])
    }
}
