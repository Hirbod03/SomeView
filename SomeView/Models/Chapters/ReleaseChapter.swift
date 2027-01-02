import Foundation

extension BasicsContent {
    static let release = BasicsContent(
        title: "From your Mac to an iPhone",
        summary: "Your own phone, your friends, and the App Store.",
        keywords: ["device", "iPhone", "signing", "team", "Apple Account", "Developer Mode", "untrusted developer", "TestFlight", "App Store", "App Store Connect", "release", "publish", "review", "beta", "archive", "developer program", "price", "cost"],
        intro: ["In the Simulator, your app runs on a very fast pretend iPhone without a camera. On a real one you notice more: how it feels in your hand, in the sun, and with a bad connection.",
                "An iPhone only opens apps if it knows who made them. That's what signing is for, and Xcode does nearly all of it. What else you need depends on who should get the app."],
        tryThis: "Choose who the app is for, and see what it takes.",
        details: ["To try it on your own iPhone, connect it to your Mac and choose it at the top of Xcode's window, where the Simulator's name was. The first time, your Mac tells you to turn on Developer Mode. That's on the iPhone, in Settings under Privacy & Security.",
                  "With a free account, iOS may also say that the developer isn't trusted. That's you. In Settings, go to General, then VPN & Device Management, and trust your account. The iPhone needs to be online for that.",
                  "With a free account, the app stops opening after 7 days. Run it from Xcode again and it works for another 7. What it has saved stays, as long as you don't delete the app.",
                  "For everyone else, you need to be a member of the Apple Developer Program. You upload the app once, and both TestFlight and the App Store use that upload.",
                  "App Review looks at every version for the App Store. Apps are often rejected for simple reasons: they crash, a button does nothing, or they ask for data without saying why. Test on a real iPhone first, and read the App Review Guidelines once."],
        takeaway: "Your own iPhone costs nothing. Try your app there early, and not only when it's finished.",
        check: .init(
            prompt: "You have a free Apple Account and want to use your coffee log on your own iPhone. What happens after a week?",
            answer: "It stops opening until you run it from Xcode again",
            distractors: ["Nothing, it stays for good", "It's deleted with all its coffees", "You have to send it to App Review"],
            explanation: "A free account signs an app for 7 days. Members of the Apple Developer Program don't have to repeat it every week."))
}
