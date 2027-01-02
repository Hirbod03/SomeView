import Foundation

extension LessonLibrary {
    /// One question for each lesson about a few lines of code, asked in Practice.
    ///
    /// The code is also in Snippets/<lesson>.swift, in a file that compiles. A test
    /// fails if the two differ, and `Tools/check-samples.sh` compiles the file.
    static func codeQuestion(for id: ComponentID) -> Question {
        switch id {

        // MARK: Actions

        case .button:
            Question(
                lesson: id, number: 5,
                prompt: "When can someone tap this button?",
                code: """
                TextField("Name", text: $name)
                Button("Add") { add(name) }
                    .disabled(name.isEmpty)
                """,
                answer: "Once they've typed something",
                distractors: ["Only while the field is empty", "Always, but it does nothing without a name", "After they've pressed Return"],
                explanation: "The button is disabled while name is empty. Typing changes name, so SwiftUI runs body again and the button becomes available.")

        case .menu:
            Question(
                lesson: id, number: 5,
                prompt: "Someone sorts by date, then opens the menu again. How can they tell what it's sorted by?",
                code: """
                Menu("Sort") {
                    Button("Name") { order = .name }
                    Button("Date") { order = .date }
                }
                """,
                answer: "The menu doesn't show it",
                distractors: ["Date has a checkmark", "Date is in bold text", "The menu is now called Date"],
                explanation: "Buttons only run code, and don't know which one was last. Put a Picker in the menu instead, and iOS marks the current choice.")

        case .gestures:
            Question(
                lesson: id, number: 5,
                prompt: "Someone drags the circle and lets go. What happens?",
                code: """
                Circle()
                    .offset(offset)
                    .gesture(
                        DragGesture()
                            .onChanged { offset = $0.translation }
                            .onEnded { _ in offset = .zero }
                    )
                """,
                answer: "It jumps back to where it started",
                distractors: ["It stays where they let go", "It keeps sliding, then slows to a stop", "It moves to the top left corner of the screen"],
                explanation: "onEnded sets the offset to zero, and an offset is measured from the view's normal place. To leave it there, keep the last offset and add the next drag to it.")

        // MARK: Input

        case .toggle:
            Question(
                lesson: id, number: 5,
                prompt: "What is wrong with this switch?",
                code: """
                @State private var isMuted = false

                var body: some View {
                    Toggle("Sound", isOn: $isMuted)
                }
                """,
                answer: "It's on when the sound is off",
                distractors: ["People can't switch it on", "It needs code to change isMuted", "Its label has to match the variable"],
                explanation: "The label says Sound, but the value means the opposite. Name both after the same thing, such as isSoundOn.")

        case .slider:
            Question(
                lesson: id, number: 5,
                prompt: "How many different sizes can someone choose?",
                code: """
                Slider(value: $size, in: 10...40, step: 5)
                """,
                answer: "7",
                distractors: ["5", "6", "30"],
                explanation: "It stops at 10, 15, 20, 25, 30, 35 and 40. Both ends of the range count.")

        case .stepper:
            Question(
                lesson: id, number: 5,
                prompt: "Someone taps + twice, then − once. What does the label say?",
                code: """
                @State private var count = 4

                var body: some View {
                    Stepper("Tickets: \\(count)", value: $count, in: 0...10, step: 2)
                }
                """,
                answer: "Tickets: 6",
                distractors: ["Tickets: 4", "Tickets: 5", "Tickets: 8"],
                explanation: "Each tap changes count by the step, which is 2. So it goes from 4 to 6, to 8 and back to 6, and the label follows.")

        case .picker:
            Question(
                lesson: id, number: 5,
                prompt: "Someone chooses Large. What is size now?",
                code: """
                @State private var size = "M"

                var body: some View {
                    Picker("Size", selection: $size) {
                        Text("Small").tag("S")
                        Text("Medium").tag("M")
                        Text("Large").tag("L")
                    }
                }
                """,
                answer: "\"L\"",
                distractors: ["\"Large\"", "2", "Still \"M\""],
                explanation: "The tag is the value that the selection gets. The text is only what people see. The tags need the same type as the selection, or choosing one does nothing.")

        case .datePicker:
            Question(
                lesson: id, number: 5,
                prompt: "What can someone choose here?",
                code: """
                DatePicker("Reminder", selection: $reminder,
                           displayedComponents: .hourAndMinute)
                """,
                answer: "A time, but not a day",
                distractors: ["A day, but not a time", "Both a day and a time", "How long the reminder lasts"],
                explanation: "displayedComponents decides which parts people can change. Without it, they can choose both the day and the time.")

        case .textField:
            Question(
                lesson: id, number: 5,
                prompt: "When does the search run?",
                code: """
                TextField("City", text: $city)
                    .onSubmit { search(for: city) }
                """,
                answer: "When they press Return",
                distractors: ["After every letter", "When they tap the field", "As soon as the screen opens"],
                explanation: "onSubmit runs once, when someone is done. To run code after every letter, use .onChange(of: city).")

        case .colorPicker:
            Question(
                lesson: id, number: 5,
                prompt: "What can't people change here?",
                code: """
                ColorPicker("Highlight", selection: $color, supportsOpacity: false)
                """,
                answer: "How see-through the color is",
                distractors: ["How bright it is", "The color itself, after choosing it once", "Anything but red, green and blue"],
                explanation: "Opacity is how much of the background shows through. People can choose it unless you turn it off, as this code does.")

        // MARK: Display

        case .text:
            Question(
                lesson: id, number: 5,
                prompt: "Which font does “Opening hours” have?",
                code: """
                VStack {
                    Text("Opening hours")
                        .font(.title)
                    Text("Every day from 8 to 5")
                }
                .font(.caption)
                """,
                answer: "Title",
                distractors: ["Caption", "Body, because the two cancel out", "Caption, but in the size of a title"],
                explanation: "A font on a stack is for every text inside that doesn't choose its own. So the second text is a caption, and the first one keeps its title font.")

        case .symbol:
            Question(
                lesson: id, number: 5,
                prompt: "What does the last line change?",
                code: """
                Button(action: delete) {
                    Image(systemName: "trash")
                }
                .accessibilityLabel("Delete photo")
                """,
                answer: "What VoiceOver says for the button",
                distractors: ["The text below the icon", "What appears while someone presses the button", "Which icon the button shows"],
                explanation: "Nothing changes on the screen. People who use VoiceOver hear “Delete photo”, which says more than the name of an icon.")

        case .photo:
            Question(
                lesson: id, number: 5,
                prompt: "A photo is twice as wide as it's high. How does it look here?",
                code: """
                Image("beach")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
                """,
                answer: "All of it, with space above and below",
                distractors: ["Cut off on the left and right", "Stretched to a square", "In its own size, larger than the frame"],
                explanation: "Fit makes it as large as possible without cutting anything off. So it's 200 wide and 100 high, in the middle of the square.")

        case .progress:
            Question(
                lesson: id, number: 5,
                prompt: "What does this show?",
                code: """
                ProgressView(value: 3, total: 12)
                """,
                answer: "A bar that is a quarter full",
                distractors: ["A bar that is 3 percent full", "A spinner that turns 3 times", "A bar that fills up in 12 seconds"],
                explanation: "3 of 12 is a quarter. Without a total, the value goes from 0 to 1. Without a value, you get a spinner.")

        // MARK: Layout

        case .stacks:
            Question(
                lesson: id, number: 5,
                prompt: "Where is the price?",
                code: """
                HStack {
                    Text("Total")
                    Spacer()
                    Text("$12")
                }
                """,
                answer: "At the far end of the row",
                distractors: ["Right next to “Total”", "In the middle of the row", "On a line below “Total”"],
                explanation: "The Spacer takes all the room that's left, so it pushes the two texts apart. Without it, they'd sit together in the middle.")

        case .scroll:
            Question(
                lesson: id, number: 5,
                prompt: "What is wrong with this row of cards?",
                code: """
                ScrollView {
                    HStack {
                        ForEach(1...20, id: \\.self) { number in
                            Text("Card \\(number)")
                                .frame(width: 160, height: 90)
                        }
                    }
                }
                """,
                answer: "It scrolls up and down, and not sideways",
                distractors: ["It only shows the first card", "The cards are on top of each other", "It doesn't compile without a List"],
                explanation: "Without a direction, a ScrollView scrolls vertically. ScrollView(.horizontal) lets people reach the cards on the right.")

        case .grid:
            Question(
                lesson: id, number: 5,
                prompt: "How many rows does this grid have?",
                code: """
                let columns = [GridItem(.fixed(80)), GridItem(.flexible())]

                var body: some View {
                    LazyVGrid(columns: columns) {
                        ForEach(1...6, id: \\.self) { number in
                            Text("\\(number)")
                        }
                    }
                }
                """,
                answer: "3",
                distractors: ["1", "2", "6"],
                explanation: "The array has one GridItem for each column, so there are two. Six numbers in two columns make three rows.")

        case .list:
            Question(
                lesson: id, number: 5,
                prompt: "You take out the line with onDelete. What changes?",
                code: """
                List {
                    ForEach(notes) { note in
                        Text(note.title)
                    }
                    .onDelete { notes.remove(atOffsets: $0) }
                }
                """,
                answer: "People can't swipe to delete anymore",
                distractors: ["Deleted rows come back when the app reopens", "A swipe deletes the row without asking", "The list shows only one note"],
                explanation: "onDelete is what makes the rows swipeable. Its code removes the note from your array, and the list follows.")

        // MARK: Getting around

        case .navigation:
            Question(
                lesson: id, number: 5,
                prompt: "Tapping a drink doesn't open anything. What is missing?",
                code: """
                NavigationStack {
                    List(drinks) { drink in
                        NavigationLink(drink.name, value: drink)
                    }
                }
                """,
                answer: "A navigationDestination for drinks",
                distractors: ["An action for each link", "A Button around each drink's name", "A second NavigationStack for the details"],
                explanation: "The link only says which value to open. .navigationDestination(for: Drink.self) says which screen to show for it.")

        case .tabs:
            Question(
                lesson: id, number: 5,
                prompt: "Which tab is open when this view first appears?",
                code: """
                @State private var tab = "search"

                var body: some View {
                    TabView(selection: $tab) {
                        Text("Your feed")
                            .tabItem { Label("Home", systemImage: "house") }
                            .tag("home")
                        Text("Find something")
                            .tabItem { Label("Search", systemImage: "magnifyingglass") }
                            .tag("search")
                    }
                }
                """,
                answer: "Search",
                distractors: ["Home", "The one that was open last time", "None, until someone taps one"],
                explanation: "The selection starts as \"search\", which is the tag of the second tab. Without a selection, the first tab would open.")

        case .search:
            Question(
                lesson: id, number: 5,
                prompt: "What does the list show before anyone has typed something?",
                code: """
                var results: [String] {
                    drinks.filter { $0.localizedStandardContains(query) }
                }

                var body: some View {
                    List(results, id: \\.self) { Text($0) }
                        .searchable(text: $query)
                }
                """,
                answer: "Nothing, because no name contains an empty text",
                distractors: ["All of the drinks", "The first drink", "The drinks from the last search"],
                explanation: "localizedStandardContains is false for an empty text. Check for it first, and return all drinks if query.isEmpty.")

        case .sheet:
            Question(
                lesson: id, number: 5,
                prompt: "Someone swipes the sheet away. What is isEditing now?",
                code: """
                Button("Edit") { isEditing = true }
                    .sheet(isPresented: $isEditing) {
                        EditView()
                    }
                """,
                answer: "false",
                distractors: ["true", "nil", "true, until the button is tapped again"],
                explanation: "The sheet has a binding, so it can change the value too. SwiftUI sets it to false when the sheet closes, and the button works again.")

        case .alert:
            Question(
                lesson: id, number: 5,
                prompt: "When is the note deleted?",
                code: """
                Button("Delete", role: .destructive) { isAsking = true }
                    .alert("Delete this note?", isPresented: $isAsking) {
                        Button("Delete", role: .destructive) { delete() }
                        Button("Cancel", role: .cancel) { }
                    }
                """,
                answer: "After tapping Delete in the alert",
                distractors: ["After tapping the first Delete", "Once the alert closes, whichever button was tapped", "As soon as the alert appears"],
                explanation: "The first button only sets isAsking, which shows the alert. delete() is in the alert's own button, so Cancel leaves the note alone.")
        }
    }
}
