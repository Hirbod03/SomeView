import Foundation
import Testing
@testable import SomeViewLogic

@Suite("Builds")
struct BuildTests {
    private static let samples = URL(filePath: #filePath)
        .deletingLastPathComponent()
        .appending(path: "../Samples")

    @Test("Every build is complete", arguments: BuildProject.allCases)
    func complete(project: BuildProject) {
        let content = project.content
        #expect(!content.steps.isEmpty)
        #expect(!content.brief.isEmpty)
        expectText([content.title, content.summary] + content.brief + content.extras)
        if let beforeYouStart = content.beforeYouStart { expectText([beforeYouStart]) }

        for step in content.steps {
            #expect(!step.instructions.isEmpty, "\(step.title)")
            #expect(!step.hints.isEmpty, "\(step.title)")
            expectText([step.title, step.check] + step.instructions + step.hints)
        }
    }

    /// The page tells them apart by their text.
    @Test("No text is in the same list twice", arguments: BuildProject.allCases)
    func uniqueTexts(project: BuildProject) {
        let content = project.content
        for texts in [content.brief, content.extras] + content.steps.map(\.instructions) {
            #expect(Set(texts).count == texts.count)
        }
    }

    /// The Samples folder is copied into the app, where nothing else would notice a missing file.
    @Test("Each step lists exactly the files in its folder", arguments: BuildProject.allCases)
    func files(project: BuildProject) throws {
        // How far the number of a folder is from the step's index. It's the same for all steps.
        var apps: Set<String> = [], offsets: Set<Int> = []
        for (index, step) in project.content.steps.enumerated() where !step.files.isEmpty {
            let folders = Set(step.files.map { ($0.path as NSString).deletingLastPathComponent })
            #expect(folders.count == 1, "\(step.title) has files from several steps")

            let folder = try #require(folders.first)
            let parts = folder.split(separator: "/").map(String.init)
            try #require(parts.count == 3 && parts[0] == "Builds", "\(folder)")
            apps.insert(parts[1])
            offsets.insert(try #require(Int(parts[2]), "\(folder)") - index)

            let names = try FileManager.default.contentsOfDirectory(atPath: Self.samples.appending(path: folder).path())
            #expect(names.filter { $0.hasSuffix(".swift") }.sorted() == step.files.map(\.name).sorted(), "\(folder)")
            #expect(step.files.allSatisfy { $0.url(in: Self.samples) != nil })
        }
        #expect(apps.count <= 1)
        #expect(offsets.count <= 1, "The numbers of the folders skip a step")
    }

    @Test("The profile card's folders have the numbers of its steps")
    func profileCard() {
        for (index, step) in BuildProject.profileCard.content.steps.enumerated() {
            #expect(!step.files.isEmpty)
            #expect(step.files.allSatisfy { $0.path.hasPrefix("Builds/ProfileCard/\(index + 1)/") })
        }
    }

    @Test("Checking off every step finishes a build, and not before", arguments: BuildProject.allCases)
    func finishing(project: BuildProject) {
        let phone = Phone()
        let progress = phone.launch()
        for index in project.content.steps.indices {
            #expect(!progress.isFinished(.build(project)))
            progress.setBuildStep(index, of: project, done: true)
            #expect(progress.isBuildStepDone(index, of: project))
        }
        #expect(progress.isFinished(.build(project)))
        #expect(phone.launch().isFinished(.build(project)))
    }

    @Test("Unchecking a step reopens the build and leaves the other steps alone", arguments: BuildProject.allCases)
    func undoing(project: BuildProject) {
        let phone = Phone()
        phone.launch().finish(.build(project))

        let progress = phone.launch()
        progress.setBuildStep(0, of: project, done: false)
        #expect(!progress.isFinished(.build(project)))

        let relaunched = phone.launch()
        #expect(!relaunched.isBuildStepDone(0, of: project))
        #expect(project.content.steps.indices.dropFirst().allSatisfy { relaunched.isBuildStepDone($0, of: project) })
    }

    @Test("Steps of one build don't count for another")
    func separateBuilds() {
        let progress = Phone().launch()
        progress.finish(.build(.coffeeLog))
        #expect(!progress.isBuildStepDone(0, of: .coffeeLogStart))
        #expect(!progress.isFinished(.build(.profileCard)))
    }

    private func expectText(_ texts: [String], sourceLocation: SourceLocation = #_sourceLocation) {
        for text in texts {
            #expect(!text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, sourceLocation: sourceLocation)
        }
    }
}

@Suite("Unfinished content")
struct UnfinishedTests {
    /// Describing a struct includes all the text in it.
    @Test("No chapter has a TODO left in it", arguments: BasicsChapter.allCases)
    func chapters(chapter: BasicsChapter) {
        #expect(!String(describing: chapter.content).contains("TODO"))
    }

    @Test("No build has a TODO left in it", arguments: BuildProject.allCases)
    func builds(project: BuildProject) {
        #expect(!String(describing: project.content).contains("TODO"))
    }
}
