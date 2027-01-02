# Changelog

The main changes in each version. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## 0.5 - Unreleased

### Added

- A fifth stage on the path, Keep the data. It has two chapters, When something fails and Saving data, and a build that makes the coffee log remember its coffees
- A sixth stage, Use the internet. Its chapters are Work that takes time and Data from the internet, and its build is Rain check, an app that loads a real forecast
- A seventh stage, Finish it, with three chapters: An app for everyone, Movement with a purpose, and From your Mac to an iPhone. Its build adds photos to the coffee log
- Finding a mistake, a chapter about breakpoints, stepping through code and print. You try them in a small debugger
- Xcode's messages, a page in the Library. It explains 22 messages that beginners often see, with the code that causes each and the fix
- Three lessons: Image, about photos that fit or fill their frame, ScrollView and Search. Image is on the path, and the other two are optional
- 23 practice questions about reading code, one for each lesson. They show a few lines of SwiftUI and ask what the code does or what's wrong with it. They have a topic of their own, Reading code
- A second question for each chapter, which uses its idea in a new situation. It only comes up in Practice
- Questions you got right come back in Practice: after a day, then after longer and longer gaps, up to 60 days. If you get one wrong, it starts over
- On iPad and with the iPhone on its side, a lesson's settings are next to the component that they change. Practice, Settings and the café are no longer stretched across the whole iPad
- A reminder to review, if you turn it on in Settings. You get one notification on the day that questions come back, at a time you choose
- Backups of your progress, in Settings. Save one to Files or send it to another device. Restoring it adds to the progress that's there and never removes any
- Twelve more words in iOS lingo: Codable, JSON, throws, Task, API, URLSession, UserDefaults, SwiftData, VoiceOver, Developer Mode, Breakpoint and Console

### Changed

- The lesson Image & SF Symbols is now called SF Symbols, because photos have a lesson of their own
- Missed questions and ones that are due again share one Review section at the top of Practice. A review has up to 10 questions

## 0.4 - Unreleased

### Added

- The Learn tab, a path in four stages through the chapters, the café and the lessons. It shows what to do next, with one button to start or continue. Nothing is locked, and six lessons are optional
- The Library tab, with every lesson, chapter and term in one place. One search covers them all
- Three apps to build in Xcode, with SomeView beside your Mac as the guide: a profile card, the start of a coffee log, and the finished coffee log. Steps have hints for when you're stuck, and the finished app to try
- Six chapters: Anatomy of an app, Structs and enums, Optionals, Lists from your data, Forms, and Who owns this?
- A complete file for every lesson, to read, copy or send to your Mac. Each one is compiled whenever the app changes, so the code you copy works
- Challenges that need thought in Button, Text, Stacks, Toggle, TextField and List: match a picture, or predict what happens first
- Practice asks the questions from the chapters too, and has a topic for them
- 11 more words in iOS lingo, such as enum, class and @Observable

### Changed

- Three tabs replace four: Learn, Practice and Library. The café used to be the Explore tab, and is now a step on the path and a page in the Library. Progress carries over
- The chapters about layout and modifiers come before the ones about state and sharing data
- Lessons opened from the path lead to the next step on it, and ones opened from the café lead back there
- A lesson starts with its challenges. Its code is next to the live component, and the lines that change are marked
- Lessons, chapters, the café and builds use the whole screen. The tab bar comes back when you leave them
- The NavigationStack lesson opens real items, and shows how the path changes with the screen
- Questions you get wrong on the page of a lesson or chapter are kept for review in Practice
- The café follows Apple's guidelines. It's a form now, placing an order confirms it on the screen instead of in an alert, and size is a picker

### Fixed

- Opening a lesson no longer changes which one the app suggests next. The first unfinished step always comes first
- The end of a lesson or chapter says what's still to do on the page, with a button that takes you there
- The right answer is no longer often the longest one
- VoiceOver no longer gives away the components in the café before you've found them
- Copy and Reset are easier to tap, and their labels no longer break at the largest text size
- Drink names in the café no longer break in the middle of a word at the largest text size
- Descriptions in the Library are no longer cut off on iPad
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
