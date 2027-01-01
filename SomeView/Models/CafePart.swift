import Foundation

/// Each piece of the sample café screen that can be inspected.
enum CafePart: String, CaseIterable, Identifiable {
    case title, icon
    /// Saved with people's progress as "rewards", which is what used to be here.
    case lastOrder = "rewards"
    case search, temperature, drinks
    case size, quantity, extraShot, sweetness, pickup, order

    var id: String { rawValue }

    var component: ComponentID {
        switch self {
        case .title: .text
        case .icon: .symbol
        case .lastOrder: .progress
        case .search: .textField
        case .temperature: .picker
        case .drinks: .grid
        case .size: .picker
        case .quantity: .stepper
        case .extraShot: .toggle
        case .sweetness: .slider
        case .pickup: .datePicker
        case .order: .button
        }
    }

    /// What the part is for. VoiceOver reads it, so it can't give away the component.
    var label: String {
        switch self {
        case .title: "Greeting"
        case .icon: "Coffee cup"
        case .lastOrder: "Your last order"
        case .search: "Drink search"
        case .temperature: "Hot or iced"
        case .drinks: "Drinks"
        case .size: "Size"
        case .quantity: "Quantity"
        case .extraShot: "Extra shot"
        case .sweetness: "Sweetness"
        case .pickup: "Pickup time"
        case .order: "Place order"
        }
    }

    /// Why this component was chosen for this job.
    var reason: String {
        switch self {
        case .title:
            "The large title style makes this the first thing you read. It also grows if you've set larger text in Settings."
        case .icon:
            "This cup is an SF Symbol from Apple's icon library, so no image file was needed. It's only decoration, because Apple doesn't allow symbols in logos or app icons."
        case .lastOrder:
            "The café knows that 2 of your 3 drinks are ready, so it shows a bar. A spinner would hide how much is left."
        case .search:
            "You could be looking for anything, so you can type. It only filters the drinks, so it sits right above them. To search a whole screen, use .searchable, which adds the system's own search field."
        case .temperature:
            "There are two short options and only one applies. The segmented style shows both without an extra tap."
        case .drinks:
            "People recognize drinks by their look, so tiles beat rows of text. The columns adapt to the screen width."
        case .size:
            "Only one size applies, and most people leave it alone. The menu style shows the current choice and tucks the others away until it's tapped."
        case .quantity:
            "Most people order one or two. Small, exact changes are what a stepper is good at."
        case .extraShot:
            "You either want the extra shot or you don't. It's a true on/off choice, and a switch belongs in a row of a list or form, like this one."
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
        case .lastOrder:
            """
            ProgressView("2 of 3 drinks ready",
                         value: 2, total: 3)
            """
        case .search:
            """
            HStack {
                Image(systemName: "magnifyingglass")
                TextField("Search drinks", text: $search)
            }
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
            Picker("Size", selection: $size) {
                Text("Small").tag("Small")
                Text("Medium").tag("Medium")
                Text("Large").tag("Large")
            }
            .pickerStyle(.menu)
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
            Slider(value: $sweetness, in: 0...1) {
                Text("Sweetness")  // for VoiceOver
            }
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
