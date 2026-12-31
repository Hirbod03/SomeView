#!/bin/sh
# Exports the app icons and the specimen sheet from the drawings in TapLab/Design.
# Run it after changing a drawing, a color or the AppIcon list. Needs Xcode.
set -eu
cd "$(dirname "$0")/.."
tool="$(mktemp -d)/render-art"
xcrun swiftc -o "$tool" Tools/RenderArt/main.swift \
    TapLab/Design/Pigment.swift TapLab/Design/Specimen.swift \
    TapLab/Models/AppIcon.swift TapLab/Models/Lesson.swift TapLab/Models/LessonLibrary.swift \
    TapLab/Models/PracticeQuestions.swift
"$tool"
rm -r "$(dirname "$tool")"
