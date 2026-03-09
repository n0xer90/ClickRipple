#!/bin/bash
set -e

APP_NAME="ClickRipple"
BUILD_DIR="build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"

echo "Building $APP_NAME..."

# Clean
rm -rf "$BUILD_DIR"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Generate icon if needed
if [ ! -f "AppIcon.icns" ]; then
    echo "Generating app icon..."
    swiftc -O icon_gen.swift -framework Cocoa -o /tmp/icon_gen && /tmp/icon_gen
fi

# Compile
swiftc -O -o "$APP_BUNDLE/Contents/MacOS/$APP_NAME" main.swift -framework Cocoa -framework QuartzCore

# Bundle
cp Info.plist "$APP_BUNDLE/Contents/"
[ -f AppIcon.icns ] && cp AppIcon.icns "$APP_BUNDLE/Contents/Resources/"

echo "Built $APP_BUNDLE"
echo ""
echo "Run with: open $APP_BUNDLE"
echo "Or:       ./$APP_BUNDLE/Contents/MacOS/$APP_NAME"
