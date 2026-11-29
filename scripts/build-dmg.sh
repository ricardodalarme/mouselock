#!/bin/sh
# Builds a universal Release app and packages it as dist/Mouselock.dmg.
#
# Usage: scripts/build-dmg.sh [version]
# The version defaults to the latest v* tag.
set -eu

cd "$(dirname "$0")/.."

version=${1:-$(git describe --tags --abbrev=0 --match 'v*' 2>/dev/null || echo v0.0.0)}
version=${version#v}
build_number=$(git rev-list --count HEAD)

rm -rf build dist
mkdir -p dist/image

xcodebuild -quiet \
    -project Mouselock.xcodeproj \
    -scheme Mouselock \
    -configuration Release \
    -destination 'generic/platform=macOS' \
    -derivedDataPath build \
    MARKETING_VERSION="$version" \
    CURRENT_PROJECT_VERSION="$build_number" \
    build

cp -R build/Build/Products/Release/Mouselock.app dist/image/
ln -s /Applications dist/image/Applications

hdiutil create -quiet -fs APFS -format ULFO -volname Mouselock \
    -srcfolder dist/image dist/Mouselock.dmg
rm -rf dist/image

echo "Created dist/Mouselock.dmg (version $version, build $build_number)"
