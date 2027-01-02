import Foundation

struct GlossaryTerm: Identifiable {
    let name: String
    let meaning: String
    var id: String { name }

    init(_ name: String, _ meaning: String) {
        self.name = name
        self.meaning = meaning
    }
}

struct GlossaryGroup: Identifiable {
    let title: String
    let terms: [GlossaryTerm]
    var id: String { title }
}

/// Words you'll meet in iOS tutorials, documentation and job posts.
enum Glossary {
    static let groups: [GlossaryGroup] = [
        GlossaryGroup(title: "Languages and frameworks", terms: [
            .init("Swift", "Apple's programming language. It has variables, functions and types, and isn't only for apps with a screen."),
            .init("SwiftUI", "Apple's newer framework for building interfaces, written in Swift. Everything in this app's lessons is SwiftUI."),
            .init("UIKit", "The older interface framework, from 2008. It's still widely used, and you change its screens step by step."),
            .init("Objective-C", "The language used for iOS apps before Swift. You'll still find it in older code."),
            .init("Framework", "A library of ready-made code that your app can use."),
            .init("Foundation", "Apple's framework for everyday basics, such as dates, files and web requests."),
            .init("SDK", "Software development kit. The iOS SDK is the set of frameworks and tools for building iOS apps, and it comes with Xcode.")
        ]),
        GlossaryGroup(title: "Tools", terms: [
            .init("Xcode", "Apple's Mac app for writing, running and debugging apps."),
            .init("Simulator", "A pretend iPhone or iPad on your Mac, for trying your app without a device. Since Xcode 27, it opens in a window called Device Hub."),
            .init("Preview", "A live picture of a view inside Xcode, next to its code."),
            .init("Breakpoint", "A mark on a line of code. Your app pauses there when it runs from Xcode, so you can look at its variables."),
            .init("Console", "The place in Xcode where print writes, and where you find out why an app crashed."),
            .init("Swift package", "Shared code that you can add to a project. Swift Package Manager downloads it and keeps track of versions."),
            .init("Instruments", "A tool that comes with Xcode. It finds slow code and memory problems.")
        ]),
        GlossaryGroup(title: "In the code", terms: [
            .init("View", "A piece of the interface, such as a text, a button or a whole screen."),
            .init("Modifier", "A method that returns a changed version of a view, such as .padding()."),
            .init("State", "Data that can change while the app runs and that the screen depends on."),
            .init("Binding", "A two-way connection to a value that another view owns."),
            .init("@Observable", "Written before a class whose data the screen depends on. Views that use the data are updated when it changes."),
            .init("Environment", "Values that a view offers to every view inside it, so they don't have to be passed down one by one."),
            .init("Struct", "A type that groups values and is copied when you pass it on. SwiftUI views are structs."),
            .init("Class", "A type that groups values and is shared when you pass it on. Everyone who has it sees the same changes."),
            .init("Enum", "A type with a fixed set of choices, called cases. A switch says what to do for each one."),
            .init("Initializer", "The function that makes a new value of a type. You call it by the type's name, as in Date()."),
            .init("Protocol", "A list of requirements that a type promises to meet, like an interface in other languages. View is a protocol."),
            .init("Identifiable", "A protocol for types with an id, so that SwiftUI can tell one item of a list from another."),
            .init("UUID", "A random ID that is unique in practice. UUID() makes a new one."),
            .init("Optional", "A value that may be missing. It's written with a question mark, as in String?, and a missing value is nil."),
            .init("Unwrapping", "Taking the value out of an optional, for example with if let or ??."),
            .init("Closure", "A function without a name that you pass around, like a lambda. A button's action is a closure."),
            .init("$0", "The first argument of a closure that doesn't name its arguments. The second is $1."),
            .init("ForEach", "Makes one view for each item in a collection, such as the rows of a list."),
            .init("Form", "A container that lays out text fields, switches and other controls the way the system does, as in Settings."),
            .init("Codable", "A promise that a type can be turned into data, such as JSON, and back. Saving to a file or talking to a server needs it."),
            .init("JSON", "A common text format for data, with names and values. You can read it yourself, and almost every language can too."),
            .init("throws", "Marks a function that can fail. You call it with try, and handle the error with do and catch."),
            .init("Task", "Starts async work from ordinary code, such as a button's action. The task modifier does it when a view appears."),
            .init("API", "The agreed way for one program to use another. It can mean the functions of a framework, or the addresses of a server and what they answer."),
            .init("URLSession", "The part of iOS that loads data from the internet. You give it a URL, and get back data and a response."),
            .init("UserDefaults", "Where an app keeps small values, such as settings. @AppStorage is the SwiftUI way to use it."),
            .init("SwiftData", "Apple's framework for storing many things, and how they relate to each other. It's the newer way to use the same technology as Core Data."),
            .init("async/await", "Swift's way of waiting for slow work, such as a download, without freezing the app. async marks a function that may have to wait, and await marks the place where it does."),
            .init("Main thread", "Where the interface is updated. In Swift code it appears as @MainActor.")
        ]),
        GlossaryGroup(title: "Design", terms: [
            .init("HIG", "The Human Interface Guidelines, Apple's advice on how apps should look and behave."),
            .init("SF Symbols", "Apple's library of icons, designed to match the system font."),
            .init("Safe area", "The part of the screen that isn't covered by the status bar, rounded corners or the home indicator."),
            .init("Point", "The unit used for sizes. One point is 2 or 3 pixels wide on an iPhone, so layouts look the same on both."),
            .init("VoiceOver", "Reads the screen aloud, for people who can't see it. They move from one thing to the next by swiping."),
            .init("Dynamic Type", "The setting that lets people choose their text size. Text styles follow it.")
        ]),
        GlossaryGroup(title: "Building and sharing", terms: [
            .init("Target", "One thing that a project builds, such as the app, a widget or its tests."),
            .init("Deployment target", "The oldest iOS version your app runs on."),
            .init("Bundle identifier", "Your app's unique name in the system, such as com.example.SomeView."),
            .init("Developer Mode", "A setting that lets an iPhone run apps straight from Xcode. You turn it on once, under Privacy & Security."),
            .init("Signing", "Proving who made an app. An iPhone won't run an app that isn't signed."),
            .init("Provisioning profile", "A file that says which app may run on which devices, and who signed it."),
            .init("IPA", "The file format for a packaged iOS app."),
            .init("TestFlight", "Apple's service for sending test versions to other people."),
            .init("App Store Connect", "The website where developers upload apps and manage their App Store pages.")
        ])
    ]

    static func groups(matching query: String) -> [GlossaryGroup] {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return groups }
        return groups.compactMap { group in
            let terms = group.terms.filter {
                $0.name.localizedCaseInsensitiveContains(query) || $0.meaning.localizedCaseInsensitiveContains(query)
            }
            return terms.isEmpty ? nil : GlossaryGroup(title: group.title, terms: terms)
        }
    }
}
