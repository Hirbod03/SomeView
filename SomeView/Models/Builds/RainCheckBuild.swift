import Foundation

extension BuildContent {
    static let rainCheck = BuildContent(
        title: "Rain check",
        summary: "A small app with real weather from the internet.",
        keywords: ["rain", "weather", "forecast", "internet", "network", "API", "URLSession", "async", "await", "JSON", "Decodable", "loading", "offline", "refresh", "app"],
        brief: ["One question, answered every morning: do I need an umbrella? This app asks a weather service and shows the chance of rain for three days.",
                "It's a new project and a small one. What's new is that the data isn't yours. It comes late, sometimes it doesn't come at all, and someone else decided what it looks like.",
                "The weather comes from Open-Meteo. It's free for apps that don't make money, and you don't need an account. In return, the app has to say where the data is from."],
        beforeYouStart: "Make a new project in Xcode, as you did for the coffee log. Call it RainCheck. From the second step on, your Mac needs a connection to the internet.",
        steps: [
            .init(
                title: "Read the answer",
                instructions: ["Start without the internet. Open this address in a browser to see what the service answers: https://api.open-meteo.com/v1/forecast?latitude=52.52&longitude=13.41&daily=precipitation_probability_max&forecast_days=3&timezone=auto",
                               "Copy the answer into your project as a piece of text. Write a type that describes the part you need, which is one list of numbers, and turn the text into it.",
                               "Show a row for each day: its name, the chance of rain, and some advice in words."],
                hints: ["The JSON has an object called daily, and the list is inside it. So you need a struct inside a struct. Both are Decodable, and you can leave out everything else.",
                        "precipitation_probability_max is an awkward name for a property. With enum CodingKeys: String, CodingKey, you can use your own: case rainChance = \"precipitation_probability_max\".",
                        "Text in three quotation marks can have several lines and quotation marks of its own. Data(example.utf8) turns it into data for JSONDecoder().decode(Forecast.self, from: data).",
                        "Make a small struct Day for the rows, with a name, the chance and the advice. zip puts two lists together, here the names of the days and the numbers."],
                check: "The preview shows today, tomorrow and the day after, with the numbers from your text. Change a number in the text, and its row changes.",
                files: [sample(1, "Forecast"), sample(1, "DayRow"), sample(1, "ContentView")]),
            .init(
                title: "Ask for the real one",
                instructions: ["Get the answer from the service instead of from your text. Put that in a type of its own, so your screen doesn't need to know about addresses and JSON.",
                               "Start loading when the screen appears. For now, print a line if it fails.",
                               "Say where the data is from, with a link."],
                hints: ["“Data from the internet” has a function that does nearly the same. Yours returns [Day].",
                        "URL has appending(queryItems:), which takes care of special characters. It's easier to read than one long address, too.",
                        "let (data, response) = try await URLSession.shared.data(from: url) asks and waits. Then check that the response is an HTTPURLResponse with the statusCode 200, and throw URLError(.badServerResponse) if it isn't.",
                        "On the screen, .task { await load() } starts it. In load(), do, catch and days = try await service.days() do the rest."],
                check: "Run the app. After a moment, it shows the same numbers as the browser does now. Then misspell “forecast” in the address on purpose: the list stays empty, and Xcode's console says why. Undo that again.",
                files: [sample(2, "RainService"), sample(2, "ContentView")]),
            .init(
                title: "Show what's going on",
                instructions: ["An empty list could mean anything. Show when the app is loading, and say so if it failed.",
                               "Give people a way to try again.",
                               "Make it impossible for the screen to be loading and failed at once."],
                hints: ["Three situations, and always exactly one of them. Which kind of type is made for that?",
                        "enum LoadState has the cases loading, loaded([Day]) and failed. A single @State property holds it, and a switch in the view shows the right thing.",
                        "ContentUnavailableView is made for screens with nothing to show. It has room for a label, a description and actions.",
                        "A button's action can't use await. Set the state to .loading, and then start Task { await load() }."],
                check: "You see “Loading” for a moment, then the days. Misspell the address again: now the app says that there's no forecast. “Try again” shows that it's loading, and then the same message.",
                files: [sample(3, "ContentView")]),
            .init(
                title: "Choose a place",
                instructions: ["Let people choose between a few places, and load the forecast for the one they chose. Remember the choice for next time.",
                               "Let them pull the list down to refresh it.",
                               "There's a trap. Someone chooses Lima, and right after that Mumbai. What if the answer for Lima comes last?"],
                hints: ["A place has a name, a latitude and a longitude. An enum with a few cases is enough, and a Picker in the toolbar shows them.",
                        "task(id: place) starts its work again when the place changes, and cancels what was still going on. @AppStorage can keep an enum, if the enum has String as its raw value.",
                        ".refreshable { await load() } on the List is all you need to refresh. Don't set the state to .loading there: the list would disappear, and the refresh is canceled along with it.",
                        "In load(), remember which place you asked for: let asked = place. After the await, use the answer only if asked == place and the task isn't canceled."],
                check: "Each place has its own numbers. Switch between them quickly, and the title and the days still belong together. Pull the list down, and it refreshes without going blank. Run the app again, and it opens with the place you chose last.",
                files: [sample(4, "Place"), sample(4, "RainService"), sample(4, "ContentView")])
        ],
        extras: ["Show the highest temperature as well. It's called temperature_2m_max, and you can ask for several things with a comma between them.",
                 "If refreshing fails, the old forecast disappears. Keep it on the screen, and say that it's from earlier.",
                 "Save the last answer to a file, as in the coffee log, and show it when there's no connection.",
                 "Let people search for their own town. Open-Meteo has a second service that finds places by name.",
                 "Look up WeatherKit, Apple's own weather service. It needs a paid developer account, and the data arrives as Swift types."])

    private static func sample(_ folder: Int, _ name: String) -> Sample {
        Sample("Builds/RainCheck/\(folder)/\(name).swift")
    }
}
