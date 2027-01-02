import Foundation

enum LessonLibrary {
    static let all: [Lesson] = ComponentID.allCases.map(lesson)

    static func lesson(_ id: ComponentID) -> Lesson {
        switch id {

        // MARK: Actions

        case .button:
            return Lesson(
                id: id, name: "Button", category: .actions,
                summary: "Runs an action when someone taps it.",
                keywords: ["tap", "click", "action", "cta"],
                keyIdea: "A button has two halves: what it looks like (the label) and what it does (the action). Style and role tell people how important or risky the action is.",
                useWhen: ["Something should happen right now: save, send, add, delete.",
                          "One prominent button marks the main action on a screen."],
                avoidWhen: ["You're switching a setting on or off. A toggle shows the current state.",
                            "Several buttons on the screen are all prominent. Then none of them stands out.",
                            "The area people can tap is smaller than 44 × 44 points. It's easy to miss."],
                challenges: ["Tap the live button 3 times",
                             "Change its style to Prominent",
                             "Predict what tapping it does while it's disabled, then try it"],
                question: Question(
                    lesson: id,
                    prompt: "A screen has Save, Share and Duplicate buttons. Saving is the main action. How should you style them?",
                    answer: "Make only Save prominent",
                    distractors: ["Make all three prominent", "Make Save destructive", "Disable Share and Duplicate"],
                    explanation: "Prominence only works by contrast. The destructive role is for actions that lose data, not for important ones."),
                docPath: "button")

        case .menu:
            return Lesson(
                id: id, name: "Menu", category: .actions,
                summary: "Tucks a list of actions behind one button.",
                keywords: ["dropdown", "popup", "more", "overflow", "options"],
                keyIdea: "A menu trades visibility for space. Its actions take an extra tap, so people may never discover them.",
                useWhen: ["You have several related, secondary actions.",
                          "Space is tight, as in a toolbar."],
                avoidWhen: ["The action is the main thing people came to do. Show a button instead.",
                            "There is only one item inside."],
                challenges: ["Open the menu and choose an action",
                             "Turn on Primary action, then tap the button once"],
                question: Question(
                    lesson: id,
                    prompt: "Which action is the best candidate to move into a “more” menu?",
                    answer: "Duplicate, in a photo app",
                    distractors: ["Send, in a messaging app", "Play, in a music app", "The only button on the screen"],
                    explanation: "Menus suit secondary actions. Hiding a core action adds a tap to the thing people do most."),
                docPath: "menu")

        case .gestures:
            return Lesson(
                id: id, name: "Gestures", category: .actions,
                summary: "Lets any view respond to taps, presses and drags.",
                keywords: ["swipe", "drag", "long press", "touch", "tap"],
                keyIdea: "Gestures are invisible. Nothing on screen says “long press me”, so treat them as shortcuts, not as the only way to do something.",
                useWhen: ["Direct manipulation feels natural: moving a card, drawing, zooming a photo.",
                          "You're adding a faster route to something a visible control also does."],
                avoidWhen: ["A Button would do. Buttons also give you pressed states and VoiceOver support.",
                            "The gesture would fight a system one, such as swiping from the edge to go back."],
                challenges: ["Tap the card",
                             "Switch to Long press and hold the card",
                             "Switch to Drag and move the card"],
                question: Question(
                    lesson: id,
                    prompt: "The only way to delete a photo in your app is a long press. What is the main problem?",
                    answer: "Many people will never discover it",
                    distractors: ["iOS doesn't support long presses", "Long presses can't trigger deletion", "It uses too much memory"],
                    explanation: "Hidden gestures need a visible alternative, such as a Delete button or an Edit mode."),
                docPath: "gestures")

        // MARK: Input

        case .toggle:
            return Lesson(
                id: id, name: "Toggle", category: .input,
                summary: "Switches one setting on or off.",
                keywords: ["switch", "checkbox", "on", "off", "boolean", "setting"],
                keyIdea: "A toggle shows a state and changes it at once. In code it is bound to a true/false value, so the two can never disagree.",
                useWhen: ["The choice is truly on or off, such as Airplane Mode.",
                          "The change takes effect immediately."],
                avoidWhen: ["The two options aren't opposites, such as List and Grid. Use a segmented picker.",
                            "It starts an action, such as Send. That's a button."],
                challenges: ["Predict what the switch does when code changes isOn, then try it",
                             "Try the Button style"],
                question: Question(
                    lesson: id,
                    prompt: "Someone must choose between “Metric” and “Imperial”. Why is a toggle a poor fit?",
                    answer: "It wouldn't be clear what “off” means",
                    distractors: ["A toggle can't store which one they chose", "A toggle needs at least three options", "A toggle only works in the Settings app"],
                    explanation: "Toggles suit on/off. A segmented picker shows both options by name."),
                docPath: "toggle")

        case .slider:
            return Lesson(
                id: id, name: "Slider", category: .input,
                summary: "Picks a value from a range by dragging.",
                keywords: ["range", "volume", "brightness", "drag"],
                keyIdea: "Sliders are for “about this much”. They're quick and give live feedback, but they're hard to set to an exact number.",
                useWhen: ["The feel matters more than the figure: brightness, zoom, text size.",
                          "People can see or hear the result as they drag."],
                avoidWhen: ["An exact value matters, such as a quantity or a price.",
                            "The range is so wide that a tiny movement jumps many values.",
                            "You're setting the audio volume. iOS has its own volume view for that."],
                challenges: ["Drag the slider all the way to 100",
                             "Turn on Snap to steps and land on exactly 50"],
                question: Question(
                    lesson: id,
                    prompt: "Which of these fits a slider best?",
                    answer: "Screen brightness",
                    distractors: ["Number of tickets", "Year of birth", "ZIP code"],
                    explanation: "Brightness is judged by eye. The others need exact values, which sliders make fiddly."),
                docPath: "slider")

        case .stepper:
            return Lesson(
                id: id, name: "Stepper", category: .input,
                summary: "Nudges a number up or down with − and +.",
                keywords: ["quantity", "increment", "plus", "minus", "count"],
                keyIdea: "Steppers are precise but slow. They're great for moving 1 to 3, and painful for moving 1 to 300.",
                useWhen: ["People make small, exact changes, such as a number of guests.",
                          "There's a sensible starting value close to what most people want."],
                avoidWhen: ["The value is often far from the default. Use a text field.",
                            "The number isn't visible. A stepper doesn't show its value by itself."],
                challenges: ["Reach the upper limit of 10",
                             "Count by 2 and change the value"],
                question: Question(
                    lesson: id,
                    prompt: "Your stepper works, but testers can't tell what number they've chosen. Why?",
                    answer: "A stepper doesn't show its value by itself",
                    distractors: ["A stepper needs a slider beside it to show numbers", "The range is too small for the number to appear", "A stepper only works with decimals"],
                    explanation: "The control only draws − and +. Include the value in the label, as in “Guests: 3”."),
                docPath: "stepper")

        case .picker:
            return Lesson(
                id: id, name: "Picker", category: .input,
                summary: "Chooses one option from a set.",
                keywords: ["select", "dropdown", "segmented", "wheel", "radio", "choice"],
                keyIdea: "One component, many looks. The segmented control, the pop-up menu and the spinning wheel are all the same Picker with a different style.",
                useWhen: ["Exactly one option can be active.",
                          "Segmented: 2 to 5 short options worth showing at once. Menu: more options, or less space."],
                avoidWhen: ["People can choose several options. Use a list of toggles.",
                            "The items are actions rather than a choice. That's a menu."],
                challenges: ["Choose a different flavor",
                             "Try all three styles"],
                question: Question(
                    lesson: id,
                    prompt: "What is the difference between a segmented control and a wheel in SwiftUI?",
                    answer: "Only the style: both are a Picker",
                    distractors: ["One is for text, the other for numbers", "The wheel allows several choices", "Segmented controls don't store a selection"],
                    explanation: "The selection and options stay the same. Only pickerStyle changes."),
                docPath: "picker")

        case .datePicker:
            return Lesson(
                id: id, name: "DatePicker", category: .input,
                summary: "Chooses a date, a time or both.",
                keywords: ["calendar", "time", "clock", "day", "schedule"],
                keyIdea: "It handles calendars, time zones and regional formats for you. That's why typing dates into a text field is rarely a good idea.",
                useWhen: ["People schedule something, especially near today.",
                          "You can limit the range, such as no dates in the past."],
                avoidWhen: ["Space is tight and you show the wheels or the full calendar. The compact style stays small until someone taps it.",
                            "An approximate answer is enough, such as “this week”."],
                challenges: ["Pick a different day",
                             "Switch to the Graphical style"],
                question: Question(
                    lesson: id,
                    prompt: "A booking app shouldn't accept past dates. What is the best approach?",
                    answer: "Give the DatePicker a range that starts today",
                    distractors: ["Show an error message after each wrong choice", "Use a text field and check what people type", "Hide the date picker in the evening, when the day is over"],
                    explanation: "Preventing a mistake beats reporting it. Dates outside the range can't be selected."),
                docPath: "datepicker")

        case .textField:
            return Lesson(
                id: id, name: "TextField", category: .input,
                summary: "Lets people type a line of text.",
                keywords: ["input", "keyboard", "form", "password", "secure", "search"],
                keyIdea: "Typing on a phone is work. Choosing the right keyboard, and asking for less, helps more than any styling.",
                useWhen: ["The answer is open-ended: a name, a message, a search.",
                          "SecureField is the version for passwords. It hides what's typed."],
                avoidWhen: ["There's a known set of answers. Use a picker.",
                            "The placeholder is the only label. It vanishes as soon as someone types."],
                challenges: ["Type something and press return",
                             "Predict whether the Number keyboard keeps letters out, then try it",
                             "Turn on Secure"],
                question: Question(
                    lesson: id,
                    prompt: "What goes wrong when the placeholder is a field's only label?",
                    answer: "It disappears once someone starts typing",
                    distractors: ["It gets submitted as the value if the field is empty", "It keeps the keyboard from opening", "It only shows in dark mode"],
                    explanation: "When people check a filled-in form, they can't tell what each field was for. Keep a visible label."),
                docPath: "textfield")

        case .colorPicker:
            return Lesson(
                id: id, name: "ColorPicker", category: .input,
                summary: "Opens the system color chooser.",
                keywords: ["color", "colour", "palette", "eyedropper", "theme"],
                keyIdea: "One line of code opens a full system screen, with a grid, a spectrum, sliders and an eyedropper. Look for a system component before you build your own.",
                useWhen: ["People need any color at all, as in a drawing app.",
                          "Color is personal, such as tagging a calendar."],
                avoidWhen: ["Only a few colors look good in your design. Offer those as swatches.",
                            "Color would be the only way to tell things apart. Add a name or an icon."],
                challenges: ["Pick a new color"],
                question: Question(
                    lesson: id,
                    prompt: "Your app has 6 carefully chosen themes. What should people use to choose one?",
                    answer: "Six swatches, each with a name",
                    distractors: ["A ColorPicker", "A text field for hex codes", "Three sliders for red, green and blue"],
                    explanation: "A ColorPicker offers millions of colors, and most would break your design. Offer only what works."),
                docPath: "colorpicker")

        // MARK: Display

        case .text:
            return Lesson(
                id: id, name: "Text", category: .display,
                summary: "Shows words that people read but don't edit.",
                keywords: ["label", "font", "title", "typography", "paragraph"],
                keyIdea: "Pick a role, such as title or caption, instead of a point size. Text styles then grow with each person's preferred reading size.",
                useWhen: ["You need a heading, a paragraph or a caption.",
                          "Text styles set the hierarchy, so the eye knows where to start."],
                avoidWhen: ["Fixed point sizes ignore the reader's text size setting.",
                            "A one-line limit would cut off something important, especially in longer languages."],
                challenges: ["Make the text look like the picture",
                             "Limit it to 1 line and see what is cut"],
                question: Question(
                    lesson: id,
                    prompt: "Why use .font(.headline) rather than .font(.system(size: 17))?",
                    answer: "It follows the reader's text size",
                    distractors: ["It loads faster than a font with a fixed size", "It's the only way to get bold text", "It works without a Text view"],
                    explanation: "Both are 17 points at the default setting, and headline is also semibold. Only the text style adapts when someone chooses larger text."),
                docPath: "text")

        case .symbol:
            return Lesson(
                id: id, name: "SF Symbols", category: .display,
                summary: "Shows an icon from Apple's library.",
                keywords: ["icon", "glyph", "image", "systemName"],
                keyIdea: "SF Symbols is Apple's library of thousands of icons. They behave like letters, so they match the size and weight of the text beside them.",
                useWhen: ["A familiar icon speeds up recognition, such as a trash can.",
                          "You want icons that match the system without drawing them."],
                avoidWhen: ["The meaning isn't widely known. Add a text label.",
                            "The image carries information but has no accessibility label. VoiceOver users would miss it.",
                            "You're making an app icon or a logo. Apple doesn't allow SF Symbols in those."],
                challenges: ["Tap the symbol to make it bounce",
                             "Switch to Multicolor"],
                question: Question(
                    lesson: id,
                    prompt: "You put a symbol next to a headline. How do you make their sizes match?",
                    answer: "Give both the same font",
                    distractors: ["Export the symbol at three sizes", "Stretch it with a frame", "Symbols can't be resized"],
                    explanation: "Symbols act like text characters, so .font sets their size and weight."),
                docPath: "image/init(systemname:)")

        case .photo:
            return Lesson(
                id: id, name: "Image", category: .display,
                summary: "Shows a photo or a drawing of your own.",
                keywords: ["photo", "picture", "illustration", "resizable", "scaledToFit", "scaledToFill", "crop", "aspect ratio", "AsyncImage", "asset"],
                keyIdea: "A picture keeps its own size until you make it resizable. Then decide what happens if its shape doesn't match the space: fit shows all of it, and fill leaves no gaps but cuts something off.",
                useWhen: ["The picture is content: a product, a place, a person.",
                          "It comes with your app. Drag it into Assets, and show it by its name.",
                          "It's on the internet. AsyncImage loads it from a URL, and shows a placeholder in the meantime."],
                avoidWhen: ["It's an icon. An SF Symbol matches the text next to it.",
                            "It's a picture of text. It doesn't grow with the text size, and VoiceOver can't read it.",
                            "It says something, but has no accessibility label. If it's only decoration, use Image(decorative:) instead."],
                challenges: ["Show the whole picture, with nothing stretched",
                             "Fill the frame, with nothing stretched and nothing sticking out"],
                question: Question(
                    lesson: id,
                    prompt: "You put .frame(width: 100, height: 100) on a large photo, and it still covers half of the screen. What is missing?",
                    answer: "resizable(), before the frame",
                    distractors: ["A second frame around the first", "A smaller copy of the photo", "clipped(), after the frame"],
                    explanation: "Without resizable(), a picture is always drawn in its own size, and the frame only reserves space. clipped() would show a small part of it."),
                docPath: "image")

        case .progress:
            return Lesson(
                id: id, name: "ProgressView", category: .display,
                summary: "Shows that work is under way.",
                keywords: ["loading", "spinner", "bar", "activity", "download"],
                keyIdea: "Use a bar when you know how much is left, and a spinner when you don't. A bar is better because it answers “how long?”.",
                useWhen: ["Something takes more than a moment.",
                          "You can measure it: use a bar. You can't: use a spinner."],
                avoidWhen: ["The bar is made up. One that sticks at 99% costs you trust.",
                            "It blocks the whole screen while only one part is loading."],
                challenges: ["Run the pretend download to the end",
                             "Switch to the Spinner"],
                question: Question(
                    lesson: id,
                    prompt: "You're uploading 12 photos and know how many are done. What should you show?",
                    answer: "A progress bar",
                    distractors: ["A spinner", "An alert for each photo", "Nothing until it finishes"],
                    explanation: "You can measure the work, so show it. A spinner would hide information you have."),
                docPath: "progressview")

        // MARK: Layout

        case .stacks:
            return Lesson(
                id: id, name: "Stacks", category: .layout,
                summary: "Arranges views in a column, a row or in layers.",
                keywords: ["vstack", "hstack", "zstack", "row", "column", "layout", "layer"],
                keyIdea: "Most iOS screens are stacks inside stacks. Once you can see the rows and columns in an app you like, you can rebuild it.",
                useWhen: ["VStack for a column, HStack for a row, ZStack for layers.",
                          "You're grouping a handful of related views."],
                avoidWhen: ["You have hundreds of items. A plain stack builds them all at once, so use a List or a lazy stack.",
                            "You're lining up both rows and columns. That's a grid."],
                challenges: ["See all three kinds of stack",
                             "Rebuild the arrangement in the picture"],
                question: Question(
                    lesson: id,
                    prompt: "An avatar has a small green “online” dot over its corner. Which stack does that?",
                    answer: "ZStack",
                    distractors: ["HStack", "VStack", "None, it must be one image"],
                    explanation: "ZStack layers views front to back. Its alignment puts the dot in the corner."),
                docPath: "zstack")

        case .scroll:
            return Lesson(
                id: id, name: "ScrollView", category: .layout,
                summary: "Lets people move through content that's larger than the screen.",
                keywords: ["scroll", "carousel", "horizontal", "swipe", "paging", "snap", "LazyHStack", "LazyVStack"],
                keyIdea: "A ScrollView gives its content as much room as it wants, in one direction. It doesn't arrange anything, so there's nearly always a stack inside.",
                useWhen: ["A page might not fit, for example with large text or on a small iPhone.",
                          "A row of cards goes sideways, and the next one peeks in at the edge."],
                avoidWhen: ["You have rows of data. A List scrolls by itself, and brings separators and swipe actions.",
                            "There's a List inside. Both want to scroll, and the List collapses because it gets no height.",
                            "Something important is only found by scrolling sideways. Many people never do."],
                challenges: ["Find card 8 and tap it",
                             "Make the cards scroll sideways"],
                question: Question(
                    lesson: id,
                    prompt: "Your page looks fine on your iPhone. With very large text, the button at the bottom can't be reached. What do you do?",
                    answer: "Put the page in a ScrollView",
                    distractors: ["Limit the size of the text", "Move the button into a second page", "Make the spacing smaller"],
                    explanation: "A ScrollView makes room for content of any height. When everything fits, the page looks nearly the same."),
                docPath: "scrollview")

        case .grid:
            return Lesson(
                id: id, name: "LazyVGrid", category: .layout,
                summary: "Lays items out in columns, as in the Photos app.",
                keywords: ["grid", "gallery", "columns", "collection", "tiles"],
                keyIdea: "Describe the columns and the grid works out the rows. Adaptive columns fit as many as the screen allows, so one layout suits both iPhone and iPad.",
                useWhen: ["People recognize items by their looks: photos, albums, products.",
                          "There may be many items. “Lazy” means it creates them as they scroll into view."],
                avoidWhen: ["People compare text details. A list is easier to scan.",
                            "The columns get so narrow that tiles are hard to tap."],
                challenges: ["Show 4 columns",
                             "Turn on Adaptive"],
                question: Question(
                    lesson: id,
                    prompt: "What does an adaptive column do?",
                    answer: "Fits as many columns as the width allows",
                    distractors: ["Changes its color in dark mode", "Resizes the text until every item fits", "Hides the items that don't fit on the screen"],
                    explanation: "You give a minimum item width, and the grid chooses the number of columns."),
                docPath: "lazyvgrid")

        case .list:
            return Lesson(
                id: id, name: "List", category: .layout,
                summary: "Shows scrolling rows, and makes swipe actions easy to add.",
                keywords: ["table", "rows", "swipe", "delete", "feed", "settings"],
                keyIdea: "List gives you scrolling, separators and good performance with long data. Swipe to delete takes one more modifier, onDelete. Settings, Mail and Reminders all use this pattern.",
                useWhen: ["People scan or manage many similar items.",
                          "You want standard row behaviour without building it."],
                avoidWhen: ["Pictures matter more than words. Try a grid.",
                            "Swiping is the only way to do something. It's a hidden gesture.",
                            "The rows are controls, as on a settings screen. Form groups and styles those for you."],
                challenges: ["Predict what deleting the second row does to the array, then try it",
                             "Add a row"],
                question: Question(
                    lesson: id,
                    prompt: "Which of these does List give you without building it yourself?",
                    answer: "Scrolling and row separators",
                    distractors: ["Syncing the rows between devices", "A search engine for the rows", "Saving the items to disk"],
                    explanation: "List handles how rows are shown and handled. Storing the data is still your job."),
                docPath: "list")

        // MARK: Getting around

        case .navigation:
            return Lesson(
                id: id, name: "NavigationStack", category: .navigation,
                summary: "Moves deeper into content, with a way back.",
                keywords: ["push", "back", "drill", "screen", "title", "link", "path", "detail", "Hashable", "navigationDestination"],
                keyIdea: "Think of a pile of cards. Opening an item puts a card on top, and Back takes it off. In code the pile is an array of your own data, the path. Change the array and the screens follow.",
                useWhen: ["Each item in a list opens a screen of its own.",
                          "Content has levels: Settings, then Wi-Fi, then a network.",
                          "People need to know where they are and how to return."],
                avoidWhen: ["The sections are equals rather than levels. Use tabs.",
                            "It's a short, separate task. Use a sheet.",
                            "The screen you open edits its item: it only has a copy, so the change has to reach the view that owns the list."],
                challenges: ["Open the demo, then open a coffee",
                             "Go back to the list, with Back or by emptying the path"],
                question: Question(
                    lesson: id,
                    prompt: "Someone taps an email in their inbox to read it. What should happen?",
                    answer: "Push the email onto a NavigationStack",
                    distractors: ["Switch to another tab", "Show it in an alert", "Open it in a menu"],
                    explanation: "Inbox to email is one level deeper, and Back returns to the same place."),
                docPath: "navigationstack")

        case .tabs:
            return Lesson(
                id: id, name: "TabView", category: .navigation,
                summary: "Switches between an app's main sections.",
                keywords: ["tab bar", "sections", "bottom bar", "badge"],
                keyIdea: "Tabs are places, not actions. Each one keeps its own position, so people can leave and come back.",
                useWhen: ["An app has a few sections of equal importance, and they all fit in the tab bar.",
                          "People move between the sections often."],
                avoidWhen: ["The item performs an action, such as Compose. That's a button.",
                            "There are only steps in a sequence. Use a NavigationStack."],
                challenges: ["Open the demo and visit all three tabs"],
                question: Question(
                    lesson: id,
                    prompt: "Which of these does NOT belong in a tab bar?",
                    answer: "Delete",
                    distractors: ["Search", "Library", "Profile"],
                    explanation: "Tabs take you somewhere. Delete does something, so it should be a button."),
                docPath: "tabview")

        case .search:
            return Lesson(
                id: id, name: "Search", category: .navigation,
                summary: "Adds a search field to a screen.",
                keywords: ["searchable", "find", "filter", "query", "search bar", "ContentUnavailableView"],
                keyIdea: "searchable adds the field and puts it in the right place. It only tells you what someone typed. Finding something is your part: filter your data, and show the result.",
                useWhen: ["A list is so long that scrolling takes a while.",
                          "People know what they're looking for, such as a name."],
                avoidWhen: ["The list has five rows. People see what they need at once.",
                            "Nothing was found and the screen stays empty. Say so, for example with ContentUnavailableView.search.",
                            "It has to be spelled exactly right. localizedStandardContains ignores capitals and accents."],
                challenges: ["Find both teas with one search",
                             "Search for something that isn't on the menu"],
                question: Question(
                    lesson: id,
                    prompt: "You add .searchable(text: $query) to a list. The field appears, but typing changes nothing. Why?",
                    answer: "The list still shows all of your data",
                    distractors: ["The field needs a button that starts the search", "Searching only works in a Form", "The query has to be saved first"],
                    explanation: "searchable puts the text into query, and that's all. Let the list show the filtered items, and it changes with each letter."),
                docPath: "adding-a-search-interface-to-your-app")

        case .sheet:
            return Lesson(
                id: id, name: "Sheet", category: .navigation,
                summary: "Slides up a panel for a short, separate task.",
                keywords: ["modal", "popup", "drawer", "bottom sheet", "panel", "detent"],
                keyIdea: "A sheet says “do this, then carry on”. The screen behind stays put, so people know where they'll return to.",
                useWhen: ["The task is self-contained: write a post, choose a filter.",
                          "Half height lets people still see what's behind it."],
                avoidWhen: ["You'd open a sheet from a sheet from a sheet. People lose track.",
                            "A stray swipe would throw away typed text. Confirm first.",
                            "It has a Done button but no Cancel. People need a way out that doesn't save anything."],
                challenges: ["Open the sheet, then swipe it down to close",
                             "Choose Half height and open it"],
                question: Question(
                    lesson: id,
                    prompt: "Someone is halfway through a message in a sheet and swipes down. What should the app do?",
                    answer: "Ask before throwing the draft away",
                    distractors: ["Close at once, even if the text is lost", "Open a second sheet on top of it", "Never allow the sheet to close"],
                    explanation: "Swiping down is easy to do by accident. Protect work, but keep a way out."),
                docPath: "view/sheet(ispresented:ondismiss:content:)")

        case .alert:
            return Lesson(
                id: id, name: "Alerts & dialogs", category: .navigation,
                summary: "Interrupts with something that needs a decision.",
                keywords: ["popup", "warning", "confirm", "action sheet", "message"],
                keyIdea: "Alerts stop everything, so each one spends some attention. Show too many and people tap OK without reading.",
                useWhen: ["Alert: something critical that people must know now.",
                          "Confirmation dialog: choices about something the person just did, such as Delete."],
                avoidWhen: ["It's good news or simple information. Show it on the screen.",
                            "The action can be undone. Offer Undo instead."],
                challenges: ["Show the alert and answer it",
                             "Show the dialog and choose an option"],
                question: Question(
                    lesson: id,
                    prompt: "Which message deserves an alert?",
                    answer: "“This will erase all your data”",
                    distractors: ["“Your profile picture was saved”", "“Welcome back!”", "“3 new articles are ready to read”"],
                    explanation: "Erasing data is serious and permanent. The others can wait quietly on the screen."),
                docPath: "view/alert(_:ispresented:actions:message:)")
        }
    }
}
