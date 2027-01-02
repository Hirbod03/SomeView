import Foundation

extension LessonLibrary {
    /// Questions that only come up in Practice, on top of the one on the lesson page.
    /// Progress is saved by number, so give a new question a new number and never reuse one.
    static func practiceQuestions(for id: ComponentID) -> [Question] {
        switch id {

        // MARK: Actions

        case .button:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "A button deletes someone's account. What should you tell SwiftUI about it?",
                    answer: "Its role is destructive",
                    distractors: ["Its style is prominent", "Its size is large", "Its label is an icon"],
                    explanation: "The role describes what the action means. iOS then styles it to match, usually in red."),
                Question(
                    lesson: id, number: 2,
                    prompt: "People tap “Place order” twice and get two orders. What is the best fix?",
                    answer: "Disable the button while the order is sent",
                    distractors: ["Add a warning not to tap twice", "Make the button smaller", "Move the button into a menu, so it's harder to reach"],
                    explanation: "A disabled button ignores taps and looks unavailable. Preventing a mistake beats warning about it."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Which label tells people most clearly what a button does?",
                    answer: "Send invoice",
                    distractors: ["OK", "Continue", "Tap here to proceed"],
                    explanation: "A verb and the thing it acts on make sense on their own, even to someone who skipped the rest of the screen.")
            ]

