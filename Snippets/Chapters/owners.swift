import SwiftUI

struct Coffee: Identifiable {
    let id = UUID()
    var name: String
}

@Observable
class CoffeeLog {
    var title = "My coffees"
    var coffees: [Coffee] = []
}

struct ContentView: View {
    // The owner
    @State private var log = CoffeeLog()

    var body: some View {
        NavigationStack {
            CoffeeList()
        }
        .environment(log)
    }
}

struct CoffeeList: View {
    // Borrows it from the environment
    @Environment(CoffeeLog.self) private var log

    var body: some View {
        List {
            TitleField(log: log)
            ForEach(log.coffees) { coffee in
                Text(coffee.name)
            }
        }
    }
}

struct TitleField: View {
    // Is given it, and needs a binding
    @Bindable var log: CoffeeLog

    var body: some View {
        TextField("Title", text: $log.title)
    }
}
