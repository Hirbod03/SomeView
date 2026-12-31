import Foundation

/// Each piece of the sample café screen that can be inspected.
enum CafePart: String, CaseIterable, Identifiable {
    case title, icon, rewards, search, temperature, drinks
    case size, quantity, extraShot, sweetness, pickup, order

    var id: String { rawValue }

    var component: ComponentID {
        switch self {
        case .title: .text
        case .icon: .symbol
        case .rewards: .progress
        case .search: .textField
        case .temperature: .picker
        case .drinks: .grid
        case .size: .menu
        case .quantity: .stepper
        case .extraShot: .toggle
        case .sweetness: .slider
        case .pickup: .datePicker
        case .order: .button
        }
    }

    /// Why this component was chosen for this job.
    var reason: String {
        switch self {
        case .title:
            "The large title style makes this the first thing you read. It also grows if you've set larger text in Settings."
        case .icon:
            "This cup is an SF Symbol from Apple's icon library, so no image file was needed."
        case .rewards:
            "The app knows you have 7 of 10 stars, so it shows a bar. A spinner would hide how close you are."
        case .search:
            "You could be looking for anything, so you can type. The placeholder hints at what to enter."
        case .temperature:
            "There are two short options and only one applies. The segmented style shows both without an extra tap."
        case .drinks:
            "People recognize drinks by their look, so tiles beat rows of text. The columns adapt to the screen width."
        case .size:
            "Size is a quick choice that most people leave alone, so it stays tucked away until it's tapped. A Picker in its menu style would work here too."
        case .quantity:
            "Most people order one or two. Small, exact changes are what a stepper is good at."
        case .extraShot:
            "You either want the extra shot or you don't. It's a true on/off choice."
        case .sweetness:
            "“About this sweet” is a feeling and not a figure, so dragging works well."
        case .pickup:
            "It only offers times from now on, so you can't order a coffee for this morning."
        case .order:
            "It's the only prominent button on the screen, so there's no doubt about the main action."
        }
    }

    var code: String {
        switch self {
        case .title:
            """
            Text("Good morning")
                .font(.largeTitle.bold())
            """
        case .icon:
            """
            Image(systemName: "cup.and.saucer.fill")
                .font(.largeTitle)
            """
        case .rewards:
            """
            ProgressView("7 of 10 stars", value: 7, total: 10)
            """
        case .search:
            """
            TextField("Search drinks", text: $search)
                .textFieldStyle(.roundedBorder)
            """
        case .temperature:
            """
            Picker("Temperature", selection: $isIced) {
                Text("Hot").tag(false)
                Text("Iced").tag(true)
            }
            .pickerStyle(.segmented)
            """
        case .drinks:
            """
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))]) {
                ForEach(drinks) { drink in
                    DrinkTile(drink: drink)
                }
            }
            """
        case .size:
            """
            Menu(size) {
                Button("Small") { size = "Small" }
                Button("Medium") { size = "Medium" }
                Button("Large") { size = "Large" }
            }
            """
        case .quantity:
            """
            Stepper("Quantity: \\(quantity)",
                    value: $quantity, in: 1...10)
            """
        case .extraShot:
            """
            Toggle("Extra shot", isOn: $extraShot)
            """
        case .sweetness:
            """
            Slider(value: $sweetness, in: 0...1)
            """
        case .pickup:
            """
            DatePicker("Pick up", selection: $pickup,
                       in: Date.now...,
                       displayedComponents: .hourAndMinute)
            """
        case .order:
            """
            Button("Place order") { placeOrder() }
                .buttonStyle(.borderedProminent)
            """
        }
    }
}
