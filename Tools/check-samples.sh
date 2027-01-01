#!/bin/bash
# Compiles every file that the app shows as complete code, the way a new Xcode project would.
#
#   Tools/check-samples.sh              all of them
#   Tools/check-samples.sh Builds/X     only folders whose path contains Builds/X
#
# Each folder in Samples/Lessons is an app of its own. Each app in Samples/Builds grows
# in numbered steps: a step's folder has only the files it adds or changes, so it's
# compiled together with the latest version of the files from the steps before it.
set -euo pipefail
cd "$(dirname "$0")/../Samples"

only="${1:-}"
sdk=$(xcrun --sdk iphonesimulator --show-sdk-path)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failed=0

# The app runs on iOS 17, and so do its samples. A file that needs more says so at its top.
check() { # name, files
    local name=$1 ios log
    shift
    ios=$(sed -nE 's|^// Needs iOS ([0-9]+).*|\1|p' "$@" | sort -n | tail -1)
    if log=$(xcrun swiftc -typecheck -parse-as-library -swift-version 5 -default-isolation MainActor \
        -warnings-as-errors -module-name Sample -sdk "$sdk" \
        -target "arm64-apple-ios${ios:-17}.0-simulator" "$@" 2>&1); then
        echo "ok      $name"
    else
        echo "FAILED  $name"
        echo "$log"
        failed=1
    fi
}

for folder in Lessons/*/; do
    [[ "$folder" == *"$only"* ]] && compgen -G "$folder*.swift" > /dev/null && check "$folder" "$folder"*.swift
done

for app in Builds/*/; do
    [[ -d "$app" && "$app" == *"$only"* ]] || continue
    rm -rf "${work:?}"/*
    for step in $(ls "$app" | sort -n); do
        cp "$app$step"/*.swift "$work"
        check "$app$step" "$work"/*.swift
    done
done

exit $failed
