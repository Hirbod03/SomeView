import SwiftUI

struct Snippet: View {
    @State private var reminder = Date.now

    var body: some View {
        DatePicker("Reminder", selection: $reminder,
                   displayedComponents: .hourAndMinute)
    }
}
