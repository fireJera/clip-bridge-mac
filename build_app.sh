#!/bin/bash
# Build ClipBridge as a proper .app bundle

set -e

APP_NAME="ClipBridge"
BUNDLE_ID="com.clipbridge.app"
BUILD_DIR=".build/arm64-apple-macosx/debug"
APP_BUNDLE="$BUILD_DIR/${APP_NAME}.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

# Parse arguments
RUN_TESTS=false
GENERATE_COVERAGE=false
SKIP_BUILD=false

for arg in "$@"; do
    case $arg in
        --test)
            RUN_TESTS=true
            ;;
        --coverage)
            RUN_TESTS=true
            GENERATE_COVERAGE=true
            ;;
        --test-only)
            RUN_TESTS=true
            SKIP_BUILD=true
            ;;
        *)
            # Unknown option
            ;;
    esac
done

echo "=== Building ClipBridge .app bundle ==="

# Build the binary (unless skipped)
if [ "$SKIP_BUILD" = false ]; then
    echo "Building binary..."
    swift build
fi

# Run tests if requested
if [ "$RUN_TESTS" = true ]; then
    echo ""
    echo "=== Running Tests ==="

    if [ "$GENERATE_COVERAGE" = true ]; then
        echo "Running tests with coverage report..."
        # Swift Package Manager doesn't have built-in coverage reporting
        # Tests run but coverage would require llvm-cov setup
        swift test

        echo ""
        echo "Note: Full coverage reporting requires Xcode scheme configuration"
        echo "Use Xcode to generate detailed coverage reports"
    else
        swift test
    fi

    # Check test results
    if [ $? -eq 0 ]; then
        echo "✓ All tests passed"
    else
        echo "✗ Some tests failed"
        exit 1
    fi
fi

# Build app bundle (unless test-only)
if [ "$SKIP_BUILD" = false ]; then
    # Create .app bundle structure
    echo "Creating .app bundle..."
    rm -rf "$APP_BUNDLE"
    mkdir -p "$MACOS"
    mkdir -p "$RESOURCES"

    # Copy binary
    cp "$BUILD_DIR/$APP_NAME" "$MACOS/"

    # Copy Info.plist
    cp "ClipBridge/Info.plist" "$CONTENTS/Info.plist"

    # Create PkgInfo
    echo "APPL????" > "$CONTENTS/PkgInfo"

    # Copy Sparkle framework
    echo "Copying Sparkle framework..."
    FRAMEWORKS="$CONTENTS/Frameworks"
    mkdir -p "$FRAMEWORKS"
    cp -R ".build/artifacts/sparkle/Sparkle/Sparkle.xcframework/macos-arm64_x86_64/Sparkle.framework" "$FRAMEWORKS/"

    # Add @executable_path to rpath
    echo "Setting rpath..."
    install_name_tool -add_rpath "@executable_path/../Frameworks" "$MACOS/$APP_NAME" 2>/dev/null || true

    # Sign the app
    echo "Signing app..."
    codesign --force --deep --sign - "$APP_BUNDLE" 2>/dev/null || true

    echo ""
    echo "✓ Built $APP_BUNDLE"
    echo ""
    echo "To grant accessibility permission:"
    echo "1. Open System Settings > Privacy & Security > Accessibility"
    echo "2. Click + and add: $(pwd)/$APP_BUNDLE"
    echo "3. Restart the app"
    echo ""
    echo "To run: open '$APP_BUNDLE'"
    echo ""
    echo "Test options:"
    echo "  $0 --test        # Run tests after build"
    echo "  $0 --coverage    # Run tests with coverage"
    echo "  $0 --test-only   # Only run tests, skip build"
fi
