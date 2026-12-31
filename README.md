# TapLab (beta)

> [!WARNING]
> **TapLab is a work in progress.** This is an early beta (version 0.2). Lessons, screens and code can change at any time, and some things may be unfinished or broken. It isn't on the App Store or TestFlight, so for now you build it yourself with Xcode. See [Testing status](#testing-status) for what has and hasn't been checked.

An iPhone and iPad app that teaches iOS components by letting you use them. Start with how iOS works, tap a real screen apart to see what it's made of, change live components and watch their SwiftUI code follow along, then test yourself on which component fits which job.

Built with SwiftUI. There are no accounts, no analytics and no third-party packages, and progress stays on the device.

| Basics | Explore | Inspector | Components | Lesson | Practice |
| :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="docs/images/basics.png" width="150" alt="The Basics chapters, with one switch turned on for each of the three finished"> | <img src="docs/images/explore.png" width="150" alt="A café order screen with every component outlined"> | <img src="docs/images/inspector.png" width="150" alt="A panel explaining why the title uses a Text view, with its code"> | <img src="docs/images/components.png" width="150" alt="The lessons as cards with a drawing of each component, and a suggested lesson at the top"> | <img src="docs/images/lesson.png" width="150" alt="The Button lesson showing a live button with a Reset button, its settings and its code"> | <img src="docs/images/practice.png" width="150" alt="The Practice screen with a topic to choose, one missed question to review and the last result"> |

## Contents

