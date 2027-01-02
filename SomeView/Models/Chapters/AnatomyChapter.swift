import Foundation

extension BasicsContent {
    static let anatomy = BasicsContent(
        title: "Anatomy of an app",
        summary: "Which file does what in a new project.",
        keywords: ["@main", "App", "Scene", "WindowGroup", "root view", "#Preview", "file", "project", "assets", "ContentView"],
        intro: ["A new iOS project has very little in it: two Swift files, and a place for pictures and colors called Assets. Every view you write after that can go in a file of its own.",
                "One of the two files starts the app. It has a struct that conforms to App, which means it provides what Swift asks of an app. The @main in front of it says that the program begins here, so an app has exactly one.",
                "Inside is a WindowGroup, which gives your views a window to appear in. The view you put there is the root view. It's the top of the tree, the parent of everything on screen."],
        tryThis: "Tap each file to see what it makes. Then switch to Xcode's preview.",
        details: ["The body of a view returns some View, but the body of an app returns some Scene. A scene is a part of the interface that iOS opens and closes for you, such as a window. On an iPhone, your app fills the screen with one. An iPad app can allow several.",
                  "#Preview is for you, and not for the people who use your app. Xcode shows the view inside it next to your code, so you can check one row without opening the app and finding your way to it.",
                  "The running app ignores all of that. It starts at @main and shows the root view, with the views that one uses. Swift files in the same app can use each other's views without an import, and the names of the files don't matter to Swift. One view in each file just makes them easy to find."],
        takeaway: "@main starts the app, WindowGroup gives it a window, and the root view goes inside. #Preview is only for Xcode.",
        check: .init(
            prompt: "You wrote a SettingsView, and it looks right in the preview. When you run the app, it's nowhere to be found. Why?",
            answer: "No other view in the app uses it yet",
            distractors: ["It needs a @main of its own to show up", "Its #Preview has to be removed first", "Its file has to be named in WindowGroup"],
            explanation: "The app shows its root view and the views inside that one. A #Preview can show any view by itself, even one that the app doesn't use."))
}
