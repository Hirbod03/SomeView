import Foundation

/// Something Xcode says when code is wrong, and how to read it.
struct XcodeMessage: Identifiable, Hashable {
    /// Also the name of its folder in Mistakes.
    let id: String
    /// Word for word. `Tools/check-samples.sh` checks it with the compiler.
    let message: String
    /// What it's trying to say.
    let meaning: String
    /// What to do about it, which isn't always what Xcode suggests.
    let fix: String
    /// The smallest code that causes it, and the same code without the mistake.
    /// Nil if the problem isn't in the code.
    var before: String?
    var after: String?

    /// Names in quotation marks don't count, because people look up a message with their own.
    func matches(_ query: String) -> Bool {
        if Search.matches(query, in: [message, meaning, fix]) { return true }
        // Typing on an iPhone gives curly quotation marks.
        let plain = query.replacing(#/['‘’][^'‘’]*['‘’]/#, with: " ")
        let words = Self.words(in: plain)
        return words.count > 1 && Set(words).isSubset(of: Self.words(in: message))
    }

    private static func words(in text: String) -> [String] {
        text.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }
}

struct XcodeMessageGroup: Identifiable {
    let title: String
    let messages: [XcodeMessage]
    var id: String { title }
}

enum XcodeMessages {
    static let all = groups.flatMap(\.messages)

    static func groups(matching query: String) -> [XcodeMessageGroup] {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return groups }
        return groups.compactMap { group in
            let messages = group.messages.filter { $0.matches(query) }
            return messages.isEmpty ? nil : XcodeMessageGroup(title: group.title, messages: messages)
        }
    }

