import Foundation

/// The short course on how iOS works, in reading order.
enum BasicsChapter: String, CaseIterable, Identifiable {
    case system, names, views, frame
    case describing, layout, modifiers, anatomy
    case state, sharing, structs, optionals, debugging
    case lists, forms, owners
    case errors, saving
    case waiting, internet
    case everyone, movement, release

    var id: String { rawValue }
    var number: Int { Self.allCases.firstIndex(of: self)! + 1 }

    var next: BasicsChapter? {
        Self.allCases.indices.contains(number) ? Self.allCases[number] : nil
    }

    /// Asked at the end of the chapter, and in Practice.
    var question: Question {
        let check = content.check
        return Question(source: .chapter(self, number: 0), prompt: check.prompt, answer: check.answer,
                        distractors: check.distractors, explanation: check.explanation)
    }
}

struct BasicsContent {
    /// Becomes a `Question` once it's known which chapter it belongs to.
    struct Check {
        let prompt: String
        let answer: String
        let distractors: [String]
        let explanation: String
    }

    let title: String
    let summary: String
    /// Words from the chapter that people might search for.
    let keywords: [String]
    /// Read before the interactive figure.
    let intro: [String]
    /// What to do with the figure.
    let tryThis: String
    /// Read after the figure, once there is something to refer back to.
    let details: [String]
    /// Nil in the first part, and where the figure already shows its own code.
    var code: String?
    let takeaway: String
    let check: Check
}