- [What's in the app](#whats-in-the-app)
- [Requirements](#requirements)
- [Run it in the simulator](#run-it-in-the-simulator)
- [Run it on your iPhone](#run-it-on-your-iphone)
- [How the code is organized](#how-the-code-is-organized)
- [Design](#design)
- [Add a component](#add-a-component)
- [Run the tests](#run-the-tests)
- [Testing status](#testing-status)
- [Troubleshooting](#troubleshooting)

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

Open Settings from the gear on any tab. You can choose a light or dark appearance, pick an **app icon**, wrap long lines of code, or start over with **Reset Progress**, which keeps your saved lessons.

There are nine icons. Eight picture a component, and the ninth is the original one. The eight also have dark and tinted versions for the Home Screen.

<img src="docs/images/app-icons.png" width="200" alt="The App icon page with nine icons to choose from">

## Requirements

- A Mac with Xcode 16 or later
- iOS 17 or later on the simulator or device

## Run it in the simulator

1. Clone this repository and open `TapLab.xcodeproj`.
2. Choose an iPhone or iPad simulator.
3. Press Run (⌘R).

Or build from the command line, using the name of a simulator you have installed:

```sh
xcodebuild -project TapLab.xcodeproj -scheme TapLab \
  -destination 'platform=iOS Simulator,name=iPhone 17' build
```

## Run it on your iPhone

1. Sign in with your Apple Account in Xcode's settings. A free account works.
2. Select the **TapLab** target, open **Signing & Capabilities** and choose your team.
3. Change the bundle identifier from `com.example.TapLab` to something unique.
4. Connect your iPhone, unlock it and tap **Trust** if asked.
5. Turn on **Settings → Privacy & Security → Developer Mode** on the iPhone, which restarts it.
6. Choose your iPhone in Xcode and press Run (⌘R).

With a free account, the app stops opening after 7 days. Run it from Xcode again to renew it.

## How the code is organized

```
TapLab/
├── TapLabApp.swift          App entry point; creates the shared ProgressStore
├── Models/
│   ├── AppIcon.swift            The icons people can choose
│   ├── BasicsChapter.swift      The 9 Basics chapters and their text
│   ├── Glossary.swift           The terms on the iOS lingo page
│   ├── Lesson.swift             ComponentID, LessonCategory, Lesson and Question
│   ├── LessonLibrary.swift      The text of all 20 lessons
│   ├── PracticeQuestions.swift  The 60 questions that only Practice asks
│   ├── ProgressStore.swift      Progress, saved to UserDefaults
│   └── QuizRound.swift          One round of practice questions
├── Views/                   Tabs, catalog, lesson page, practice, settings, app icon, question card, code block, web page
├── Design/
│   ├── Theme.swift          Title font, cards, backgrounds and progress dots
│   ├── Pigment.swift        The colors of each lesson group
│   └── Specimen.swift       The drawing of each component
├── Basics/
│   ├── BasicsView.swift     The chapter list and chapter page
│   ├── ChapterFigure.swift  The interactive figure in each chapter
│   └── GlossaryView.swift   The iOS lingo page
├── Demos/
│   ├── DemoView.swift       Picks the demo for a component; holds DemoScaffold
│   └── *Demos.swift         The live demos, grouped like the lessons
├── Explore/
│   ├── ExploreView.swift    Inspect and Use modes, and the inspector panel
│   ├── CafeView.swift       The café screen
│   ├── CafePart.swift       The 12 inspectable parts, with reasons and code
│   └── Inspectable.swift    The .inspectable(_:) modifier
└── Assets.xcassets          App icons and colors
Tools/
└── render-art.sh            Exports the app icons from the drawings
Tests/                       Tests of everything in Models
Package.swift                Lets the tests run without a simulator; the app doesn't use it
.github/workflows/ci.yml     Runs the tests and builds the app on GitHub
```

A few things worth knowing:

- **Demos report progress through a closure.** Each demo calls `complete(index)`, and the lesson page records it. Demos don't know about `ProgressStore`.
- **`DemoScaffold` is the shared frame.** It lays out the demo, its state line, its settings and its code.
- **Inspect mode travels through the environment.** `.inspectable(.somePart)` outlines a view and makes it tappable in Inspect mode, and leaves it alone in Use mode.
- **Progress is one JSON value** in UserDefaults, stored under `progress.v1`. It includes the current practice round. Settings and the last open tab have their own keys.

## Design

![All 20 component drawings on one sheet, in five colors](docs/design/specimens.png)

Every component has a flat drawing of itself with one orange dot, the point of contact. Each lesson group has its own color. In the app, orange marks what comes next. Buttons, pickers and other controls keep their standard look, because they're what the app teaches. The thinking behind it is in [Point of Contact](docs/design/point-of-contact.md).

The app icons are exported from the same drawings. After changing a drawing or a color, run:

```sh
Tools/render-art.sh
```

To offer another icon, add a case to `AppIcon` that matches a `ComponentID`, then run the script. Xcode includes the new icon automatically.

## Add a component

1. Add a case to `ComponentID` in `Models/Lesson.swift`.
2. Write its lesson in `Models/LessonLibrary.swift`, and more questions about it in `Models/PracticeQuestions.swift`.
3. Build its demo with `DemoScaffold` and add it to `Demos/DemoView.swift`.
4. Draw it in `Design/Specimen.swift`, with one point of contact.

The compiler reports an error until steps 2 to 4 are done. Call `complete(index)` in the demo when someone finishes the challenge at that index in `Lesson.challenges`. New files in the `TapLab` folder are added to the project automatically.

Then run the tests. They catch mistakes the compiler can't, such as two questions with the same number.

## Run the tests

```sh
swift test
```

This takes a few seconds and doesn't need a simulator. The tests call the code in `TapLab/Models` directly: lesson progress, practice rounds, progress saved by older versions, search, and the content of every lesson and question. Keep that folder free of SwiftUI and UIKit, so it still runs on a Mac.

GitHub runs the same tests and builds the app for every pull request and every change to `master`.

## Testing status

The app was built with Xcode 27.3 and checked on simulators running iOS 27.3. Version 0.1 was checked in full on an iPhone 17: the Basics chapters, all 20 demos and their challenges, Explore, Practice, search, and saving and resetting progress. Version 0.2 checks covered what changed: saved lessons, filters, lesson order, resetting demos, Practice and Settings.

The new design and the icon picker were checked on an iPhone 17 in light mode, dark mode and an accessibility text size, and on an iPad (A16) in light mode. That covered every tab, a few lessons, a Basics chapter, the inspector, a round of Practice and changing the icon. It didn't cover all 20 lessons again.

The latest conveniences were checked on both devices in light mode: reopening on the last tab, continuing a round after closing the app, Settings from every tab, wrapped code, reading Apple's documentation in the app, and the buttons that clear a filter.

The 60 extra practice questions were checked without a simulator: the app builds, and a script confirmed that every question is complete and that progress saved by the previous version still loads. They haven't been seen on a device yet.

Not checked yet: a physical iPhone or iPad (including the vibration after an answer), landscape, the dark and tinted Home Screen icons, and iOS 17, the oldest supported version. The automated tests don't cover the screens, so whether using a demo completes its challenges still has to be checked by hand.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| "No Accounts" or "No profiles for 'com.example.TapLab' were found" | Sign in to Xcode, choose your team and use a unique bundle identifier. |
| Your iPhone is listed as unavailable | Unlock it, reconnect the cable, tap Trust and check that Developer Mode is on. |
| The app no longer opens on your iPhone | A build from a free account lasts 7 days. Run it from Xcode again. |
