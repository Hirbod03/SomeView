import Foundation

extension BasicsContent {
    static let movement = BasicsContent(
        title: "Movement with a purpose",
        summary: "Animation that helps people follow what happened.",
        keywords: ["animation", "animate", "withAnimation", "transition", "move", "fade", "spring", "Reduce Motion", "motion"],
        intro: ["When something on the screen changes at once, people have to find out what's different. If it moves there, they see it happen.",
                "You don't draw the steps in between. You change the state as always, and tell SwiftUI to animate the change. It knows how the screen looked before and how it looks now, and fills in the rest."],
        tryThis: "Add and remove a few drinks without animation, then with it. Turn on Reduce Motion and compare.",
        details: ["Put the change in withAnimation, and everything on the screen that depends on it moves. To animate only one view, use .animation(.default, value: count) on it. It runs whenever that value changes.",
                  "A transition says how a view comes and goes. Without one, it fades. It only plays if the change is animated.",
                  "Sheets and navigation already animate by themselves, and so does swiping to delete in a list. A list that gets a new row from your code doesn't, so use withAnimation there too.",
                  "Keep it short, and use it to explain something. An animation that people wait for becomes annoying the third time.",
                  "Movement makes some people dizzy, so iOS has a setting called Reduce Motion. The system tones down its own animations, and accessibilityReduceMotion tells you to do the same with yours. Fading is a good replacement for moving."],
        code: """
        struct DrinkList: View {
            @State private var drinks = ["Latte"]
            @Environment(\\.accessibilityReduceMotion) private var reduceMotion

            var body: some View {
                VStack {
                    ForEach(drinks, id: \\.self) { drink in
                        Text(drink)
                            .transition(reduceMotion ? .opacity
                                        : .move(edge: .leading).combined(with: .opacity))
                    }
                    Button("Add espresso") {
                        withAnimation { drinks.append("Espresso") }
                    }
                    .disabled(drinks.contains("Espresso"))
                }
            }
        }
        """,
        takeaway: "Change the state inside withAnimation, and SwiftUI shows the way from before to after.",
        check: .init(
            prompt: "You want a new row to slide in. What do you animate?",
            answer: "The change to the data",
            distractors: ["Each position of the row, one after another", "The screen, by drawing it again and again", "Nothing, because SwiftUI animates every change by itself"],
            explanation: "Add the item inside withAnimation. SwiftUI compares the screen before and after, and moves everything that's in a new place."))
}
