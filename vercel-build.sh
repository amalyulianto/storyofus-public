#!/bin/bash

# Exit immediately if any command exits with a non-zero status
set -e

# Define paths
FLUTTER_SDK_DIR="$HOME/flutter"
FLUTTER_BIN="$FLUTTER_SDK_DIR/bin/flutter"

echo "=============================================="
echo "=== Vercel Flutter Web Build Script ==="
echo "=============================================="

# 1. Install or update Flutter SDK with a robust fallback
if [ -d "$FLUTTER_SDK_DIR" ]; then
  echo "--> Flutter SDK found in cache. Attempting to update..."
  cd "$FLUTTER_SDK_DIR" && git fetch origin stable && git reset --hard origin/stable && cd - > /dev/null || true
  # Check if flutter bin actually exists and works, if not wipe and re-clone
  if [ ! -f "$FLUTTER_BIN" ]; then
    echo "--> Flutter binary not found in cache. Wiping cached folder..."
    rm -rf "$FLUTTER_SDK_DIR"
  fi
fi

if [ ! -d "$FLUTTER_SDK_DIR" ]; then
  echo "--> Cloning Flutter SDK (stable channel)..."
  git clone https://github.com/flutter/flutter.git -b stable --depth 1 "$FLUTTER_SDK_DIR"
fi

# 2. Add Flutter to PATH for the current session
export PATH="$FLUTTER_SDK_DIR/bin:$PATH"

# 3. Verify SDK and print versions
echo "--> Verifying Flutter SDK..."
flutter doctor

# 4. Configure Flutter Web
echo "--> Enabling Flutter Web support..."
flutter config --enable-web

# 5. Create a dummy .env file if it doesn't exist (since it's ignored by Git but declared in pubspec.yaml assets)
if [ ! -f ".env" ]; then
  echo "--> Creating a dummy .env file for the asset bundle..."
  echo "# Dummy env file for CI build" > .env
fi

# 6. Clean prior builds to prevent cache issues
echo "--> Cleaning build cache..."
flutter clean

# 7. Get project dependencies
echo "--> Fetching dependencies..."
flutter pub get

# 8. Build the web app with verbose logging
echo "--> Building application for the Web (Verbose)..."
flutter build web --release -v \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"


echo "=============================================="
echo "=== Build Completed Successfully ==="
echo "=============================================="

