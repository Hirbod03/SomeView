# SomeView

[![License: MIT](https://img.shields.io/badge/license-MIT-00656F)](LICENSE)
![Platform: iOS 17 or later](https://img.shields.io/badge/iOS-17%2B-2A49D0)
![Status: beta](https://img.shields.io/badge/status-beta-FF6A13)

An iPhone and iPad app that teaches iOS components by letting you use them. Follow a path from how iOS works to an app with many screens: tap a real screen apart to see what it's made of, change live components and watch their SwiftUI code follow along, then build apps of your own in Xcode with SomeView beside your Mac.

Built with SwiftUI, and named after `some View`, the type in the `var body: some View` line of every SwiftUI screen. There are no accounts, no analytics and no third-party packages, and progress stays on the device unless you back it up yourself.

> [!NOTE]
> SomeView is in beta, so lessons, screens and code can still change. It isn't on the App Store or TestFlight. For now, you build it yourself with Xcode.

| Learn | The café | Inspector | Lesson | Practice | Library |
| :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="docs/images/learn.png" width="150" alt="The Learn tab: the next step with a Continue button, and below it the stages of the path"> | <img src="docs/images/cafe.png" width="150" alt="A café order screen with every component outlined"> | <img src="docs/images/inspector.png" width="150" alt="A panel explaining why the title uses a Text view, with its code"> | <img src="docs/images/lesson.png" width="150" alt="The Stacks lesson: a picture to match, three live blocks, their code with the changed line marked, and the settings"> | <img src="docs/images/practice.png" width="150" alt="The Practice screen: four questions to review, two missed and two that are due again, and below them a topic to choose"> | <img src="docs/images/library.png" width="150" alt="The Library: chapters, the café, builds, Xcode's messages and iOS lingo at the top, then the lessons as cards with a drawing of each component"> |

## Contents

- [What's in the app](#whats-in-the-app)
- [Get started](#get-started)
- [Design](#design)
- [Project status](#project-status)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

## What's in the app

### Learn

A path in seven stages, for people who can already program but are new to iOS. The card at the top always offers the first step you haven't finished. Nothing is locked, so you can also open any step you like.

| Stage | Read | Play with | Ends with |
| --- | --- | --- | --- |
| 1. How iOS works | Where your app lives; Swift, SwiftUI and other names; Screens are made of views; From a tap to pixels | | Taking the café apart |
| 2. Describe a screen | Describe, don't command; How views get their size; Shaping views with modifiers; Anatomy of an app | Text, SF Symbols, Image, Stacks, Button | Building a profile card |
| 3. Make it respond | State drives the screen; How components talk; Structs and enums; Optionals; Finding a mistake | Toggle, TextField, Picker, Stepper, Slider | Starting a coffee log |
| 4. Many screens | Lists from your data; Forms; Who owns this? | List, NavigationStack, Sheet, Alerts & dialogs, TabView | Finishing the coffee log |
| 5. Keep the data | When something fails; Saving data | | Saving the coffee log |
| 6. Use the internet | Work that takes time; Data from the internet | | Building a rain forecast |
| 7. Finish it | An app for everyone; Movement with a purpose; From your Mac to an iPhone | | Adding photos to the coffee log |

The other eight lessons are optional, under **Also useful**.

The 23 chapters are short. Each has something to try, a key point to remember and a question.

### The café

A small, working café order screen with two modes:

- **Inspect** outlines 12 parts of the screen. Tap one to see which component it is, why it was chosen and the code behind it. From there you can open its full lesson.
- **Use** turns the outlines off so the screen behaves normally. You can search, choose a drink and place a pretend order.

### Builds

Six builds to make yourself in Xcode, with your iPhone beside your Mac as the guide:

1. **A profile card**, used for two people
2. **The start of a coffee log**: a plan on paper, then the first screen
3. **The finished coffee log**, with a list, details, search, and adding, editing and deleting. It forgets everything when it closes
4. **The coffee log that remembers**: it saves to a file, says so when that fails, and still opens old files after you change what a coffee is
5. **Rain check**, which loads the chance of rain from a free weather service, and copes with slow answers and lost connections. Only your own app uses the internet. The example in SomeView has made-up weather
6. **The coffee log with photos**: it makes each photo smaller, saves it in a file of its own, and deletes the file when nobody needs it anymore

Each page has the finished app to try. A step says what to make, and not how. If you're stuck there are hints that open one at a time, and then the complete files. You check off each step yourself, and the screen stays on while you work.

### Lessons

There are 23 lessons in five groups:

| Group | Lessons |
| --- | --- |
| Actions | Button, Menu, Gestures |
| Input | Toggle, Slider, Stepper, Picker, DatePicker, TextField, ColorPicker |
| Display | Text, SF Symbols, Image, ProgressView |
| Layout | Stacks, ScrollView, LazyVGrid, List |
| Getting around | NavigationStack, TabView, Search, Sheet, Alerts & dialogs |

Each lesson has:

- a **live demo** with settings to change, a line showing its current state and a **Reset** button
- **SwiftUI code** next to the demo. It updates as you change things, and marks the lines that changed
- a **complete file** to read, copy or send to your Mac with AirDrop, ready to run in Xcode
- **challenges** that tick themselves off as you complete them. Some ask you to match a picture, or to predict what happens first
- the **key idea**, when to use the component and when to avoid it
- a **question** to check you understood, which you can retry
- **Apple's documentation**, which opens inside the app
- a button to the **next step**

A lesson is mastered once its challenges are done and its question, or another one about it in Practice, is answered correctly.

### Library

Everything in one place, to look up in any order: the lessons by group, the chapters, the café, the builds, **Xcode's messages**, which explains what 22 common ones mean and how to fix them, and **iOS lingo**, a list of common terms such as UIKit, HIG and TestFlight. One search covers it all and understands everyday names, so "dropdown" finds Menu and Picker.

To keep a lesson handy, tap the bookmark on its page, or touch and hold it in the list. The filter button shows only saved, mastered or not yet mastered lessons. If a filter leaves nothing to show, a button takes you back to all lessons.

### Practice

Practice has 162 questions: the one from each chapter and lesson, and more that only come up here, one for each chapter and four or five for each lesson. One of each lesson's questions shows a few lines of SwiftUI and asks what the code does or what's wrong with it. The topic **Reading code** has all 23 of them. Choose a topic, or everything, and how many questions to answer. You get an explanation after each answer, and the results link to the chapters and lessons you missed. A correct answer to any of a lesson's questions counts toward mastering it, and one to the question on a chapter's page finishes the chapter.

Questions you get wrong, here or on the page of a chapter or lesson, are kept for review until you answer them correctly. Questions you get right come back too: after a day, then after 3, 7, 14, 30 and 60 days. Get one wrong and it starts over.

If you close the app in the middle of a round, you continue where you stopped. **End round** asks before it throws away your answers, and your choice of topic and length is remembered.

### Settings

Open Settings from the gear on any tab. You can choose a light or dark appearance, a **color scheme** and an **app icon**, wrap long lines of code, or start over with **Reset Progress**, which keeps your saved lessons.

**Remind me to review** sends one notification on the day that questions come back, at a time you choose. It's off until you turn it on, and you don't get another one before you've opened the app again. It's made on your iPhone, without a server.

**Back up progress** makes a file that you can save or send to another device. **Restore from a backup** adds what's in it to your progress, and never removes any. Settings aren't part of a backup.

There are five color schemes. Choosing one changes the whole app at once, and each works in light and dark mode. Standard controls keep their standard look, so switches stay green.

| Scheme | Main color | Dot |
| --- | --- | --- |
| Iris (default) | Violet | Coral |
| Fern | Green | Pink |
| Carbon | Gray | Orange, the only bright color |
| Berry | Wine red | Orange |
| Enamel | Teal, the app's original look | Orange |

There are nine icons. Eight picture a component in the colors of the scheme you're using, and the ninth is the original one. That makes 41 across all schemes. The eight also have dark and tinted versions for the Home Screen.

Choosing a scheme doesn't change the icon on your Home Screen. A button on the **Color scheme** page matches the icon to the scheme.

<img src="docs/images/color-schemes.png" width="200" alt="The Color scheme page with five schemes to choose from"> <img src="docs/images/app-icons.png" width="200" alt="The App icon page with nine icons to choose from">

## Get started

You need a Mac with Xcode 16 or later. SomeView runs on iOS 17 or later.

### In the simulator

1. Clone this repository and open `SomeView.xcodeproj`.
2. Choose an iPhone or iPad simulator.
3. Press Run (⌘R).

Or build from the command line, using the name of a simulator you have installed:

```sh
xcodebuild -project SomeView.xcodeproj -scheme SomeView \
  -destination 'platform=iOS Simulator,name=iPhone 17' build
```

### On your iPhone

1. Sign in with your Apple Account in Xcode's settings. A free account works.
2. Select the **SomeView** target, open **Signing & Capabilities** and choose your team.
3. Change the bundle identifier from `com.example.TapLab` to something unique.
4. Connect your iPhone, unlock it and tap **Trust** if asked.
5. Turn on **Settings → Privacy & Security → Developer Mode** on the iPhone, which restarts it.
6. Choose your iPhone in Xcode and press Run (⌘R).
7. If iOS says the developer isn't trusted, trust your account in **Settings → General → VPN & Device Management** and open the app again.

If you plan to contribute, [keep your signing settings in a local file](CONTRIBUTING.md#build-for-your-own-device) instead of steps 2 and 3, so they stay out of your commits.

## Design

![All 23 component drawings on one sheet, with one color for each lesson group](docs/design/specimens.png)

Every component has a flat drawing of itself with one bright dot, the point of contact. The color scheme sets the color of the dot and gives each lesson group its own color. Buttons, pickers and other controls keep their standard look, because they're what the app teaches. The [design guide](docs/design/point-of-contact.md) has the details.

## Project status

The current version is 0.5. The [changelog](CHANGELOG.md) lists what's new.

SomeView has mostly been tested in the simulator on iOS 27. It has had little or no testing on physical devices and on iOS 17, the oldest supported version. If something looks wrong there, please [open an issue](https://github.com/Hirbod03/SomeView/issues/new/choose).

## Troubleshooting

| Problem | Fix |
| --- | --- |
| "No Accounts" or "No profiles for 'com.example.TapLab' were found" | Sign in to Xcode, choose your team and use a unique bundle identifier. |
| Your iPhone is listed as unavailable | Unlock it, reconnect the cable, tap Trust and check that Developer Mode is on. |
| The app no longer opens on your iPhone | A build from a free account lasts 7 days. Run it from Xcode again, without deleting the app, and your progress is still there. |

## Contributing

Bug reports, lesson fixes, new questions and code are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains how the code is organized, how to add a component or a color scheme and what to check before a pull request. Please follow the [code of conduct](CODE_OF_CONDUCT.md), and report security problems [privately](SECURITY.md).

## License

SomeView is available under the [MIT License](LICENSE).
