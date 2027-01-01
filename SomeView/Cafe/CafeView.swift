import SwiftUI

/// A small but working café order screen, as the sections of a Form. It's the screen that a step of the path takes apart.
struct CafeView: View {
    private struct Drink: Identifiable {
        let name: String
        let symbol: String
        let isIced: Bool
        var id: String { name }
    }

    private let menu = [
        Drink(name: "Latte", symbol: "cup.and.saucer", isIced: false),
        Drink(name: "Espresso", symbol: "mug", isIced: false),
        Drink(name: "Green tea", symbol: "leaf", isIced: false),
        Drink(name: "Iced latte", symbol: "snowflake", isIced: true),
        Drink(name: "Cold brew", symbol: "takeoutbag.and.cup.and.straw", isIced: true),
        Drink(name: "Lemonade", symbol: "drop", isIced: true)
    ]

    @Environment(\.inspector) private var inspector
    @State private var search = ""
    @State private var isIced = false
    @State private var selectedDrink = "Latte"
    @State private var size = "Medium"
    @State private var quantity = 1
    @State private var extraShot = false
    @State private var sweetness = 0.3
    @State private var pickup = Date.now.addingTimeInterval(15 * 60)
    @State private var earliestPickup = Date.now
    /// What was ordered, until someone starts a new order.
    @State private var placedOrder: String?
    /// Grows with the text, so the name of a drink fits on its tile.
    @ScaledMetric(relativeTo: .subheadline) private var tileWidth = 100.0

    private var visibleDrinks: [Drink] {
        let query = search.trimmingCharacters(in: .whitespaces)
        return menu.filter {
            query.isEmpty ? $0.isIced == isIced : $0.name.localizedCaseInsensitiveContains(query)
        }
    }

    private var canOrder: Bool {
        placedOrder == nil && !visibleDrinks.isEmpty
    }

    var body: some View {
        Section {
            HStack {
                Text("Good morning")
                    .font(.largeTitle.bold())
                    .inspectable(.title)
                Spacer()
                Image(systemName: "cup.and.saucer.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.brown)
                    .accessibilityHidden(true)
                    .inspectable(.icon)
            }
            ProgressView("Your last order: 2 of 3 drinks ready", value: 2, total: 3)
                .inspectable(.lastOrder)
        }
        .cafeRows()

        Section {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                TextField("Search drinks", text: $search)
                    .autocorrectionDisabled()
            }
            .inspectable(.search)

            // One row, because a form turns a row with a single button into one wide button
            // for VoiceOver, and a search can leave just one drink.
            VStack(spacing: 24) {
                Picker("Temperature", selection: $isIced) {
                    Text("Hot").tag(false)
                    Text("Iced").tag(true)
                }
                .pickerStyle(.segmented)
                .inspectable(.temperature)

                drinkGrid
                    .inspectable(.drinks)
            }
            .onChange(of: isIced) { keepSelectionVisible() }
            .onChange(of: search) { keepSelectionVisible() }
        }
        .cafeRows()

        Section {
            Picker("Size", selection: $size) {
                ForEach(["Small", "Medium", "Large"], id: \.self) { Text($0) }
            }
            .pickerStyle(.menu)
            .inspectable(.size)

            Stepper("Quantity: \(quantity)", value: $quantity, in: 1...10)
                .inspectable(.quantity)

            Toggle("Extra shot", isOn: $extraShot)
                .inspectable(.extraShot)

            VStack(alignment: .leading) {
                Text("Sweetness")
                    .accessibilityHidden(true)
                Slider(value: $sweetness, in: 0...1) {
                    Text("Sweetness")
                }
            }
            .inspectable(.sweetness)

            DatePicker("Pick up", selection: $pickup, in: earliestPickup..., displayedComponents: .hourAndMinute)
                .inspectable(.pickup)
        }
        .cafeRows()

        Section {
            if let placedOrder {
                confirmation(of: placedOrder)
            }
            Button(action: placeOrder) {
                Text("Place order")
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(canOrder ? Color.surface : Color.secondary)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!canOrder)
            .inspectable(.order)
        }
        .cafeRows()
        .sensoryFeedback(.success, trigger: placedOrder) { _, new in new != nil }
        // Inspect mode shows the screen as it is before ordering.
        .onChange(of: inspector.isActive) { placedOrder = nil }
    }

    /// Shown on the screen rather than in an alert, because it's good news and needs no decision.
    private func confirmation(of order: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Order placed", systemImage: "checkmark.circle.fill")
                .font(.headline)
                .foregroundStyle(.green)
            Text(order)
            Text("This is a pretend café, so nothing was charged.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Button("Start a new order") {
                withAnimation { placedOrder = nil }
            }
            .buttonStyle(.borderless)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func placeOrder() {
        let extras = extraShot ? " with an extra shot" : ""
        let time = pickup.formatted(date: .omitted, time: .shortened)
        let order = "\(quantity) × \(size) \(selectedDrink)\(extras), ready at \(time)."
        withAnimation { placedOrder = order }
        AccessibilityNotification.Announcement("Order placed. \(order)").post()
    }

    @ViewBuilder
    private var drinkGrid: some View {
        if visibleDrinks.isEmpty {
            Text("No drinks match “\(search)”.")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 90)
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: tileWidth), spacing: 12)], spacing: 12) {
                ForEach(visibleDrinks) { drink in
                    tile(for: drink)
                }
            }
        }
    }

    private func tile(for drink: Drink) -> some View {
        let isSelected = drink.name == selectedDrink
        return Button {
            select(drink)
        } label: {
            VStack(spacing: 8) {
                Image(systemName: drink.symbol).font(.title)
                Text(drink.name).font(.subheadline)
            }
            .frame(maxWidth: .infinity, minHeight: 90)
            .background(.inset, in: .rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Also switches between hot and iced, so the drink is still there when the search is cleared.
    private func select(_ drink: Drink) {
        selectedDrink = drink.name
        isIced = drink.isIced
    }

    /// Nobody should order a drink they can't see.
    private func keepSelectionVisible() {
        if !visibleDrinks.contains(where: { $0.name == selectedDrink }), let first = visibleDrinks.first {
            select(first)
        }
    }
}

private extension View {
    /// Rows without lines between them, with room for the outlines of Inspect mode.
    func cafeRows() -> some View {
        listRowBackground(Color.surface)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 12, leading: 18, bottom: 12, trailing: 18))
    }
}
