import Foundation

extension BasicsChapter {
    /// The one on the chapter's page, then the one that only comes up in Practice.
    var questions: [Question] { [question, practiceQuestion] }

    /// Uses the chapter's idea in a new situation, for people who remember the first question.
    /// Progress is saved by number, so give a new question a new number and never reuse one.
    private var practiceQuestion: Question {
        switch self {
        case .system:
            Question(chapter: self, number: 1,
                     prompt: "You've made two apps, and the second one wants to read a file that the first one saved. Why doesn't that just work?",
                     answer: "Each app can only reach its own files",
                     distractors: ["iOS deletes an app's files when it closes", "A file can only be read on the Mac that made it", "Two apps can't be open on the same iPhone"],
                     explanation: "Every app has a sandbox, and that's true even for two apps by the same person. They need a special arrangement to share files.")
        case .names:
            Question(chapter: self, number: 1,
                     prompt: "A job post asks for experience with UIKit. What would you be working with?",
                     answer: "Apple's older framework for building screens",
                     distractors: ["The language that came before Swift", "A collection of icons by Apple", "The program for testing apps on a Mac"],
                     explanation: "UIKit came before SwiftUI, and many apps still use it or mix the two. The older language is Objective-C.")
        case .views:
            Question(chapter: self, number: 1,
                     prompt: "Three texts are in a VStack, and the VStack is in a ScrollView. What is the parent of the texts?",
                     answer: "The VStack",
                     distractors: ["The ScrollView", "The first text", "The screen"],
                     explanation: "The parent is the view directly around them. The ScrollView is the parent of the VStack, one step further up the tree.")
        case .frame:
            Question(chapter: self, number: 1,
                     prompt: "Someone reads a page in your app for a minute, without touching anything. What does your app do to keep it on the screen?",
                     answer: "Nothing, because nothing has changed",
                     distractors: ["It draws the page again for each frame", "It runs body once a second", "It asks iOS every few seconds to keep the page"],
                     explanation: "Your code runs when something changes. Until then the last picture stays, which also saves battery.")
        case .describing:
            Question(chapter: self, number: 1,
                     prompt: "A screen should say “No coffees yet” as long as there are none. What do you write?",
                     answer: "An if in body that checks if the list is empty",
                     distractors: ["Code that removes the message when a coffee is added", "A timer that checks the list now and then", "A function that draws the screen again"],
                     explanation: "Describe both situations, and SwiftUI shows the one that applies. Nobody has to remember to remove the message.")
        case .layout:
            Question(chapter: self, number: 1,
                     prompt: "A name should be at the left edge of a row and a price at the right edge. What goes between them in the HStack?",
                     answer: "A Spacer",
                     distractors: ["A Text with many spaces in it", "A fixed width for the name", "A second HStack"],
                     explanation: "A Spacer takes all the room that the texts leave over, on every size of screen.")
        case .modifiers:
            Question(chapter: self, number: 1,
                     prompt: "You write .background(.yellow) first and .padding() after it. What is yellow?",
                     answer: "Only the area right behind the text",
                     distractors: ["The text and all of the padding around it", "Only the padding", "The whole screen"],
                     explanation: "The background was added before there was any padding. The padding then goes around it, and stays clear.")
        case .anatomy:
            Question(chapter: self, number: 1,
                     prompt: "You rename ContentView to HomeView everywhere in your project. Does the app still know where to start?",
                     answer: "Yes, because it starts at the type with @main",
                     distractors: ["No, the first view has to be called ContentView", "Yes, because it starts with the first file in the list", "No, unless HomeView has a #Preview"],
                     explanation: "ContentView is only the name that Xcode picks for a new project. The type with @main says which view comes first, whatever its name is.")
        case .state:
            Question(chapter: self, number: 1,
                     prompt: "You forget @State and write var count = 0 in a view. A button runs count += 1. What happens?",
                     answer: "Xcode shows an error, and the app doesn't build",
                     distractors: ["The count goes up, but the screen still shows the old one", "It works, but more slowly", "The app crashes when someone taps the button"],
                     explanation: "A view can't change its own ordinary properties. @State moves the value to a place where SwiftUI keeps it.")
        case .sharing:
            Question(chapter: self, number: 1,
                     prompt: "A row shows a coffee's name and never changes it. What should the parent pass to the row?",
                     answer: "The plain value",
                     distractors: ["A binding, in case it's needed later", "The whole list of coffees", "A copy for the row to keep in @State"],
                     explanation: "A view that only reads needs no more than the value. It gets the new one whenever the name changes.")
        case .structs:
            Question(chapter: self, number: 1,
                     prompt: "You put a coffee, which is a struct, into a second variable and change the name there. What happens to the first one?",
                     answer: "It keeps its name",
                     distractors: ["Its name changes too", "It's empty now", "It can't be used anymore"],
                     explanation: "A struct is copied when you put it somewhere else. The two have nothing to do with each other after that.")
        case .optionals:
            Question(chapter: self, number: 1,
                     prompt: "A coffee's notes are an optional. How do you show them only if there are any?",
                     answer: "if let notes { Text(notes) }",
                     distractors: ["Text(notes!)", "if notes { Text(notes) }", "Text(notes == nil)"],
                     explanation: "if let does two things: it checks that there's a value, and gives it to you as one that isn't optional. With the !, the app crashes if there are no notes.")
        case .debugging:
            Question(chapter: self, number: 1,
                     prompt: "A total on your screen is wrong, and you have no idea why. What is the best first step?",
                     answer: "Pause the app where the total is worked out",
                     distractors: ["Change a few lines until the total is right", "Build the app again from the beginning", "Put every line of the function in a do and catch"],
                     explanation: "Once you see the values, you know which line to change. If you change things at random, you may hide the mistake instead of fixing it.")
        case .lists:
            Question(chapter: self, number: 1,
                     prompt: "The list should show the best coffees first, and your array should stay in the order they were logged. What do you use?",
                     answer: "sorted, which gives you a new array",
                     distractors: ["sort, which puts the array in order", "filter, which keeps the best ones", "A second array that you update by hand"],
                     explanation: "Work out what you show from the data you have. A second array would need an update each time the first one changes.")
        case .forms:
            Question(chapter: self, number: 1,
                     prompt: "Save is gray, and people don't understand why. What helps the most?",
                     answer: "Saying in the form what's still missing",
                     distractors: ["Hiding the button until it works", "Giving the button a brighter color", "Saving anyway, and deleting the coffee later"],
                     explanation: "A gray button says that something's wrong, but not what. A note such as “Name (required)” does.")
        case .owners:
            Question(chapter: self, number: 1,
                     prompt: "Two screens show coffees from the same @Observable store. One of them adds a coffee. What do you do to update the other?",
                     answer: "Nothing, because it reads from the same store",
                     distractors: ["Send it the new coffee", "Close it and open it again", "Give it a store of its own with the same coffees"],
                     explanation: "SwiftUI notices which views read the store, and updates them when it changes. That's the advantage of one owner.")
        case .errors:
            Question(chapter: self, number: 1,
                     prompt: "Your app loads a picture that's only decoration. Without it, the screen is fine too. Which way to call the function fits best?",
                     answer: "try?, and no picture if it's nil",
                     distractors: ["try!, because it nearly always works", "do and catch, with an alert about the picture", "No try at all, because it isn't important"],
                     explanation: "Nobody needs to know why the decoration is missing. An alert would only be in the way, and try! would close the app.")
        case .saving:
            Question(chapter: self, number: 1,
                     prompt: "You add var isFavorite: Bool to your Codable coffee. What happens to files that people saved before?",
                     answer: "They can't be decoded, because the value is missing",
                     distractors: ["They load, and isFavorite is false", "They load without their newest coffee", "iOS converts them to the new format during the update"],
                     explanation: "Decoding wants a value for everything that isn't optional. With Bool?, the old coffees load and have nil.")
        case .waiting:
            Question(chapter: self, number: 1,
                     prompt: "Your async function goes through a huge file by itself, and the screen freezes. Why doesn't async help?",
                     answer: "The function is busy and never steps aside",
                     distractors: ["async only works for functions that talk to servers", "It needs a second await", "The file has more lines than an Int can count"],
                     explanation: "await gives others a turn while you wait for something. This function isn't waiting, it's working, so the work has to go somewhere else.")
        case .internet:
            Question(chapter: self, number: 1,
                     prompt: "A server sends 20 values for each drink, and you only need the name and the price. What does your type look like?",
                     answer: "It has those two properties",
                     distractors: ["It has all 20, or decoding fails", "It has 20 optionals", "It has one property with all the text"],
                     explanation: "Anything in the JSON that your type doesn't mention is ignored. So the server can also add values later without breaking your app.")
        case .everyone:
            Question(chapter: self, number: 1,
                     prompt: "A toolbar button shows only a trash symbol. How does someone who uses VoiceOver find out what it does?",
                     answer: "VoiceOver reads the button's title, which isn't shown",
                     distractors: ["VoiceOver describes the drawing and its color", "They have to tap it and see", "They can't, so symbols need text next to them"],
                     explanation: "That's why Button(\"Delete\", systemImage: \"trash\") has both. The toolbar shows the symbol, and the title is there for everyone who needs it.")
        case .movement:
            Question(chapter: self, number: 1,
                     prompt: "An animation in your app is beautiful and takes two seconds. People have to wait for it before they can go on. What should you do?",
                     answer: "Make it much shorter, or leave it out",
                     distractors: ["Show people how much of it is still left", "Play a sound in the meantime", "Let it run only on new iPhones"],
                     explanation: "Animation should explain a change, and that takes a fraction of a second. After a few times, people only notice the waiting.")
        case .release:
            Question(chapter: self, number: 1,
                     prompt: "Ten friends in other cities should try your app before it's in the App Store. How do they get it?",
                     answer: "With TestFlight",
                     distractors: ["With your free account, over the internet", "By AirDrop from your iPhone", "You send them the Xcode project"],
                     explanation: "You upload a version, and they install it from the TestFlight app. You need to be a member of the Apple Developer Program for that.")
        }
    }
}