        case .menu:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Your toolbar has room for one more icon, but you have five secondary actions. What fits best?",
                    answer: "A menu with all five",
                    distractors: ["Five smaller icons", "An alert that lists all five", "Only the first action"],
                    explanation: "A menu trades an extra tap for space. That's a fair price for actions people use now and then."),
                Question(
                    lesson: id, number: 2,
                    prompt: "A menu contains one item, Rename. What should you do?",
                    answer: "Show Rename as a button",
                    distractors: ["Add another item to fill the menu", "Turn it into a wheel picker", "Leave it, since it saves space"],
                    explanation: "One item takes no more room than the button that opens the menu. The menu only adds a tap."),
                Question(
                    lesson: id, number: 3,
                    prompt: "A menu has a primary action, so a tap runs that action. How do people open the menu itself?",
                    answer: "Touch and hold it",
                    distractors: ["Double-tap it", "Swipe it sideways", "They can't open it anymore"],
                    explanation: "A tap does the common thing, and a long press shows the rest. Nothing on screen says so, so don't put anything essential in there.")
            ]

        case .gestures:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "You add a tap gesture to a Text so it acts like a button. What do you miss out on?",
                    answer: "Pressed feedback and VoiceOver support",
                    distractors: ["Running code when someone taps it", "Changing its color and font", "Support for dark mode and large text sizes"],
                    explanation: "A Button reacts while it's pressed, and VoiceOver announces it as a button. A tap gesture does neither by itself."),
                Question(
                    lesson: id, number: 2,
                    prompt: "Where does a drag feel most natural?",
                    answer: "Moving a card on a board",
                    distractors: ["Confirming a purchase", "Entering a phone number", "Opening a help page"],
                    explanation: "Dragging suits direct manipulation, where the thing moves with your finger. The others need a clear tap or typing."),
                Question(
                    lesson: id, number: 3,
                    prompt: "You want a swipe from the left edge to open a side menu. What might go wrong?",
                    answer: "It competes with swiping to go back",
                    distractors: ["Edge swipes only work on iPad", "It stops buttons near the edge from working", "SwiftUI can't detect a swipe"],
                    explanation: "iOS already uses that swipe for Back. Since iOS 26 it works across the whole screen, not only from the edge. Choose a gesture the system doesn't need, or show a button.")
            ]

        // MARK: Input

        case .toggle:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Which of these is a job for a toggle?",
                    answer: "Show captions",
                    distractors: ["Send feedback", "Choose a language", "Set the number of guests"],
                    explanation: "Captions are either on or off. Sending is a button, a language is a picker and a number of guests is a stepper."),
                Question(
                    lesson: id, number: 2,
                    prompt: "Someone flips a toggle on a settings screen. When should the change apply?",
                    answer: "Right away",
                    distractors: ["After they tap Save", "The next time the app opens", "Once they confirm it in an alert"],
                    explanation: "A toggle works like a light switch. If it also needs a Save button, some people will leave thinking they're done."),
                Question(
                    lesson: id, number: 3,
                    prompt: "In Toggle(\"Wi-Fi\", isOn: $isOn), what does $isOn give the toggle?",
                    answer: "A two-way connection to the value",
                    distractors: ["Its own copy of the value", "The text shown beside the switch", "A function to run after each flip"],
                    explanation: "The dollar sign passes a binding. The toggle reads your value and changes it, so the two always agree.")
            ]

        case .slider:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "A slider covers 0 to 10,000, and people keep missing the number they want. Why?",
                    answer: "A tiny movement skips many values",
                    distractors: ["Sliders only go up to 1,000", "Sliders can't stop on whole numbers", "The slider has no label"],
                    explanation: "The track is only as wide as the screen, so the values are packed close together. Let people type a number like this."),
                Question(
                    lesson: id, number: 2,
                    prompt: "A slider should only stop at 0, 10, 20 and so on. What do you give it?",
                    answer: "A step of 10",
                    distractors: ["A width of 10", "Ten labels", "A range from 0 to 10"],
                    explanation: "The step makes it snap, as in Slider(value: $brightness, in: 0...100, step: 10)."),
                Question(
                    lesson: id, number: 3,
                    prompt: "You add a slider for text size. What helps people most while they drag?",
                    answer: "Sample text that changes with it",
                    distractors: ["A Save button beside it", "An alert that shows the new size", "A spinner until they let go"],
                    explanation: "Sliders are about feel, so show the result live. A number says little about how the text will look.")
            ]

        case .stepper:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Which value suits a stepper best?",
                    answer: "Seats at a restaurant",
                    distractors: ["The price of a house", "A phone number", "The brightness of a photo"],
                    explanation: "A table is for a small, exact number of people. Prices and phone numbers are quicker to type, and brightness suits a slider."),
                Question(
                    lesson: id, number: 2,
                    prompt: "An order form starts at 1, but most customers want about 250. Why is a stepper a poor fit?",
                    answer: "It takes far too many taps",
                    distractors: ["It can't count higher than 100", "It isn't precise enough", "It can't start at 1"],
                    explanation: "Steppers suit small changes near the starting value. Let people type 250 into a text field."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Your stepper lets people order −3 tickets. What is the best fix?",
                    answer: "Give it a range, such as 1 to 10",
                    distractors: ["Show an error below zero", "Explain the limit in the label", "Turn negative numbers into zero at checkout"],
                    explanation: "With a range, the − button is disabled at the lower limit. Nobody can choose an impossible number.")
            ]

        case .picker:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "A form asks for one of 40 countries. Which picker style fits worst?",
                    answer: "Segmented",
                    distractors: ["Menu", "Wheel", "Navigation link"],
                    explanation: "A segmented control shows every option side by side, so it suits 2 to 5 short ones. The others can hold a long list."),
                Question(
                    lesson: id, number: 2,
                    prompt: "People can choose several toppings for a pizza. Why not use a Picker?",
                    answer: "It allows only one choice",
                    distractors: ["It can only show numbers", "It needs at least ten options", "It can't be used in a form"],
                    explanation: "Use a list of toggles instead, so each topping can be on or off."),
                Question(
                    lesson: id, number: 3,
                    prompt: "A calendar shows a day, a week or a month, and people switch often. What fits best?",
                    answer: "A segmented picker",
                    distractors: ["Three toggles", "A wheel picker", "A slider with three steps"],
                    explanation: "Three short options fit side by side, and switching takes one tap. Toggles would let someone turn on two at once.")
            ]

        case .datePicker:
            return [
                Question(
                    // Number 1 said that wheels reach a birth date fastest, which Apple contradicts.
                    lesson: id, number: 4,
                    prompt: "A form has several fields, and one of them is a date. Which DatePicker style takes the least room?",
                    answer: "Compact",
                    distractors: ["Graphical", "Wheel", "They all take the same room"],
                    explanation: "It shows the date in a small button and opens a calendar when someone taps it. The other two are always open."),
                Question(
                    lesson: id, number: 2,
                    prompt: "People set a daily reminder, so only the time matters. What should you use?",
                    answer: "A DatePicker that shows only the time",
                    distractors: ["A DatePicker with a date they can ignore", "Two sliders, for hours and minutes", "A text field with “09:00” as the placeholder"],
                    explanation: "The displayedComponents setting decides which parts appear. Use .hourAndMinute to leave out the date."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Someone types 03/04 into a text field. Why would a DatePicker have been better?",
                    answer: "It leaves no doubt about day and month",
                    distractors: ["It takes up less space on screen", "It works without an internet connection", "It accepts any date format people type"],
                    explanation: "Some countries put the month first and others the day. A DatePicker follows the person's region and gives your code a real date.")
            ]

        case .textField:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "A field asks for a 6-digit code. Which change helps people most?",
                    answer: "Showing the number keyboard",
                    distractors: ["Using a larger font", "Adding a colorful border", "Writing a longer placeholder"],
                    explanation: "Typing is the hard part, and big number keys make it easier. The keyboardType modifier chooses the keyboard."),
                Question(
                    lesson: id, number: 2,
                    prompt: "Your sign-up form has nine text fields, and many people give up. What should you try first?",
                    answer: "Ask only for what you need now",
                    distractors: ["Make the fields smaller, so they all fit", "Replace the labels with placeholders", "Give each field its own color"],
                    explanation: "Every field is work, especially on a phone. Ask for the rest later, when there's a reason to."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Which view should people type a password into?",
                    answer: "SecureField",
                    distractors: ["TextField", "TextEditor", "Text"],
                    explanation: "SecureField hides what's typed. A TextField would show the password to anyone nearby.")
            ]

        case .colorPicker:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "In your drawing app, people can paint in any color they like. What should they choose it with?",
                    answer: "A ColorPicker",
                    distractors: ["Six named swatches", "A menu of color names", "A segmented picker"],
                    explanation: "Any color is welcome here, so the system chooser fits. A short list would hold people back."),
                Question(
                    lesson: id, number: 2,
                    prompt: "A calendar shows work in red and family in green, with no other difference. What is the main problem?",
                    answer: "Some people can't tell the two apart",
                    distractors: ["Red and green use more battery", "iOS reserves red for errors", "The colors won't show in dark mode"],
                    explanation: "Many people have trouble telling red from green. Add a name or an icon, so color isn't the only clue."),
                Question(
                    lesson: id, number: 3,
                    prompt: "You use ColorPicker. Which part of the color chooser do you still have to build?",
                    answer: "None of it",
                    distractors: ["The eyedropper", "The grid of colors", "The sliders"],
                    explanation: "One line of code opens the whole system screen. Look for a ready-made component before you build your own.")
            ]

        // MARK: Display

        case .text:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Someone chooses a very large text size, but your caption stays tiny. What is the likely cause?",
                    answer: "It has a fixed point size",
                    distractors: ["It uses the caption text style", "It's inside a VStack", "It's longer than one line"],
                    explanation: "A font such as .system(size: 11) ignores the setting. The .caption style is small too, but it grows."),
                Question(
                    lesson: id, number: 2,
                    prompt: "You limit an error message to one line. What is the risk?",
                    answer: "The important part gets cut off",
                    distractors: ["The message scrolls sideways by itself", "VoiceOver reads it twice", "The text turns gray"],
                    explanation: "Text that runs out of room ends in “…”. That happens sooner in longer languages and at larger text sizes."),
                Question(
                    lesson: id, number: 3,
                    prompt: "How do you show people where to start reading on a screen?",
                    answer: "Use text styles, such as title and body",
                    distractors: ["Make all of the text bold", "Give every paragraph a different color", "Set the whole screen in Large Title"],
                    explanation: "Differences in size and weight lead the eye. If everything is big or bold, nothing stands out.")
            ]

        case .symbol:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Testers don't understand one of your toolbar icons. What helps most?",
                    answer: "Adding a text label",
                    distractors: ["Making it larger", "Making it multicolor", "Making it bounce when tapped"],
                    explanation: "A trash can works because people have seen it everywhere. An icon they don't know needs words."),
                Question(
                    lesson: id, number: 2,
                    prompt: "Your app shows sales figures as an image of a chart. What do VoiceOver users need?",
                    answer: "A label that says what it shows",
                    distractors: ["A version with stronger colors", "A larger version of the image", "The same image in a newer format"],
                    explanation: "VoiceOver reads the accessibility label you write. Without one, the figures in the image are lost."),
                Question(
                    lesson: id, number: 3,
                    prompt: "What is SF Symbols?",
                    answer: "Apple's library of icons",
                    distractors: ["The font iOS uses for text", "A tool for editing photos", "A set of emoji for messages"],
                    explanation: "It has thousands of icons, which you show by name, as in Image(systemName: \"trash\").")
            ]

        case .photo:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Profile photos come in all shapes, and should fill a circle. Which scaling do you need?",
                    answer: "scaledToFill, cut off by the circle",
                    distractors: ["scaledToFit, with a circle behind it", "Neither, resizable() does it alone", "scaledToFit, with a larger frame"],
                    explanation: "Fill leaves no gaps, and clipShape(.circle) cuts off the rest. With fit, a wide photo leaves empty space above and below."),
                Question(
                    lesson: id, number: 2,
                    prompt: "People in a photo look much too thin in your app. What happened?",
                    answer: "It's resizable, but has no scaling",
                    distractors: ["The photo has too few pixels", "It was saved in the wrong format", "scaledToFit cut off the sides"],
                    explanation: "resizable() alone stretches a picture to the shape of its frame. scaledToFit and scaledToFill both keep its proportions."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Your app shows photos from a website. What should people see before a photo has arrived?",
                    answer: "A placeholder of the same size",
                    distractors: ["Nothing, and then the rest moves down", "An alert that asks them to wait", "A different photo that comes with the app"],
                    explanation: "If the space is kept free, nothing jumps when the photo appears. AsyncImage has a placeholder for that.")
            ]

        case .progress:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Your app is waiting for a server, and you can't tell how long it will take. What should you show?",
                    answer: "A spinner",
                    distractors: ["A bar that stays at 50%", "A bar that fills up on a timer", "An alert that says “Please wait”"],
                    explanation: "A spinner says “working on it” without promising a time. A made-up bar costs you trust."),
                Question(
                    lesson: id, number: 2,
                    prompt: "One photo in a feed is still loading. Where should the spinner go?",
                    answer: "Where the photo will appear",
                    distractors: ["Over the whole screen", "In an alert", "At the top of the feed, above every photo"],
                    explanation: "Only the photo is missing, so people can keep reading the rest."),
                Question(
                    lesson: id, number: 3,
                    prompt: "What can a progress bar tell people that a spinner can't?",
                    answer: "How much is left",
                    distractors: ["That work is under way", "That they need to wait", "That the app hasn't crashed"],
                    explanation: "Both show that something is happening. Only a bar answers “how long?”, so use one when you can measure the work.")
            ]

        // MARK: Layout

        case .stacks:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "A weather row shows a day, an icon and a temperature side by side. Which stack arranges them?",
                    answer: "HStack",
                    distractors: ["VStack", "ZStack", "LazyVStack"],
                    explanation: "H is for horizontal, V is for vertical, and Z is for layers from back to front."),
                Question(
                    lesson: id, number: 2,
                    prompt: "A VStack in a ScrollView holds 5,000 messages, and the screen opens slowly. Why?",
                    answer: "It builds every message at once",
                    distractors: ["It can hold only 100 views", "It draws each message twice", "It has too much spacing between messages"],
                    explanation: "A List or a LazyVStack creates rows as they scroll into view, so the screen can open sooner."),
                Question(
                    lesson: id, number: 3,
                    prompt: "A photo sits on the left. To its right, a name sits above a job title. How do you build that?",
                    answer: "An HStack with a VStack inside",
                    distractors: ["A VStack with an HStack inside", "A ZStack with three layers", "An HStack with all three side by side"],
                    explanation: "The outer row holds the photo and a column. The column holds the two lines of text.")
            ]

        case .scroll:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "You want a row of movie posters that scrolls sideways. What do you build?",
                    answer: "A horizontal ScrollView with an HStack",
                    distractors: ["A List with the posters next to each other", "A horizontal ScrollView with a VStack", "An HStack that's wider than the screen"],
                    explanation: "The ScrollView moves, and the stack arranges. An HStack alone doesn't scroll, however wide it is."),
                Question(
                    lesson: id, number: 2,
                    prompt: "How do you show people that a row of cards goes on to the right?",
                    answer: "Let the next card peek in at the edge",
                    distractors: ["Make the cards exactly as wide as the screen", "Write “Scroll right” above the row", "Let the row scroll by itself"],
                    explanation: "A card that's cut off says “there's more” without a word. If the cards end neatly at the edge, the row looks complete."),
                Question(
                    lesson: id, number: 3,
                    prompt: "When is a List better than a ScrollView with a stack?",
                    answer: "When people manage rows, and swipe to delete them",
                    distractors: ["When there are only three rows", "When the rows go sideways", "When every row has its own design"],
                    explanation: "Swiping, separators and editing come with a List. With a ScrollView, you get more freedom and do more yourself.")
            ]

        case .grid:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Which of these suits a grid best?",
                    answer: "Album covers",
                    distractors: ["Email subjects", "Phone settings", "Steps in a recipe"],
                    explanation: "People recognize covers by how they look. Text is easier to scan in a list, one row at a time."),
                Question(
                    lesson: id, number: 2,
                    prompt: "What does “lazy” mean in LazyVGrid?",
                    answer: "It creates items as they scroll into view",
                    distractors: ["It animates slowly to save battery", "It waits for a tap before it shows anything", "It skips items that look the same"],
                    explanation: "A gallery of 10,000 photos can open quickly, because it doesn't create them all up front."),
                Question(
                    lesson: id, number: 3,
                    prompt: "You want exactly three columns on every screen. What do you give LazyVGrid?",
                    answer: "Three flexible columns",
                    distractors: ["One adaptive column", "Items in groups of three", "Three rows of equal height"],
                    explanation: "You get as many flexible columns as you list. An adaptive column chooses the number for you, based on the width.")
            ]

        case .list:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "People can swipe a row to delete it, but some never find out. What should you add?",
                    answer: "An Edit button",
                    distractors: ["A longer swipe", "A red background on every row", "A sound when the list opens"],
                    explanation: "Swiping is a hidden gesture. An Edit button gives people a visible way to do the same thing."),
                Question(
                    // Number 2 asked the same, but its answer was a List.
                    lesson: id, number: 4,
                    prompt: "You're building a screen with a dozen settings. What is the simplest way to start?",
                    answer: "A Form",
                    distractors: ["A ZStack", "A LazyVGrid", "A TabView"],
                    explanation: "Form is made for groups of controls, and styles them the way people expect. On an iPhone it looks like a grouped List."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Someone deletes a row, but it's back when they reopen the app. What is missing?",
                    answer: "Code that saves the change",
                    distractors: ["A second swipe to confirm", "A different list style", "A lazy stack instead of a List"],
                    explanation: "List shows your data, but it doesn't store it. Saving is still your job.")
            ]

        // MARK: Getting around

        case .navigation:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Which of these is a job for a NavigationStack?",
                    answer: "Albums, then one album, then a photo",
                    distractors: ["Home, Search and Profile", "Small, Medium and Large", "Copy, Duplicate, Share and Delete"],
                    explanation: "Each step goes one level deeper. The others are sections for tabs, options for a picker and actions for a menu."),
                Question(
                    lesson: id, number: 2,
                    prompt: "Someone is four screens deep and taps Done. How does your code take them back to the first screen?",
                    answer: "It empties the path array",
                    distractors: ["It pushes the first screen again", "It opens the first screen in a sheet", "It restarts the app"],
                    explanation: "The array holds the screens on top of the first one. Empty it, and only the first is left."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Why give every screen in a NavigationStack a clear title?",
                    answer: "It tells people where they are",
                    distractors: ["The code won't compile without one", "It makes the screen load faster", "It turns on the swipe to go back"],
                    explanation: "After a few taps it's easy to lose your place. The title says where you are, and Back is the way out."),
                Question(
                    lesson: id, number: 4,
                    prompt: "A link uses value: coffee, and the path is an array of coffees. What does Coffee have to be?",
                    answer: "Hashable",
                    distractors: ["A class", "Optional", "A view"],
                    explanation: "Everything in a path has to be Hashable, which also means that two values can be compared. Add the word to a struct, and Swift does the rest if all its properties are Hashable.")
            ]

        case .tabs:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Someone scrolls far down in Search, visits Library and returns to Search. What should they see?",
                    answer: "The spot where they left off",
                    distractors: ["The top of Search", "A blank Search screen", "A question about whether to continue"],
                    explanation: "Each tab keeps its own position, so people can look at something else without losing their place."),
                Question(
                    lesson: id, number: 2,
                    prompt: "Signing up takes three steps, in order. Why not make each step a tab?",
                    answer: "People could open the steps in any order",
                    distractors: ["A TabView needs at least four tabs", "Tabs can't contain text fields", "Tabs only appear after people sign in"],
                    explanation: "Tabs are places of equal importance. Use a NavigationStack for steps that follow each other."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Your iPhone app has nine sections, each with its own tab. What is the main problem?",
                    answer: "They don't all fit in the tab bar",
                    distractors: ["The sections can't share any data", "Every tab needs its own app icon", "Only the first tab can scroll"],
                    explanation: "An iPhone moves the extra tabs behind one called More, where people may miss them. Keep tabs for the main sections.")
            ]

        case .search:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Someone types “cafe” and should find “Café Central”. Which check does that?",
                    answer: "localizedStandardContains",
                    distractors: ["contains", "hasPrefix", "== after removing the spaces"],
                    explanation: "It ignores capitals and accents, like the search in Apple's own apps. contains wants exactly the same letters."),
                Question(
                    lesson: id, number: 2,
                    prompt: "A search finds nothing. What should the screen show?",
                    answer: "That there are no results for this word",
                    distractors: ["An empty list", "The whole list again", "An alert with an OK button"],
                    explanation: "An empty screen could also be a mistake or slow loading. ContentUnavailableView.search says what happened."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Your list shows the result of a search. Where does that result live?",
                    answer: "Nowhere, it's worked out from the data and the query",
                    distractors: ["In a second @State array", "In the search field", "In the list, which remembers its rows"],
                    explanation: "A second array has to be updated whenever the data or the query changes. Filtering in body is always up to date.")
            ]

        case .sheet:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "People filter a list of hotels and want to see the results as they do. What fits best?",
                    answer: "A half-height sheet",
                    distractors: ["A separate tab", "A full-screen page", "An alert with a button per filter"],
                    explanation: "Choosing filters is a short side task. At half height, the results stay in view."),
                Question(
                    lesson: id, number: 2,
                    prompt: "A task in a sheet has three steps. How should you show them?",
                    answer: "With a NavigationStack inside the sheet",
                    distractors: ["With a new sheet on top for each step", "With three alerts, one after another", "By closing and reopening the sheet each time"],
                    explanation: "People lose track when sheets pile up. In one sheet they can go back a step, or close the whole task at once."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Someone finishes a task in a sheet, and it closes. Where should they be?",
                    answer: "On the screen they opened it from",
                    distractors: ["On the app's first screen", "In a different tab", "In a new sheet that says “Done”"],
                    explanation: "A sheet says “do this, then carry on”. The screen behind it stays where it was.")
            ]

        case .alert:
            return [
                Question(
                    lesson: id, number: 1,
                    prompt: "Someone archives an email, which is easy to reverse. What should the app do?",
                    answer: "Archive it and offer Undo",
                    distractors: ["Ask “Are you sure?” first", "Show an alert once it's archived", "Open a sheet to confirm the details"],
                    explanation: "Asking first slows everyone down. Undo only takes the time of people who made a mistake."),
                Question(
                    lesson: id, number: 2,
                    prompt: "An alert asks “Delete this album?”. Which buttons are clearest?",
                    answer: "Delete and Cancel",
                    distractors: ["Yes and No", "OK and Cancel", "Continue and Go Back"],
                    explanation: "A button that names its action makes sense even to someone who didn't read the question."),
                Question(
                    lesson: id, number: 3,
                    prompt: "Your app shows several alerts a day. How will most people respond after a while?",
                    answer: "They tap OK without reading",
                    distractors: ["They read each one more carefully", "They leave the alert open for later", "They remember what each one said"],
                    explanation: "Each alert spends some attention. Save them for what can't wait, and people will still read them.")
            ]
        }
    }
}
