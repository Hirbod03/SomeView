import SwiftUI

struct GlossaryView: View {
    @State private var query = ""

    var body: some View {
        let groups = Glossary.groups(matching: query)
        List(groups) { group in
            Section(group.title) {
                ForEach(group.terms) { term in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(term.name).font(.headline)
                        Text(term.meaning)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                    .accessibilityElement(children: .combine)
                    .listRowBackground(Color.surface)
                }
            }
        }
        .onBench()
        .overlay {
            if groups.isEmpty { ContentUnavailableView.search(text: query) }
        }
        .navigationTitle("iOS lingo")
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search terms")
    }
}

#Preview {
    NavigationStack { GlossaryView() }
}
