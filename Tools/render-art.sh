#!/bin/sh
# Exports the app icons and the specimen sheet from the drawings in SomeView/Design.
# Run it after changing a drawing, a color or the AppIcon list. Needs Xcode.
set -eu
cd "$(dirname "$0")/.."
tool="$(mktemp -d)/render-art"
# All the models, because lessons, chapters and questions refer to each other.
find SomeView/Models -name '*.swift' -print0 | xargs -0 xcrun swiftc -o "$tool" Tools/RenderArt/main.swift \
    SomeView/Design/Palette.swift SomeView/Design/Pigment.swift SomeView/Design/Specimen.swift
"$tool"
rm -r "$(dirname "$tool")"
