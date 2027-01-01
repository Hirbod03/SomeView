import Foundation

extension BuildContent {
    static let profileCard = BuildContent(
        title: "Build a profile card",
        summary: "Your first view in Xcode, used for two people.",
        keywords: ["profile", "card", "contact", "project", "preview", "console", "print", "extract", "reuse"],
        brief: ["Make a card that introduces someone: a picture, a name, a line about them and a button. Then use the same card for two people.",
                "The steps say what to make, and leave the code to you. Everything you need was in this stage. Try each step yourself first, then open a hint if you're stuck."],
        beforeYouStart: "You need a Mac with Xcode. Create a new iOS App project that uses SwiftUI, and call it Profiles. Then put your phone beside your Mac. The screen stays on while this page is open.",
        steps: [
            .init(
                title: "Put a name on screen",
                instructions: ["Open ContentView.swift. Your new project already describes a globe and a greeting there, and the preview next to the code shows them.",
                               "Delete what's inside body and start again with one view: a name, yours or anyone else's. Make it large and bold."],
                hints: ["Text is the view that shows words. They go in quotes, between its parentheses.",
                        "The size comes from the font modifier. Give it a text style, such as title, and not a number.",
                        "Write Text(\"Sam Lee\"), then .font(.title) and .bold() on the lines below it."],
                check: "The name, in large bold letters in the middle of the preview.",
                files: [sample(1, "ContentView")]),
            .init(
                title: "Add a picture and a line about them",
                instructions: ["Put a symbol above the name. Pick one that fits what this person does, such as a map for someone who plans the trips. Make it large, in the app's accent color.",
                               "Below the name, add a few words about them. Make these smaller and lighter than the name."],
                hints: ["Body now has three views in a column, so they need a container. Which stack makes a column?",
                        "Image(systemName: \"map.circle.fill\") shows a symbol. Its size comes from a font, just like text. Apple's free SF Symbols app for the Mac has all the names.",
                        "Use .foregroundStyle(.tint) for the accent color, and .foregroundStyle(.secondary) for lighter text. The font .subheadline is a good size for the last line."],
                check: "A column with the symbol, the name and the line about them, all centered.",
                files: [sample(2, "ContentView")]),
            .init(
                title: "Line them up",
                instructions: ["Move the symbol to the left of the two texts, like a contact in a list.",
                               "Let both texts start at the same left edge, and leave a clear gap between them and the symbol."],
                hints: ["You need two stacks now, one inside the other. The row holds the symbol and the column of texts.",
                        "A VStack centers its views unless you give it an alignment. The one you want is called leading. That's the side where reading starts, so it's the left in English.",
                        "Put the Image and a VStack(alignment: .leading) inside an HStack(spacing: 16). The VStack holds both texts."],
                check: "The symbol on the left. Next to it, the name and the line below it start at the same left edge.",
                files: [sample(3, "ContentView")]),
            .init(
                title: "Turn it into a card",
                instructions: ["Put a light color with rounded corners behind the row. Leave some room between the edge of the color and what's on it.",
                               "Make the card as wide as the screen, with a small gap on both sides."],
                hints: ["Each modifier wraps what came before it. So should the padding or the background come first?",
                        "A Spacer at the end of the row takes the space that's left over. That makes the whole row as wide as it can be.",
                        "To get both the color and the corners, use .background(.teal.opacity(0.2), in: .rect(cornerRadius: 20)).",
                        "You need padding twice. Before the background it makes room inside the card, and after the background it makes the gap around it."],
                check: "A wide card with the symbol and the texts on its left side. They're easy to read in light and in dark mode.",
                files: [sample(4, "ContentView")]),
            .init(
                title: "Give it a button",
                instructions: ["Add a button to the card that says “Say hi”, below the row. Give it the bordered style.",
                               "When someone taps it, print a short message. In Swift, print writes a line to Xcode's console. That's for you, and people who use the app never see it.",
                               "To make a button change the screen you need state, which is in the next stage."],
                hints: ["The card is now a column of two things: the row you have, and the button. So the padding and the background belong to the column.",
                        "Use VStack(alignment: .leading, spacing: 16) for the column. A button has a title, followed by the code to run in braces.",
                        "Write Button(\"Say hi\") { print(\"Hi, Sam Lee\") }, with .buttonStyle(.bordered) below it."],
                check: "The button is on the card, and it reacts when you press it. To see the message, run the app in the Simulator with Product > Run. Tap the button, and the line appears in the console at the bottom of Xcode.",
                files: [sample(5, "ContentView")]),
            .init(
                title: "Use the card twice",
                instructions: ["Your card can only show one person. Make it a view of its own, and you can use it for anyone.",
                               "Add a file called ProfileCard.swift and move the card into it. Give the new view a property for everything that differs from person to person: the name, the line about them and the symbol.",
                               "Then let ContentView show two cards, one above the other."],
                hints: ["In Xcode, the template for the new file is called SwiftUI View. It comes with a body and a #Preview.",
                        "Write the properties above body, such as let name: String. Then use name in place of the words in quotes.",
                        "You fill in the properties when you create the view: ProfileCard(name: \"Sam Lee\", role: \"Plans the trips\", symbol: \"map.circle.fill\"). The #Preview in ProfileCard.swift needs them too.",
                        "Leave the outer padding out of ProfileCard, and put it around the two cards in ContentView. Then each screen can decide how much room its cards get."],
                check: "Two cards with different people on them. Run the app again and tap both buttons. The console shows the name of the person whose button you tapped.",
                files: [sample(6, "ContentView"), sample(6, "ProfileCard")])
        ],
        extras: ["Give each person a color of their own. That takes one more property: let color: Color.",
                 "Add someone with a very long name. What happens to the card?",
                 "Try the largest text size in the preview. Does everything still fit?",
                 "Use a real photo. Drag a square one into Assets and show it with Image and its name. It needs .resizable(), a frame and .clipShape(.circle)."])

    private static func sample(_ step: Int, _ name: String) -> Sample {
        Sample("Builds/ProfileCard/\(step)/\(name).swift")
    }
}
