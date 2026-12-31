#!/bin/sh
# Exports the app icons and the specimen sheet from the drawings in SomeView/Design.
# Run it after changing a drawing, a color or the AppIcon list. Needs Xcode.
set -eu
cd "$(dirname "$0")/.."
tool="$(mktemp -d)/render-art"
xcrun swiftc -o "$tool" Tools/RenderArt/main.swift \
    SomeView/Design/Palette.swift SomeView/Design/Pigment.swift SomeView/Design/Specimen.swift \
    SomeView/Models/AppIcon.swift SomeView/Models/Lesson.swift SomeView/Models/LessonLibrary.swift \
    SomeView/Models/PracticeQuestions.swift
"$tool"
rm -r "$(dirname "$tool")"
