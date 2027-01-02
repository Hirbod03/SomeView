import Foundation

extension BasicsContent {
    static let everyone = BasicsContent(
        title: "An app for everyone",
        summary: "People use the same screen in very different ways.",
        keywords: ["accessibility", "VoiceOver", "Dynamic Type", "text size", "contrast", "color blind", "label", "accessibilityLabel", "screen reader", "a11y", "touch target"],
        intro: ["Some people set their text to twice the size. Some can't tell red from green. Some don't see the screen at all, and use VoiceOver: it reads aloud what's under their finger.",
                "That's less work than it sounds. SwiftUI's own controls and text styles handle most of it. It goes wrong where you replace them with something of your own."],
        tryThis: "Meet the same card in three ways. Then turn on the better version and compare.",
        details: ["Use text styles such as .headline and .body, not sizes in points, and don't give text a fixed height. Then it grows with the setting, and the screen makes room for it.",
                  "Never let color say something on its own. Add a word, a symbol or a shape.",
                  "Give every picture that means something a label, and hide the ones that are only decoration. Write Button(\"Delete\", systemImage: \"trash\") even if only the symbol shows, because VoiceOver reads the word.",
                  "Things that belong together should be read together. In a list row with a link, SwiftUI does that for you. In a card of your own, use accessibilityElement(children: .combine).",
                  "Make everything you can tap at least 44 by 44 points. That's about the size of a fingertip.",
                  "Try it yourself. Xcode's preview can show all text sizes side by side. On your iPhone, turn on VoiceOver under Accessibility in Settings, close your eyes, and use your app for a minute."],
        code: """
        // VoiceOver reads the card as “Latte, 4.50, sold out”
        HStack {
            Image("latte-photo-2")
                .accessibilityHidden(true)  // the name says it
            VStack(alignment: .leading) {
                Text("Latte").font(.headline)
                Text("4.50")
            }
            Spacer()
            Label("Sold out", systemImage: "xmark.circle")
                .foregroundStyle(.red)
        }
        .accessibilityElement(children: .combine)
        """,
        takeaway: "Start with standard controls and text styles. Then check what you built yourself: larger, without color, and by ear.",
        check: .init(
            prompt: "A list shows a green dot for open shops and a red one for closed shops. What's the best improvement?",
            answer: "Write “Open” or “Closed” next to the dot",
            distractors: ["Use brighter colors", "Make the dots bigger", "Explain the colors on a help page"],
            explanation: "Many people can't tell red from green, and VoiceOver can't read a color. A word works for everyone."))
}
