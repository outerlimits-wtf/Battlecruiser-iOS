#!/bin/bash
# Build the current commit and upload it to TestFlight on Zach's team
# (Outer Limits Computers Limited), from a Mac whose Xcode is signed in to it.
#
#   scripts/testflight.sh           build, sign and upload
#   scripts/testflight.sh --check   build and sign only; nothing is uploaded
#
# Works on a temporary copy, so the project's own team and bundle identifier (and
# Dylan's pipeline, .github/workflows/deploy.yml) aren't touched. Only committed work
# is built. See "Zach's TestFlight" in docs/branching-and-release.md.
set -euo pipefail

TEAM="${TESTFLIGHT_TEAM:-46VLMN4R78}"
BUNDLE_ID="${TESTFLIGHT_BUNDLE_ID:-com.outerlimits.battlecruiser}"
DESTINATION=upload
[[ "${1:-}" == "--check" ]] && DESTINATION=export

root="$(git rev-parse --show-toplevel)"
if [[ -n "$(git -C "$root" status --porcelain)" ]]; then
  echo "Commit your changes first: only committed work is built." >&2
  exit 1
fi

out="${TESTFLIGHT_OUT:-$HOME/scratch/pubdb/testflight}"
mkdir -p "$out"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

git -C "$root" archive HEAD | tar -x -C "$work"
project="$work/Battlecruiser.xcodeproj/project.pbxproj"
sed -i '' -E \
  -e "s/PRODUCT_BUNDLE_IDENTIFIER = wtf\.outerlimits\.[A-Za-z]+;/PRODUCT_BUNDLE_IDENTIFIER = $BUNDLE_ID;/" \
  -e "s/DEVELOPMENT_TEAM = [A-Z0-9]+;/DEVELOPMENT_TEAM = $TEAM;/" \
  "$project"
grep -q "PRODUCT_BUNDLE_IDENTIFIER = $BUNDLE_ID;" "$project" || { echo "Couldn't set the bundle identifier." >&2; exit 1; }

# Minutes since 2026, so it always goes up.
build=$(( ($(date +%s) - 1767225600) / 60 ))
echo "Battlecruiser build $build from $(git -C "$root" log -1 --format='%h %s')"

xcodebuild -quiet -workspace "$work/Battlecruiser.xcworkspace" -scheme Battlecruiser \
  -configuration Release -destination 'generic/platform=iOS' \
  -archivePath "$out/Battlecruiser.xcarchive" -derivedDataPath "$out/DerivedData" \
  -allowProvisioningUpdates CURRENT_PROJECT_VERSION="$build" archive

cat > "$work/export.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>$DESTINATION</string>
  <key>teamID</key><string>$TEAM</string>
  <key>signingStyle</key><string>automatic</string>
  <key>manageAppVersionAndBuildNumber</key><false/>
</dict></plist>
PLIST
xcodebuild -exportArchive -archivePath "$out/Battlecruiser.xcarchive" \
  -exportOptionsPlist "$work/export.plist" -exportPath "$out/export" -allowProvisioningUpdates

if [[ $DESTINATION == upload ]]; then
  echo "Uploaded build $build. Apple takes a few minutes to process it."
else
  echo "Built and signed build $build in $out/export. Nothing was uploaded."
fi