    static let groups = [
        XcodeMessageGroup(title: "Names and spelling", messages: [
            .init(id: "scope",
                  message: "Cannot find 'counter' in scope",
                  meaning: "Xcode doesn't know this name at this place. Most often it's a typo. It can also be a property of another view, or something from a framework that you didn't import.",
                  fix: "Compare the spelling, including capital letters. If the value belongs to another view, pass it in. If it's a type of Apple's, add the import, such as import SwiftUI.",
                  before: """
                  @State private var count = 0

                  var body: some View {
                      Text("\\(counter)")
                  }
                  """,
                  after: """
                  @State private var count = 0

                  var body: some View {
                      Text("\\(count)")
                  }
                  """),
            .init(id: "member",
                  message: "Value of type 'Text' has no member 'fontsize'",
                  meaning: "There's nothing with this name on this type. Maybe it's spelled differently, or it exists on another type.",
                  fix: "Type the dot and the first letters, and pick from the list that Xcode offers. If you found the code somewhere, it may be made up or need a newer iOS.",
                  before: """
                  Text("Hello")
                      .fontsize(20)
                  """,
                  after: """
                  Text("Hello")
                      .font(.title)
                  """),
            .init(id: "argument",
                  message: "Missing argument for parameter 'rating' in call",
                  meaning: "What you're making needs a value that you didn't give it. This often appears in a preview, after you've added a property to a view.",
                  fix: "Add the value. If there's one that's right most of the time, give the property a default, such as var rating = 3.",
                  before: """
                  struct CoffeeRow: View {
                      let name: String
                      let rating: Int

                      var body: some View {
                          Text("\\(name): \\(rating)")
                      }
                  }

                  #Preview {
                      CoffeeRow(name: "Latte")
                  }
                  """,
                  after: """
                  struct CoffeeRow: View {
                      let name: String
                      let rating: Int

                      var body: some View {
                          Text("\\(name): \\(rating)")
                      }
                  }

                  #Preview {
                      CoffeeRow(name: "Latte", rating: 4)
                  }
                  """),
            .init(id: "brace",
                  message: "Expected '}' in struct",
                  meaning: "A bracket is opened and never closed. Xcode only notices at the end of the file, so the line it marks is rarely the one that's wrong.",
                  fix: "Select everything and press Control-I, which indents the code again. The place where the indentation starts to look wrong is where the bracket is missing.",
                  before: """
                  struct ContentView: View {
                      var body: some View {
                          VStack {
                              Text("Hello")
                      }
                  }
                  """,
                  after: """
                  struct ContentView: View {
                      var body: some View {
                          VStack {
                              Text("Hello")
                          }
                      }
                  }
                  """)
        ]),
        XcodeMessageGroup(title: "Types that don't fit", messages: [
            .init(id: "optional",
                  message: "Value of optional type 'String?' must be unwrapped to a value of type 'String'",
                  meaning: "The value may be missing, and the place where you use it needs one for certain.",
                  fix: "Decide what should happen without a value: ?? gives a replacement, and if let skips that part. Xcode also offers to add a !, but then the app crashes when the value is missing.",
                  before: """
                  let nickname: String?

                  var body: some View {
                      Text(nickname)
                  }
                  """,
                  after: """
                  let nickname: String?

                  var body: some View {
                      Text(nickname ?? "No nickname")
                  }
                  """),
            .init(id: "number",
                  message: "Binary operator '*' cannot be applied to operands of type 'Double' and 'Int'",
                  meaning: "Swift doesn't mix kinds of numbers by itself. Here, one is a Double, which can have decimals, and the other is an Int, which can't.",
                  fix: "Convert one of them. Usually that's the Int, because a Double turned into an Int loses its decimals.",
                  before: """
                  let guests = 3
                  let price = 4.5
                  let total = price * guests
                  """,
                  after: """
                  let guests = 3
                  let price = 4.5
                  let total = price * Double(guests)
                  """),
            .init(id: "initializer",
                  message: "No exact matches in call to initializer",
                  meaning: "There are several ways to make this, and none of them takes what you gave it. Text, for example, takes text and not a number.",
                  fix: "Look at the types of what you pass in. To show a number, put it in a piece of text with \\( and ).",
                  before: """
                  let rating = 4

                  var body: some View {
                      Text(rating)
                  }
                  """,
                  after: """
                  let rating = 4

                  var body: some View {
                      Text("\\(rating)")
                  }
                  """),
            .init(id: "binding",
                  message: "Cannot convert value of type 'String' to expected argument type 'Binding<String>'",
                  meaning: "The control wants to change your value, and you only gave it a copy to read.",
                  fix: "Put a dollar sign in front: $name is the connection to the value, and name is only the value.",
                  before: """
                  @State private var name = ""

                  var body: some View {
                      TextField("Name", text: name)
                  }
                  """,
                  after: """
                  @State private var name = ""

                  var body: some View {
                      TextField("Name", text: $name)
                  }
                  """)
        ]),
        XcodeMessageGroup(title: "Changing a value", messages: [
            .init(id: "immutable",
                  message: "Left side of mutating operator isn't mutable: 'self' is immutable",
                  meaning: "A view is a struct, and it can't change its own properties while it's on screen. 'self' is the view.",
                  fix: "Mark the property with @State. Then SwiftUI keeps the value, and updates the screen when it changes.",
                  before: """
                  var count = 0

                  var body: some View {
                      Button("Add") { count += 1 }
                  }
                  """,
                  after: """
                  @State private var count = 0

                  var body: some View {
                      Button("Add") { count += 1 }
                  }
                  """),
            .init(id: "constant",
                  message: "Cannot assign to property: 'coffee' is a 'let' constant",
                  meaning: "Something made with let never changes. For a struct, that includes everything inside it.",
                  fix: "Use var instead of let, if it's really meant to change. In a ForEach, the coffee you get is a let too: change the one in your array.",
                  before: """
                  let coffee = Coffee(name: "Latte")
                  coffee.name = "Flat white"
                  """,
                  after: """
                  var coffee = Coffee(name: "Latte")
                  coffee.name = "Flat white"
                  """)
        ]),
        XcodeMessageGroup(title: "In the body of a view", messages: [
            .init(id: "void",
                  message: "Type '()' cannot conform to 'View'",
                  meaning: "() is Swift's way to write “nothing”. One of the lines in body does something, such as adding 1, instead of being a view.",
                  fix: "Move the line to where something happens: a button's action, or .onAppear. To look at a value, use let _ = print(count).",
                  before: """
                  @State private var count = 0

                  var body: some View {
                      count += 1
                      Text("\\(count)")
                  }
                  """,
                  after: """
                  @State private var count = 0

                  var body: some View {
                      Text("\\(count)")
                          .onAppear { count += 1 }
                  }
                  """),
            .init(id: "loop",
                  message: "Closure containing control flow statement cannot be used with result builder 'ViewBuilder'",
                  meaning: "Between the brackets of a stack you list views. if and switch work there, but a for loop doesn't.",
                  fix: "Use ForEach, which is a view and makes one view for each item.",
                  before: """
                  VStack {
                      for name in names {
                          Text(name)
                      }
                  }
                  """,
                  after: """
                  VStack {
                      ForEach(names, id: \\.self) { name in
                          Text(name)
                      }
                  }
                  """)
        ]),
        XcodeMessageGroup(title: "Something is missing", messages: [
            .init(id: "identifiable",
                  message: "Referencing initializer 'init(_:content:)' on 'ForEach' requires that 'Coffee' conform to 'Identifiable'",
                  meaning: "ForEach has to tell your items apart, and it doesn't know how. Only the end of the message matters here.",
                  fix: "Add Identifiable to your type, and give it an id.",
                  before: """
                  struct Coffee {
                      var name: String
                  }
                  """,
                  after: """
                  struct Coffee: Identifiable {
                      let id = UUID()
                      var name: String
                  }
                  """),
            .init(id: "codable",
                  message: "Type 'Coffee' does not conform to protocol 'Decodable'",
                  meaning: "You promised that a coffee can be saved and loaded, but one of its properties has a type that can't.",
                  fix: "Find the property with a type of your own, and add Codable to that type as well.",
                  before: """
                  enum Brew { case espresso, filter }

                  struct Coffee: Codable {
                      var name: String
                      var brew: Brew
                  }
                  """,
                  after: """
                  enum Brew: String, Codable { case espresso, filter }

                  struct Coffee: Codable {
                      var name: String
                      var brew: Brew
                  }
                  """),
            .init(id: "class",
                  message: "Class 'Store' has no initializers",
                  meaning: "A new store wouldn't have a value for one of its properties. Structs ask for it by themselves, but classes don't.",
                  fix: "Give each property a value to start with, or write an init that sets them.",
                  before: """
                  @Observable class Store {
                      var coffees: [String]
                  }
                  """,
                  after: """
                  @Observable class Store {
                      var coffees: [String] = []
                  }
                  """),
            .init(id: "switch",
                  message: "Switch must be exhaustive",
                  meaning: "There's a case that you didn't write down. It often appears when you add a case to an enum, and then it's a helpful list of places to update.",
                  fix: "Add the missing case. Avoid default: with it, Swift can't remind you the next time.",
                  before: """
                  switch size {
                  case .small: 3.0
                  case .medium: 4.0
                  }
                  """,
                  after: """
                  switch size {
                  case .small: 3.0
                  case .medium: 4.0
                  case .large: 5.0
                  }
                  """),
            .init(id: "try",
                  message: "Call can throw, but it is not marked with 'try' and the error is not handled",
                  meaning: "This can fail, and you haven't said what should happen then.",
                  fix: "Write try in front, and put it in do and catch. The chapter “When something fails” shows the other ways.",
                  before: """
                  let data = Data(contentsOf: file)
                  """,
                  after: """
                  do {
                      let data = try Data(contentsOf: file)
                      print(data.count)
                  } catch {
                      print(error)
                  }
                  """),
            .init(id: "async",
                  message: "Cannot pass function of type '() async -> Void' to parameter expecting synchronous function type",
                  meaning: "There's an await in a place that can't wait, most often the action of a button.",
                  fix: "Put the work in a Task.",
                  before: """
                  Button("Load") {
                      drinks = await loadDrinks()
                  }
                  """,
                  after: """
                  Button("Load") {
                      Task { drinks = await loadDrinks() }
                  }
                  """)
        ]),
        XcodeMessageGroup(title: "When the app crashes", messages: [
            .init(id: "index",
                  message: "Fatal error: Index out of range",
                  meaning: "The code asked an array for a position that it doesn't have. Counting starts at 0, so the last of three items is number 2.",
                  fix: "Ask for the first or last item by name, which gives you an optional. To go through all of them, use for or ForEach on the array itself, without numbers.",
                  before: """
                  let drinks = ["Latte", "Espresso", "Green tea"]
                  print(drinks[3])
                  """,
                  after: """
                  let drinks = ["Latte", "Espresso", "Green tea"]
                  print(drinks.last ?? "No drinks")
                  """),
            .init(id: "nil",
                  message: "Fatal error: Unexpectedly found nil while unwrapping an Optional value",
                  meaning: "There's a ! after an optional, and the value was missing.",
                  fix: "Replace the ! with ?? or if let. Xcode stops at the line that did it.",
                  before: """
                  let price = Double("4,50")
                  print(price!)
                  """,
                  after: """
                  let price = Double("4,50")
                  print(price ?? 0)
                  """),
            .init(id: "environment",
                  message: "Fatal error: No Observable object of type Store found.",
                  meaning: "A view takes a store from the environment, and no view above it has put one there. The message goes on with a hint about that. Previews are often the reason, because they show a view on its own.",
                  fix: "Add .environment(Store()) to the preview, or to the first view of your app.",
                  before: """
                  #Preview {
                      CoffeeList()
                  }
                  """,
                  after: """
                  #Preview {
                      CoffeeList()
                          .environment(Store())
                  }
                  """)
        ]),
        XcodeMessageGroup(title: "On your own iPhone", messages: [
            .init(id: "signing",
                  message: "Signing for \"CoffeeLog\" requires a development team.",
                  meaning: "An iPhone only runs apps if it knows who made them. Your project doesn't say who you are yet. The Simulator doesn't ask for this.",
                  fix: "Add your Apple Account in Xcode's settings. Then select the project at the top of the file list, open Signing & Capabilities, and choose your team. A free account is enough to try your app on your own iPhone.")
        ])
    ]
}
