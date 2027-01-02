import SwiftUI

/// What Xcode says when something's wrong, to look up while building.
struct XcodeMessagesView: View {
    @State private var query = ""

    var body: some View {
        let groups = XcodeMessages.groups(matching: query)
        List(groups) { group in
            Section(group.title) {
                ForEach(group.messages) { message in
                    NavigationLink { XcodeMessageView(message: message) } label: { MessageText(message: message) }
                        .listRowBackground(Color.surface)
                }
            }
        }
        .onBench()
        .overlay {
            if groups.isEmpty {
                ContentUnavailableView {
                    Label("No message like that", systemImage: "magnifyingglass")
                } description: {
                    Text("This page has only the most common ones. Try one or two words from the message.")
                }
            }
        }
        .navigationTitle("Xcode's messages")
        // A large title would be cut off with very large text.
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Words from the message")
    }
}

private struct MessageText: View {
    let message: XcodeMessage

    var body: some View {
        Text(message.message)
            .font(.subheadline.monospaced())
            .multilineTextAlignment(.leading)
            .padding(.vertical, 2)
    }
}

/// The same rows on a card, for search results in the Library.
struct MessageList: View {
    let messages: [XcodeMessage]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(messages) { message in
                NavigationLink(value: message) {
                    HStack {
                        MessageText(message: message)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: "chevron.forward")
                            .font(.footnote.bold())
                            .foregroundStyle(.tertiary)
                            .accessibilityHidden(true)
                    }
                    .padding(.vertical, 10)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
                }
                if message.id != messages.last?.id { Divider() }
            }
        }
        .buttonStyle(.plain)
        .card()
    }
}

/// One message: what it means, and the code before and after.
struct XcodeMessageView: View {
    let message: XcodeMessage

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                Label {
                    Text(message.message)
                        .font(.callout.monospaced())
                } icon: {
                    Image(systemName: "xmark.octagon.fill")
                        .foregroundStyle(.red)
                        .accessibilityHidden(true)
                }
                .card()

                LessonSection(title: "What it means") { Text(message.meaning) }
                if let before = message.before {
                    LessonSection(title: "Code that causes it") { CodeBlock(code: before) }
                }
                LessonSection(title: "What to do") { Text(message.fix) }
                if let after = message.after {
                    LessonSection(title: "Without the mistake") { CodeBlock(code: after) }
                }
            }
            .page()
        }
        .background(.bench)
        .navigationTitle("Message")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack { XcodeMessagesView() }
}
