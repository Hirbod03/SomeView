import SwiftUI

/// A tiny debugger: a function with a mistake, a breakpoint, and its variables.
struct DebuggingFigure: View {
    /// What the debugger shows while it's paused before a line.
    private struct Pause {
        let line: Int
        let values: String
    }

    private static let ratings = [4, 5, 3]
    private static let breakpoint = 2
    private static let wrongLine = 4

    /// Nil before the function runs, and the number of pauses once it's over.
    @State private var step: Int?
    @State private var isFixed = false
    @State private var wrongGuess: Int?

    private var code: [String] {
        ["func average(of ratings: [Int]) -> Double {",
         "    var sum = 0",
         "    for rating in ratings {",
         isFixed ? "        sum += rating" : "        sum = rating",
         "    }",
         "    return Double(sum) / Double(ratings.count)",
         "}"]
    }

    private var pauses: [Pause] {
        var sum = 0
        var pauses = [Pause(line: Self.breakpoint, values: "ratings = [4, 5, 3]")]
        for rating in Self.ratings {
            pauses.append(Pause(line: 4, values: "rating = \(rating), sum = \(sum)"))
            sum = isFixed ? sum + rating : rating
        }
        pauses.append(Pause(line: 6, values: "sum = \(sum)"))
        return pauses
    }

    private var current: Pause? { step.flatMap { pauses.indices.contains($0) ? pauses[$0] : nil } }
    private var isOver: Bool { step == pauses.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(code.enumerated()), id: \.offset) { index, text in
                    line(index + 1, text)
                }
            }
            .padding(6)
            .background(.inset, in: .rect(cornerRadius: 12))

            Text(values)
                .font(.footnote.monospaced())
                .frame(maxWidth: .infinity, minHeight: 20, alignment: .leading)
                .padding(10)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color(.separator))
                }

            Button(step == nil ? "Run" : isOver ? "Run again" : "Step Over", action: next)
                .buttonStyle(.bordered)
                .controlSize(.large)

            Caption(explanation)
                .frame(minHeight: 66, alignment: .top)
        }
    }

    /// A button only while there's something to find, because a disabled one is hard to read.
    @ViewBuilder private func line(_ number: Int, _ text: String) -> some View {
        Group {
            if isFixed || step == nil {
                row(number, text)
                    .accessibilityElement()
            } else {
                Button { pick(number) } label: { row(number, text) }
                    .buttonStyle(.plain)
            }
        }
        .accessibilityLabel("Line \(number): \(text.trimmingCharacters(in: .whitespaces))")
        .accessibilityValue([number == Self.breakpoint ? "Breakpoint" : nil,
                             current?.line == number ? "Paused here" : nil].compactMap(\.self).joined(separator: ", "))
    }

    private func row(_ number: Int, _ text: String) -> some View {
        let hasBreakpoint = number == Self.breakpoint
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("\(number)")
                .foregroundStyle(hasBreakpoint ? .white : .secondary)
                .frame(width: 22)
                // In the color that Xcode uses.
                .background(hasBreakpoint ? Color.blue : .clear, in: .rect(cornerRadius: 4))
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.caption.monospaced())
        // The numbers and the code have to stay next to each other.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.vertical, 6)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(current?.line == number ? Color.green.opacity(0.25) : .clear, in: .rect(cornerRadius: 6))
        .contentShape(.rect)
    }

    private func pick(_ number: Int) {
        if number == Self.wrongLine {
            isFixed = true
            wrongGuess = nil
            step = nil
        } else {
            wrongGuess = number
        }
        AccessibilityNotification.Announcement(explanation).post()
    }

    private var values: String {
        if let current { return current.values }
        return isOver ? "average = \(isFixed ? "4.0" : "1.0")" : "Not running"
    }

    private func next() {
        wrongGuess = nil
        if let step, !isOver { self.step = step + 1 } else { step = 0 }
        AccessibilityNotification.Announcement(values).post()
    }

    private var explanation: String {
        if let wrongGuess { return "Line \(wrongGuess) does what it should. Step through the loop and watch sum." }
        if isFixed {
            return isOver ? "4.0 is right. You didn't have to guess: the values showed you where it went wrong."
                : step == nil ? "That's the line. It replaced sum with each rating, and now += adds it. Run it again to check."
                : "Watch sum grow with each rating."
        }
        guard let step else { return "There's a breakpoint at line 2. The function will stop there." }
        switch step {
        case 0: return "It's paused before line 2, so sum doesn't exist yet."
        case 1: return "It's in the loop now, and about to handle the first rating."
        case 2: return "sum is 4, as it should be after one rating."
        case 3: return "4 and 5 were added, so sum should be 9. Is it?"
        case 4: return "The loop is over. Which line gave sum this value? Tap it."
        default: return "1.0 can't be the average of 4, 5 and 3. Tap the line that's wrong, or run it again."
        }
    }
}
