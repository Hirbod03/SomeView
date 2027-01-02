#!/bin/bash
# Compiles every file that the app shows as complete code, the way a new Xcode project would.
#
#   Tools/check-samples.sh              all of them
#   Tools/check-samples.sh Builds/X     only those whose path contains Builds/X
#
# Each folder in Samples/Lessons is an app of its own, and every lesson needs one.
# Each app in Samples/Builds grows in numbered steps: a step's folder has only the files
# it adds or changes, so it's compiled together with the latest version of the files from
# the steps before it.
# Each file in Snippets has the code of one practice question.
set -euo pipefail
cd "$(dirname "$0")/.."

only="${1:-}"
# Each compiler takes a few hundred MB, so this suits a Mac with 8 GB.
at_once=4
SDK=$(xcrun --sdk iphonesimulator --show-sdk-path)
WORK=$(mktemp -d)
export SDK WORK
trap 'rm -rf "$WORK"' EXIT
count=0

# Puts a folder on the list, with the files to compile for it. None is a mistake.
add() { # folder, files
    [[ "$1" == *"$only"* ]] || return 0
    count=$((count + 1))
    mkdir "$WORK/$count"
    echo "$1" > "$WORK/$count/name"
    shift
    if (($#)); then
        printf '%s\n' "$@" > "$WORK/$count/files"
    else
        echo "There are no Swift files in this folder, or the folder is missing." > "$WORK/$count/log"
    fi
}

# Compiles one folder of the list. Only success leaves an "ok" behind, so a compiler
# that crashes counts as a failure. -typecheck also expands macros such as #Preview.
check() { # number
    local folder="$WORK/$1" ios file files=()
    [[ -f "$folder/files" ]] || return 0
    while IFS= read -r file; do files+=("$file"); done < "$folder/files"
    # The app runs on iOS 17, and so do its samples. A file that needs more says so at its top.
    ios=$(sed -nE 's|^// Needs iOS ([0-9]+).*|\1|p' "${files[@]}" | sort -n | tail -1)
    if xcrun swiftc -typecheck -parse-as-library -swift-version 5 -default-isolation MainActor \
        -warnings-as-errors -module-name Sample -sdk "$SDK" \
        -target "arm64-apple-ios${ios:-17}.0-simulator" "${files[@]}" > "$folder/log" 2>&1; then
        touch "$folder/ok"
    fi
}
export -f check

shopt -s nullglob

# The lessons come from the code, so a folder that's missing or misspelled is noticed.
lessons=$(sed -nE '/^enum ComponentID/,/^}/s/^ *case (.*)/\1/p' SomeView/Models/Lesson.swift | tr -d ' ' | tr ',' '\n')
[[ -n "$lessons" ]] || { echo "Found no lessons in SomeView/Models/Lesson.swift."; exit 1; }
for lesson in $lessons; do
    add "Lessons/$lesson" Samples/Lessons/"$lesson"/*.swift
done
for folder in Samples/Lessons/*/; do
    lesson=$(basename "$folder")
    grep -qx "$lesson" <<< "$lessons" || { echo "Samples/Lessons/$lesson doesn't belong to a lesson."; exit 1; }
done

for app in Samples/Builds/*/; do
    files=()
    for step in $(ls "$app" | sort -n); do
        new=("$app$step"/*.swift)
        if ((${#new[@]} == 0)); then
            add "Builds/$(basename "$app")/$step"
            continue
        fi
        # Files from earlier steps stay, unless this one has a newer version.
        for file in ${files[@]+"${files[@]}"}; do
            [[ -f "$app$step/$(basename "$file")" ]] || new+=("$file")
        done
        files=("${new[@]}")
        add "Builds/$(basename "$app")/$step" "${files[@]}"
    done
done

for file in Snippets/*.swift; do
    add "${file%.swift}" "$file"
done

((count > 0)) || { echo "Nothing in Samples or Snippets matches \"$only\"."; exit 1; }
seq "$count" | xargs -P "$at_once" -n 1 bash -c 'check "$1"' _ || true

failed=0
for number in $(seq "$count"); do
    if [[ -f "$WORK/$number/ok" ]]; then
        echo "ok      $(cat "$WORK/$number/name")"
    else
        echo "FAILED  $(cat "$WORK/$number/name")"
        sed 's/^/        /' "$WORK/$number/log" 2> /dev/null || true
        failed=$((failed + 1))
    fi
done

echo
if ((failed)); then
    echo "$failed of $count failed."
    exit 1
fi
echo "All $count compile."
