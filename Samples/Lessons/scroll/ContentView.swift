import SwiftUI

struct Card: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.title2.bold())
            .foregroundStyle(.white)
            .frame(width: 260, height: 160)
            .background(.blue, in: .rect(cornerRadius: 20))
    }
}

struct ContentView: View {
    private let cities = ["Lisbon", "Oslo", "Seoul", "Quito", "Cairo", "Auckland"]

    var body: some View {
        // The page scrolls up and down, so everything can be reached with large text too.
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Where to next?")
                    .font(.largeTitle.bold())
                    .padding(.horizontal)

                ScrollView(.horizontal) {
                    // Lazy means that it makes each card shortly before it's seen.
                    LazyHStack(spacing: 12) {
                        ForEach(cities, id: \.self) { city in
                            Card(title: city)
                        }
                    }
                    .scrollTargetLayout()
                }
                // Stops with a card at the edge, and not in the middle of one.
                .scrollTargetBehavior(.viewAligned)
                // Space at both ends that the cards can still scroll through.
                .contentMargins(.horizontal, 16, for: .scrollContent)
                .scrollIndicators(.hidden)

                Text("Swipe the cards sideways. The next one peeks in at the edge, so people can see that there's more.")
                    .padding(.horizontal)
            }
            .padding(.vertical)
        }
    }
}

#Preview {
    ContentView()
}