extension BasicsChapter {
    var content: BasicsContent {
        switch self {

        // MARK: The big picture

        case .system:
            BasicsContent(
                title: "Where your app lives",
                summary: "What iOS does, and what's left for you.",
                keywords: ["system", "framework", "sandbox", "permission", "background"],
                intro: ["iOS is an operating system. It shares one screen, one battery and one set of sensors between every app on the phone.",
                        "Your app never touches the hardware itself. It asks frameworks, which are libraries that ship with iOS, and they do the work."],
                tryThis: "Tap each layer, from the top down.",
                details: ["Each app runs in its own sandbox. It can't read another app's files, and it has to ask before using things like the camera or your location.",
                          "iOS also decides when your app runs. It launches the app, tells it when it moves to the background, and can close it to free memory. So save important work as you go."],
                takeaway: "You write the top layer. iOS provides everything below it, including ready-made buttons, lists and switches.",
                check: .init(
                    prompt: "Your app wants to take a photo. What actually happens?",
                    answer: "It asks a system framework, and iOS checks for permission",
                    distractors: ["It controls the camera hardware directly, without asking iOS", "It opens the files of the Camera app", "It has to pause every other app first"],
                    explanation: "Apps go through frameworks for hardware, and iOS guards anything private."))

        case .names:
            BasicsContent(
                title: "Swift, SwiftUI and other names",
                summary: "The words you'll hear all the time.",
                keywords: ["Xcode", "UIKit", "Simulator", "TestFlight", "language"],
                intro: ["Swift is a programming language, like Python or JavaScript. It gives you variables, functions and types.",
                        "SwiftUI is a framework written for Swift. It gives you things to put on screen, such as Text and Button. So you write Swift, and use SwiftUI.",
                        "If you know the web, it's a bit like JavaScript and React."],
                tryThis: "Switch between the two to see which parts of this code come from where.",
                details: ["UIKit is the older way to build interfaces, and many apps mix it with SwiftUI. You'll also see Objective-C, the language that came before Swift.",
                          "Xcode is the Mac app you write all of this in. It includes the Simulator, a pretend iPhone for trying your app. Since Xcode 27, that opens in a window called Device Hub.",
                          "Finished apps are signed, to prove who made them. People can test them through TestFlight and download them from the App Store.",
                          "You don't need to memorize these. They're all explained under iOS lingo in the Library."],
                takeaway: "Swift is the language. SwiftUI is the toolkit for screens. Xcode is where you use both.",
                check: .init(
                    prompt: "You write a function that adds up prices, with nothing on screen. What are you using?",
                    answer: "Swift only",
                    distractors: ["SwiftUI only", "UIKit", "TestFlight"],
                    explanation: "Plain logic is just the language. SwiftUI comes in when you want to show the total."))

        case .views:
            BasicsContent(
                title: "Screens are made of views",
                summary: "What a component is, and how they nest.",
                keywords: ["component", "tree", "parent", "child", "container"],
                intro: ["Everything you see in an app is a view: each word, icon, button and row. “Component” is an everyday name for a view with a particular job, such as a toggle or a list.",
                        "Views contain other views. Some only arrange what's inside them and draw nothing themselves. Together they form a tree, like folders and files."],
                tryThis: "Tap a view in the tree to find it on the contact card.",
                details: ["The outer view is the parent, and the views inside it are its children. A whole screen is one big tree.",
                          "You build large things from small ones. Once this card exists, you can use it as a single component in a list of a hundred contacts."],
                takeaway: "When you look at an app, look for the tree: which views are there, and which ones hold the others?",
                check: .init(
                    prompt: "On the contact card, what does the HStack do?",
                    answer: "Places its children side by side",
                    distractors: ["Draws the person's name and picture", "Stores the contact's details", "Responds when you tap Call"],
                    explanation: "A stack is a container. You see its effect in how its children line up."))

        case .frame:
            BasicsContent(
                title: "From a tap to pixels",
                summary: "How iOS draws a screen, step by step.",
                keywords: ["frame", "render", "refresh", "performance", "main thread"],
                intro: ["The screen looks still, but it's ready to refresh many times a second: 60 on some iPhones, and up to 120 on others. Each refresh is called a frame.",
                        "When something changes, iOS and your app work through the same steps to prepare the next frame."],
                tryThis: "Step through what happens when someone taps the heart.",
                details: ["At 60 frames a second there are about 16 milliseconds for each one. If your code takes longer, a frame is missed and scrolling stutters. That's why slow work, such as a download, runs in the background.",
                          "If nothing changes, none of this runs. That saves battery."],
                takeaway: "Input changes data, data changes the views, and iOS draws the result.",
                check: .init(
                    prompt: "Scrolling stutters while your app processes a big file. What is the likely cause?",
                    answer: "The work delays the next frame",
                    distractors: ["There are too many colors on screen", "The file is in the wrong sandbox", "The screen only refreshes on a tap"],
                    explanation: "Taps, updates and layout share one main thread. Move slow work off it and frames arrive on time."))

        // MARK: Into code

        case .describing:
            BasicsContent(
                title: "Describe, don't command",
                summary: "How SwiftUI code differs from step-by-step code.",
                keywords: ["declarative", "body", "struct"],
                intro: ["SwiftUI is Apple's framework for building interfaces in the Swift language. It's declarative: you describe what the screen should look like for the data you have now.",
                        "You don't write the steps to get there, such as “find the label, then change its text”. SwiftUI works those out."],
                tryThis: "Change the number of items. The highlighted line is the one that applies.",
                details: ["A view is a small struct with a property called body. Body returns the views inside it. That's the tree of views you saw earlier, written as code.",
                          "Both cases, empty and not empty, are described in one place. There's no way to forget to hide the “empty” message."],
                code: """
                struct Greeting: View {
                    var body: some View {
                        VStack {
                            Text("Hello")
                            Text("Welcome to iOS")
                        }
                    }
                }
                """,
                takeaway: "Body answers one question: given this data, what should be on screen?",
                check: .init(
                    prompt: "In SwiftUI, how do you change the text on screen?",
                    answer: "Change the data that the text is built from",
                    distractors: ["Find the text view on the screen and set its text", "Delete the screen and draw it again", "Ask iOS to refresh the display"],
                    explanation: "The view describes the data. When the data changes, SwiftUI updates the text for you."))

        case .layout:
            BasicsContent(
                title: "How views get their size",
                summary: "A quick negotiation between parent and child.",
                keywords: ["layout", "frame", "spacer", "width", "height"],
                intro: ["iPhones and iPads come in many sizes, so you rarely give exact positions. Parents and children agree on sizes instead.",
                        "First, the parent offers some space. Next, the child chooses its own size. Then the parent places the child."],
                tryThis: "Change the space on offer, then compare how each view responds.",
                details: ["Text takes only the room it needs and wraps when space is tight. A color takes everything it's offered. A view with a fixed frame ignores the offer.",
                          "So when a layout looks wrong, ask what space the view was offered and what size it chose."],
                code: """
                HStack {
                    Text("Brightness")  // as wide as its words
                    Spacer()            // takes what's left over
                    Text("40%")
                }
                .padding()              // a gap around the row
                """,
                takeaway: "The parent offers, the child chooses, the parent places.",
                check: .init(
                    prompt: "Who decides how big a Text view is?",
                    answer: "The Text itself, within the space on offer",
                    distractors: ["The parent, which gives each child a fixed size", "The screen's resolution", "You, by setting its coordinates"],
                    explanation: "A parent can offer more or less space, but the child has the final say on its size."))

        case .modifiers:
            BasicsContent(
                title: "Shaping views with modifiers",
                summary: "Reading the dotted lines in SwiftUI code.",
                keywords: ["padding", "background", "order"],
                intro: ["The lines that start with a dot are modifiers. Each one takes a view and returns a new view that wraps it, with one thing changed.",
                        "Because each modifier wraps the result so far, their order matters."],
                tryThis: "Swap the two modifiers and look at the blue area.",
                details: ["Read modifiers from top to bottom, like layers of wrapping paper. A background covers whatever has been wrapped so far, including any padding already added.",
                          "That's most of the grammar. Every component in this app is a view, with some data and a few modifiers."],
                takeaway: "A modifier wraps a view. Read the chain from top to bottom.",
                check: .init(
                    prompt: "You want a colored background with a gap between its edge and the text. Which order works?",
                    answer: "Padding first, then background",
                    distractors: ["Background first, then padding", "Either order looks the same", "It can't be done with modifiers"],
                    explanation: "Padding makes the view bigger, and then the background fills all of it."))

        case .state:
            BasicsContent(
                title: "State drives the screen",
                summary: "Why the screen updates by itself.",
                keywords: ["@State", "update", "variable"],
                intro: ["State is data that can change while the app runs: a count, some typed text, whether a switch is on.",
                        "Mark a property with @State and SwiftUI stores it and watches it. When it changes, SwiftUI runs body again and updates what's different."],
                tryThis: "Tap the button and watch body run again.",
                details: ["Each run makes a new description, and SwiftUI compares it with the last one. Only real differences reach the screen. But body can run often, so keep it quick and do slow work elsewhere.",
                          "An ordinary property wouldn't work here. Swift won't let body change it, because a view is only a description and gets thrown away."],
                code: """
                struct Counter: View {
                    @State private var count = 0

                    var body: some View {
                        Button("Count: \\(count)") {
                            count += 1
                        }
                    }
                }
                """,
                takeaway: "Change the state, never the screen. The screen follows.",
                check: .init(
                    prompt: "What happens right after count += 1 runs?",
                    answer: "SwiftUI runs body again with the new count",
                    distractors: ["Nothing, until you call a refresh function", "The app restarts the screen", "The button is replaced by a new screen"],
                    explanation: "Changing @State tells SwiftUI that views which read it need another look."))

        case .sharing:
            BasicsContent(
                title: "How components talk",
                summary: "Passing data down, and changes back up.",
                keywords: ["@Binding", "binding", "environment", "share", "pass data"],
                intro: ["Two components often need the same value. A slider sets a photo's brightness, and a label shows it.",
                        "Don't keep two copies, because they'd drift apart. Let the parent own the value and share it with its children."],
                tryThis: "Drag the slider. The label is a different component, but it follows.",
                details: ["Pass a plain value when the child only needs to read it. The child gets the latest one each time it changes.",
                          "Pass a binding when the child also needs to change it. A binding is a two-way connection to the parent's value, and you make one with a dollar sign: $brightness.",
                          "For a value that many views need, the environment hands it down the whole tree, so you don't pass it through every level."],
                code: """
                struct PhotoEditor: View {
                    // Owns the value
                    @State private var brightness = 40.0

                    var body: some View {
                        // Reads it
                        BrightnessLabel(brightness: brightness)
                        // Reads and changes it
                        BrightnessSlider(brightness: $brightness)
                    }
                }

                struct BrightnessSlider: View {
                    @Binding var brightness: Double

                    var body: some View {
                        Slider(value: $brightness, in: 0...100)
                    }
                }
                """,
                takeaway: "One owner for each piece of data. Everyone else reads it or holds a binding to it.",
                check: .init(
                    prompt: "A child view contains a text field that edits the parent's name property. What should the parent pass?",
                    answer: "A binding: $name",
                    distractors: ["The plain value: name", "A copy that the child keeps in @State", "Nothing, children can see everything"],
                    explanation: "The child needs to write as well as read. With a copy, the parent would never hear about the edits."))

        // MARK: Toward an app of your own, each in a file in Models/Chapters

        case .anatomy: .anatomy
        case .structs: .structs
        case .optionals: .optionals
        case .debugging: .debugging
        case .lists: .lists
        case .forms: .forms
        case .owners: .owners
        case .errors: .errors
        case .saving: .saving
        case .waiting: .waiting
        case .internet: .internet
        case .everyone: .everyone
        case .movement: .movement
        case .release: .release
        }
    }
}
