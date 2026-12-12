#!/usr/bin/env bash
# Optional, outside CI. Runs the same on-device matcher the iPhone app uses
# with synthetic recipes only. Output varies with model version and language.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d "${TMPDIR:-/tmp}/recipi-match.XXXXXXXX")"
trap 'rm -f "$tmp/StepMatchCheck"; rmdir "$tmp"' EXIT
package=Packages/RecipiKit
swift build --package-path "$package" --target RecipiKit
bin="$(swift build --package-path "$package" --show-bin-path)"
xcrun swiftc -swift-version 6 -parse-as-library -I "$bin/Modules" \
    "$bin"/RecipiKit.build/*.swift.o Recipi/Features/Cooking/StepIngredientModel.swift \
    scripts/StepMatchCheck.swift -o "$tmp/StepMatchCheck"
"$tmp/StepMatchCheck"
