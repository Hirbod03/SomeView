import SwiftUI

/// A small but working café order screen. It's the specimen in the Explore tab.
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

    @State private var search = ""
    @State private var isIced = false
    @State private var selectedDrink = "Latte"
    @State private var size = "Medium"
    @State private var quantity = 1
    @State private var extraShot = false
    @State private var sweetness = 0.3
    @State private var pickup = Date.now.addingTimeInterval(15 * 60)
    @State private var earliestPickup = Date.now
    @State private var isShowingConfirmation = false

    private var visibleDrinks: [Drink] {
        let query = search.trimmingCharacters(in: .whitespaces)
        return menu.filter {
            query.isEmpty ? $0.isIced == isIced : $0.name.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            HStack {
                Text("Good morning")
                    .font(.largeTitle.bold())
                    .inspectable(.title)
                Spacer()
                Image(systemName: "cup.and.saucer.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.brown)
                    .accessibilityLabel("Café logo")
                    .inspectable(.icon)
            }

            ProgressView("7 of 10 stars to a free drink", value: 7, total: 10)
                .inspectable(.rewards)

            TextField("Search drinks", text: $search)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .inspectable(.search)

            Picker("Temperature", selection: $isIced) {
                Text("Hot").tag(false)
                Text("Iced").tag(true)
            }
            .pickerStyle(.segmented)
            .inspectable(.temperature)

            drinkGrid
                .inspectable(.drinks)

            HStack {
                Text("Size")
                Spacer()
                Menu {
                    ForEach(["Small", "Medium", "Large"], id: \.self) { option in
                        Button(option) { size = option }
                    }
                } label: {
                    Label(size, systemImage: "chevron.up.chevron.down")
                }
                .accessibilityLabel("Size, \(size)")
                .inspectable(.size)
            }

            Stepper("Quantity: \(quantity)", value: $quantity, in: 1...10)
                .inspectable(.quantity)

            Toggle("Extra shot", isOn: $extraShot)
                .inspectable(.extraShot)

            VStack(alignment: .leading) {
                Text("Sweetness")
                Slider(value: $sweetness, in: 0...1) {
                    Text("Sweetness")
                }
                .inspectable(.sweetness)
            }

            DatePicker("Pick up", selection: $pickup, in: earliestPickup..., displayedComponents: .hourAndMinute)
                .inspectable(.pickup)

            Button {
                isShowingConfirmation = true
            } label: {
                Text("Place order")
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(.surface)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .inspectable(.order)
        }
        .onChange(of: isIced) { selectFirstVisibleDrink() }
        .alert("Order placed", isPresented: $isShowingConfirmation) {
            Button("OK") { }
        } message: {
            Text("\(quantity) × \(size) \(selectedDrink)\(extraShot ? " with an extra shot" : ""), ready at \(pickup.formatted(date: .omitted, time: .shortened)). This is a pretend café, so nothing was charged.")
        }
    }

    @ViewBuilder
    private var drinkGrid: some View {
        if visibleDrinks.isEmpty {
            Text("No drinks match “\(search)”.")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 90)
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                ForEach(visibleDrinks) { drink in
                    tile(for: drink)
                }
            }
        }
    }

    private func tile(for drink: Drink) -> some View {
        let isSelected = drink.name == selectedDrink
        return Button {
            selectedDrink = drink.name
        } label: {
            VStack(spacing: 8) {
                Image(systemName: drink.symbol).font(.title)
                Text(drink.name).font(.subheadline)
            }
            .frame(maxWidth: .infinity, minHeight: 90)
            .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func selectFirstVisibleDrink() {
        if let first = visibleDrinks.first {
            selectedDrink = first.name
        }
    }
}
