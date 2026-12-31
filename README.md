# Some View

[![License: MIT](https://img.shields.io/badge/license-MIT-00656F)](LICENSE)
![Platform: iOS 17 or later](https://img.shields.io/badge/iOS-17%2B-2A49D0)
![Status: beta](https://img.shields.io/badge/status-beta-FF6A13)

An iPhone and iPad app that teaches iOS components by letting you use them. Start with how iOS works, tap a real screen apart to see what it's made of, change live components and watch their SwiftUI code follow along, then test yourself on which component fits which job.

Built with SwiftUI, and named after `some View`, the type in the `var body: some View` line of every SwiftUI screen. There are no accounts, no analytics and no third-party packages, and progress stays on the device.

> [!NOTE]
> Some View is in beta, so lessons, screens and code can still change. It isn't on the App Store or TestFlight. For now, you build it yourself with Xcode.

| Basics | Explore | Inspector | Components | Lesson | Practice |
| :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="docs/images/basics.png" width="150" alt="The Basics chapters, with one switch turned on for each of the three finished"> | <img src="docs/images/explore.png" width="150" alt="A café order screen with every component outlined"> | <img src="docs/images/inspector.png" width="150" alt="A panel explaining why the title uses a Text view, with its code"> | <img src="docs/images/components.png" width="150" alt="The lessons as cards with a drawing of each component, and a suggested lesson at the top"> | <img src="docs/images/lesson.png" width="150" alt="The Button lesson showing a live button with a Reset button, its settings and its code"> | <img src="docs/images/practice.png" width="150" alt="The Practice screen with a topic to choose, one missed question to review and the last result"> |

## Contents

- [What's in the app](#whats-in-the-app)
- [Get started](#get-started)
- [Design](#design)
- [Project status](#project-status)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

## What's in the app

### Basics

Nine short chapters on how iOS works, for people who can already program. Each has something to try, a key point to remember and a question.

| Part | Chapters |
| --- | --- |
| The big picture | Where your app lives; Swift, SwiftUI and other names; Screens are made of views; From a tap to pixels |
| Into code | Describe, don't command; State drives the screen; How components talk; How views get their size; Shaping views with modifiers |

There is also **iOS lingo**, a searchable list of common terms such as UIKit, HIG and TestFlight.

### Explore

A small, working café order screen with two modes:

- **Inspect** outlines 12 parts of the screen. Tap one to see which component it is, why it was chosen and the code behind it. From there you can open its full lesson.
- **Use** turns the outlines off so the screen behaves normally. You can search, choose a drink and place a pretend order.

### Components

There are 20 lessons in five groups:

| Group | Lessons |
| --- | --- |
| Actions | Button, Menu, Gestures |
| Input | Toggle, Slider, Stepper, Picker, DatePicker, TextField, ColorPicker |
| Display | Text, Image & SF Symbols, ProgressView |
| Layout | Stacks, LazyVGrid, List |
| Getting around | NavigationStack, TabView, Sheet, Alerts & dialogs |

Each lesson has:

- a **live demo** with settings to change, a line showing its current state and a **Reset** button
- **SwiftUI code** that updates with the demo, with a Copy button
- **challenges** that tick themselves off as you complete them
- the **key idea**, when to use the component and when to avoid it
- a **question** to check you understood, which you can retry
- **Apple's documentation**, which opens inside the app
- a button to the **next lesson**

A lesson is mastered once its challenges are done and its question, or another one about it in Practice, is answered correctly. Search understands everyday names, so "dropdown" finds Menu and Picker.

The top of the list suggests a lesson to start or continue. To keep a lesson handy, tap the bookmark on its page, or touch and hold it in the list. The filter button shows only saved, mastered or not yet mastered lessons. If a filter leaves nothing to show, a button takes you back to all lessons.

### Practice

Practice has 80 questions: the one from each lesson, and three more per lesson that only come up here. Choose a topic, or everything, and how many questions to answer. You get an explanation after each answer, and the results link to the lessons you missed. A correct answer to any of a lesson's questions counts toward mastering it.

Questions you get wrong are kept for review until you answer them correctly.

If you close the app in the middle of a round, you continue where you stopped. **End round** asks before it throws away your answers, and your choice of topic and length is remembered.

### Settings

Open Settings from the gear on any tab. You can choose a light or dark appearance, a **color scheme** and an **app icon**, wrap long lines of code, or start over with **Reset Progress**, which keeps your saved lessons.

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

You need a Mac with Xcode 16 or later. Some View runs on iOS 17 or later.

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

If you plan to contribute, [keep your signing settings in a local file](CONTRIBUTING.md#build-for-your-own-device) instead of steps 2 and 3, so they stay out of your commits.

## Design

![All 20 component drawings on one sheet, with one color for each lesson group](docs/design/specimens.png)

Every component has a flat drawing of itself with one bright dot, the point of contact. The color scheme sets the color of the dot and gives each lesson group its own color. Buttons, pickers and other controls keep their standard look, because they're what the app teaches. The [design guide](docs/design/point-of-contact.md) has the details.

## Project status

The current version is 0.3. The [changelog](CHANGELOG.md) lists what's new.

Some View has mostly been tested in the simulator on iOS 27. It has had little or no testing on physical devices, in landscape and on iOS 17, the oldest supported version. If something looks wrong there, please [open an issue](https://github.com/Hirbod03/SomeView/issues/new/choose).

## Troubleshooting

| Problem | Fix |
| --- | --- |
| "No Accounts" or "No profiles for 'com.example.TapLab' were found" | Sign in to Xcode, choose your team and use a unique bundle identifier. |
| Your iPhone is listed as unavailable | Unlock it, reconnect the cable, tap Trust and check that Developer Mode is on. |
| The app no longer opens on your iPhone | A build from a free account lasts 7 days. Run it from Xcode again. |

## Contributing

Bug reports, lesson fixes, new questions and code are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains how the code is organized, how to add a component or a color scheme and what to check before a pull request. Please follow the [code of conduct](CODE_OF_CONDUCT.md), and report security problems [privately](SECURITY.md).

## License

Some View is available under the [MIT License](LICENSE).
