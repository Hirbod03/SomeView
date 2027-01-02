import SwiftUI

struct CoffeeDetail: View {
    let coffee: Coffee

    var body: some View {
        List {
            Section {
                LabeledContent("Brew", value: coffee.brew.rawValue)
                LabeledContent("Rating") {
                    RatingView(rating: coffee.rating)
                }
                LabeledContent("Logged") {
                    Text(coffee.date.formatted(date: .abbreviated, time: .shortened))
                }
            }

            if !coffee.notes.isEmpty {
                Section("Notes") {
                    Text(coffee.notes)
                }
            }
        }
        .navigationTitle(coffee.name)
    }
}

#Preview {
    NavigationStack {
        CoffeeDetail(coffee: Coffee(name: "Flat white", rating: 4, brew: .espresso,
                                    notes: "Nutty and sweet."))
    }
}
