# TapLab

An iPhone and iPad app that teaches iOS components by letting you use them.

- **Explore**: a working café order screen. In Inspect mode, tap any outlined part to see what it is, why it was chosen, and its code. In Use mode, the screen behaves normally.
- **Components**: 20 lessons. Each has a live demo with settings, SwiftUI code that updates as you change them, small challenges, usage advice, and a question.
- **Practice**: 8 mixed questions about choosing the right component.

Progress is stored on the device. There are no accounts, network calls or third-party packages.

## Run it

You need a Mac with Xcode 16 or later. The app runs on iOS 17 or later.

1. Open `TapLab.xcodeproj`.
2. Choose an iPhone simulator and press Run (⌘R).

To use your own iPhone, choose your team under **Signing & Capabilities** and change the bundle identifier from `com.example.TapLab` to something unique.

## Add a component

1. Add a case to `ComponentID` in `Models/Lesson.swift`.
2. Write its lesson in `Models/LessonLibrary.swift`.
3. Build its demo with `DemoScaffold` and add it to `Demos/DemoView.swift`.

The compiler reports an error until steps 2 and 3 are done. Call `complete(index)` in the demo when someone finishes the challenge at that index. New files in the `TapLab` folder are added to the project automatically.
