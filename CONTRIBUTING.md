# Contributing to SomeView

Thanks for helping. Fixes to lessons, new practice questions, bug reports and code are all welcome. By taking part you agree to the [code of conduct](CODE_OF_CONDUCT.md).

## Before you start

- **Found a bug or a mistake in a lesson?** [Open an issue](https://github.com/Hirbod03/SomeView/issues/new/choose).
- **Want to add a component or change how something works?** Open an issue first, so we can agree on it before you spend time on it.
- **Small fix?** Go straight to a pull request.
- **Security problem?** Report it [privately](SECURITY.md).

## Set up

You need a Mac with Xcode 16 or later. Fork and clone the repository, open `SomeView.xcodeproj` and run it in a simulator. There are no packages to install.

### Build for your own device

Create `Config/Local.xcconfig` with your own values:

```
DEVELOPMENT_TEAM = YOUR_TEAM_ID
PRODUCT_BUNDLE_IDENTIFIER = com.yourname.SomeView
```

Git ignores this file, so your team ID stays out of your commits. If you choose a team under **Signing & Capabilities** instead, Xcode writes it into the project file. Undo that change before you commit.

Your team ID is the `OU` value this prints, once Xcode has created a development certificate for you:

```sh
security find-certificate -c "Apple Development" -p | openssl x509 -noout -subject
```

## How the code is organized

```
SomeView/
├── SomeViewApp.swift App entry point; creates the shared ProgressStore
├── Models/           The path, lessons, chapters, builds, questions, icons and saved progress
├── Learn/            The Learn tab, and the page that shows any step of the path
├── Views/            Tabs, Library, lesson page, practice and settings
├── Design/           Theme, color schemes and the drawing of each component
├── Basics/           The chapters, their figures and the iOS lingo page
├── Builds/           The page that guides a build, and each finished app
├── Demos/            The live demo of each component
├── Cafe/             The café screen and its inspector
└── Assets.xcassets   App icons and colors
Samples/              The complete files that learners can use in Xcode
Snippets/             The code of practice questions and chapters, in files that compile
Mistakes/             The code for each of Xcode's messages, with and without the mistake
Config/               Signing settings
Tools/                Exports the app icons, and compiles the samples and snippets
Tests/                Tests of everything in Models
Package.swift         Lets the tests run without a simulator; the app doesn't use it
docs/                 Design guide and README images
```

A few things worth knowing:

- **The path is a list of steps.** `LearningPath` puts every chapter, lesson and build, and the café, in order. A `PathStep` can be of any kind, and `StepView` shows it. A new kind of step needs a case in `PathStep`, and the compiler points to the rest.
- **Samples are files, not text.** The `Samples` folder is copied into the app instead of being compiled into it, and `Tools/check-samples.sh` compiles every file the way a new Xcode project would. So the code people copy works.
- **Demos report progress through a closure.** Each demo calls `complete(index)`, and the lesson page records it. Demos don't know about `ProgressStore`.
- **`DemoScaffold` is the shared frame.** It lays out the demo, its state line, its settings and its code.
- **Inspect mode travels through the environment.** `.inspectable(.somePart)` outlines a view and makes it tappable in Inspect mode, and leaves it alone in Use mode.
- **Colors come from the scheme in use**, which is `Theme.shared.palette`. Views that read one of its colors are redrawn when the scheme changes. The accent color is set on the window, because `.tint(_:)` would also recolor switches. Text on the accent color uses `.surface`, because white is hard to read on it in dark mode.
- **Progress is one JSON value** in UserDefaults, stored under `progress.v1`. It includes the current practice round. Progress saved by older versions has to keep loading. A backup is the same JSON with a name and a format number around it, so that goes for backups too.
- **The bundle identifier still has the old name.** The app used to be called TapLab. Its identifier hasn't changed, so installed copies keep their progress.
- **New files are picked up automatically.** Anything you add to the `SomeView` folder becomes part of the app.

## Add a component

1. Add a case to `ComponentID` in `Models/Lesson.swift`.
2. Write its lesson in `Models/LessonLibrary.swift`, and more questions about it in `Models/PracticeQuestions.swift`. One more question is about a few lines of code. Write it in `Models/CodeQuestions.swift`, and put the same code in a file that compiles, as `Snippets/<id>.swift`. A test fails if the two differ.
3. Build its demo with `DemoScaffold` and add it to `Demos/DemoView.swift`.
4. Draw it in `Design/Specimen.swift`, following the [design guide](docs/design/point-of-contact.md).
5. Add it to a stage in `Models/LearningPath.swift`, or to the optional steps. A test fails until you do.
6. Write a complete file that uses it, as `Samples/Lessons/<id>/ContentView.swift`. A test fails until you do.

The compiler reports an error until steps 2 to 4 are done. Call `complete(index)` in the demo when someone finishes the challenge at that index in `Lesson.challenges`.

Then [run the checks](#run-the-tests). They catch mistakes the compiler can't, such as two questions with the same number.

## Add a chapter

1. Add a case to `BasicsChapter`. The cases are in the order of the path.
2. Write its text in a file of its own in `Models/Chapters`, and its figure in `Basics`. A figure is something to do that shows the idea. If the chapter has code, put the same code in a file that compiles, as `Snippets/Chapters/<id>.swift`. A test fails if the two differ.
3. Add it to a stage in `Models/LearningPath.swift`.

## Change a build

A build is described in `Models/Builds`. Its steps say what to make, and leave the code to the hints and the files.

Each step has its files in a numbered folder, such as `Samples/Builds/ProfileCard/3`. The folder has only the files that the step adds or changes, and it's compiled together with the ones before it.

Saved progress refers to a build's steps by their position, and so it does for a lesson's challenges. Don't reorder them or take one out of the middle.

Challenges that ask for a prediction, or show a picture to match, use the pieces in `Demos/ChallengeCards.swift`.

## Check the facts

Lessons go out of date when Apple changes its advice. [docs/fact-checks.md](docs/fact-checks.md) says when each page was last compared with Apple's documentation, and with which version of iOS. Update it when you check a page or add one.

## Change a drawing or an app icon

The app icons are exported from the drawings. After changing a drawing or a color, run:

```sh
Tools/render-art.sh
```

To offer another icon, add its `ComponentID` to `AppIcon.components` in `Models/AppIcon.swift`, then run the script. It exports the icon in every color scheme and removes icons that are no longer listed. Xcode includes the new images automatically.

## Add a color scheme

1. Describe it as a `Palette` in `Design/Palette.swift` and add it to `Palette.all`. Its `id` is saved when someone chooses the scheme, so don't change it later. Its `darkPigments` are the colors of its dark app icons.
2. Run `Tools/render-art.sh` to export its app icons.

Check it in light and dark mode. If you make it the default by changing `Palette.standard`, give the `AccentColor` asset the same accent color.

## Run the tests

```sh
swift test
Tools/check-samples.sh
```

Neither needs a simulator. The second one compiles the complete files in `Samples` and the code of questions and chapters in `Snippets`. For each folder in `Mistakes`, it also checks that the compiler gives exactly the message that the app explains. To check only some of them, add part of a folder's path, such as `Builds/CoffeeLog`.

The tests call the code in `SomeView/Models` directly: lesson progress, practice rounds, progress saved by older versions, search, app icons, and the content of every lesson, chapter, build and question. Keep UIKit out of that folder and out of `Palette.swift` and `Pigment.swift`, so they still run on a Mac.

The tests don't cover the screens. Whether using a demo completes its challenges still has to be checked by hand.

## Open a pull request

- Keep it to one change, and say why it's needed.
- Match the style of the code around it. Don't add third-party packages.
- Keep standard controls looking standard, because they're what the app teaches.
- Write lesson text in plain words, for someone who can program but is new to iOS.
- GitHub runs the tests and builds the app. Both have to pass, and the maintainer has to approve, before a pull request can be merged.
- Say what you checked by hand, and on which device and iOS version. For visual changes, look at dark mode and a large text size, and add screenshots.
- Check that your team ID, bundle identifier and other personal details aren't in the diff.

Contributions are released under the [MIT License](LICENSE).
