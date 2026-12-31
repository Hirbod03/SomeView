# Changelog

The main changes in each version. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## 0.4 - Unreleased

### Added

- The Learn tab, a path in four stages through the chapters, the café and the lessons. It shows what to do next, with one button to start or continue. Nothing is locked, and six lessons are optional
- The Library tab, with every lesson, chapter and term in one place. One search covers them all

### Changed

- Three tabs replace four: Learn, Practice and Library. The café used to be the Explore tab, and is now a step on the path and a page in the Library. Progress carries over
- The chapters about layout and modifiers come before the ones about state and sharing data
- Lessons opened from the path lead to the next step on it, and ones opened from the café lead back there
- The café in Explore follows Apple's guidelines. It's a form now, placing an order confirms it on the screen instead of in an alert, and size is a picker

### Fixed

- Opening a lesson no longer changes which one the app suggests next. The first unfinished step always comes first
- Searching for a drink in the café no longer leaves one selected that you can't see
- The Button demo calls its first style Borderless, which is what its code uses. It said Plain, which is another style
- The Menu demo no longer has Clear All in a menu for adding things
- The ProgressView demo says what it's waiting for, instead of only "Loading"
- The TabView lesson and one of its practice questions no longer say that an app should have 3 to 5 tabs

## 0.3.1 - 2026-12-31

Corrections to the lessons, after checking them against Apple's documentation ([#11](https://github.com/Hirbod03/SomeView/pull/11)).

### Changed

- The TabView lesson shows `Tab`, which replaces `.tabItem` from iOS 18
- The Sheet lesson has a Cancel button next to Done, and its code shows how to close the sheet
- The TextField lesson gives the field a real label, which VoiceOver can read
- The Button, Slider, List and Sheet lessons each have one more thing to watch out for

### Fixed

- A practice question said that wheels are the fastest way to choose a birth date. Another question about DatePicker replaces it
- A practice question about a settings screen has `Form` as its answer, instead of a List
- The Text lesson no longer says that a headline looks the same as plain text of size 17
- Sliders are no longer shown setting the volume, because iOS has its own control for that
- The Basics chapter about state says to keep `body` quick, instead of calling it cheap to run
- Swiping back works across the whole screen since iOS 26, and the Simulator opens in Device Hub since Xcode 27
- Updating in the middle of a practice round keeps your place and score, even if one of its questions is gone

## 0.3 - 2026-12-31

The app is now called SomeView. It used to be TapLab. Installed copies keep their progress.

### Added

- Five color schemes to choose from in Settings: Iris, Fern, Carbon, Berry and Enamel ([#8](https://github.com/Hirbod03/SomeView/pull/8))
- App icons in every color scheme, 41 in all, and a button that matches the icon to the scheme ([#8](https://github.com/Hirbod03/SomeView/pull/8))
- 60 more practice questions, three for each lesson ([#4](https://github.com/Hirbod03/SomeView/pull/4))
- A license, a contributing guide and issue forms

### Changed

- Iris is the new default color scheme, so the app looks different after updating. The original look is now called Enamel
- The default app icon is now in the Iris colors. If you chose another icon in 0.2, you may need to choose it again
- Titles use New York, the system's serif font ([#5](https://github.com/Hirbod03/SomeView/pull/5))
- Signing settings are read from `Config/`, so a personal team ID stays out of the project

### Fixed

- Labels on filled buttons are easy to read in dark mode ([#8](https://github.com/Hirbod03/SomeView/pull/8))
- The drink tiles in Explore and the plain style in the List demo match the cards around them in dark mode ([#8](https://github.com/Hirbod03/SomeView/pull/8))
- The hint in Explore no longer sits behind the tab bar ([#4](https://github.com/Hirbod03/SomeView/pull/4))

## 0.2 - 2026-12-30

See [#2](https://github.com/Hirbod03/SomeView/pull/2) for the full list.

### Added

- Saved lessons, filters and a suggested next lesson
- A choice of topic and length in Practice, and a review of missed questions
- Settings, with appearance, nine app icons and wrapped code
- A Reset button on every demo
- Apple's documentation, opened inside the app

### Changed

- A new design, with a drawing of each component
- The app reopens on the last tab and keeps an unfinished practice round

## 0.1 - 2026-12-29

The first version, with Basics, Explore, 20 component lessons and Practice.
