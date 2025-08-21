#!/usr/bin/env bash
set -euxo pipefail

# Cache directories provided by Vercel
PROJECT_DIR="$(pwd)"
CACHE_DIR="${VERCEL_CACHE_DIR:-/vercel/.cache}"
FLUTTER_DIR="${CACHE_DIR}/flutter"
PUB_CACHE_DIR="${CACHE_DIR}/pub-cache"

mkdir -p "$CACHE_DIR" "$PUB_CACHE_DIR"
export PUB_CACHE="$PUB_CACHE_DIR"
export FLUTTER_SUPPRESS_ANALYTICS=1
export CI=true

# Install or update Flutter SDK (stable) in cache
if [ ! -d "$FLUTTER_DIR" ]; then
  git clone --depth 1 --branch stable https://github.com/flutter/flutter "$FLUTTER_DIR"
else
  git -C "$FLUTTER_DIR" fetch origin stable --depth 1
  git -C "$FLUTTER_DIR" checkout -f stable
  git -C "$FLUTTER_DIR" reset --hard origin/stable
fi

export PATH="$FLUTTER_DIR/bin:$PATH"

# Prepare Flutter for web
flutter --version
flutter config --enable-web
flutter precache --web
flutter doctor -v

# If the repo has a nested Flutter app, prefer the root first
if [ -f "$PROJECT_DIR/pubspec.yaml" ]; then
  cd "$PROJECT_DIR"
elif [ -f "$PROJECT_DIR/advisor_360/pubspec.yaml" ]; then
  cd "$PROJECT_DIR/advisor_360"
fi

flutter pub get
flutter build web --release

echo "Build completed. Output at: $(pwd)/build/web"


