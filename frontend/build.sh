#!/bin/bash
set -e

# Install Flutter (only needed on Vercel)
if [ ! -d "flutter" ]; then
  echo "📦 Installing Flutter..."
  git clone https://github.com/flutter/flutter.git -b stable --depth 1
fi

# Add Flutter to PATH (if not already there)
export PATH="$PATH:`pwd`/flutter/bin"

# Verify Flutter is accessible
if ! command -v flutter &> /dev/null; then
  echo "❌ Flutter not found in PATH"
  exit 1
fi

echo "✅ Flutter version:"
flutter --version

echo "🚀 Starting build process..."

# Create .env file if it doesn't exist (for Vercel builds)
if [ ! -f ".env" ]; then
  echo "📝 Creating .env file from environment variables..."
  echo "BASE_URL=${BASE_URL:-http://localhost:8000}" > .env
  echo "ENV=${ENV:-production}" >> .env
fi

# Install dependencies
echo "📦 Installing dependencies..."
flutter pub get

# Generate localization keys
echo "🌍 Generating localization keys..."
flutter pub run easy_localization:generate -S assets/translations -O lib/core/localization -o locale_keys.g.dart -f keys

# Generate code
echo "🔨 Generating code..."
flutter pub run build_runner build --delete-conflicting-outputs

# Run analyzer (optional, can be removed if it causes issues)
# echo "🔍 Running analyzer..."
# flutter analyze || true

# Build for web
echo "🌐 Building for web..."
flutter build web --release --base-href="/" --dart-define=BASE_URL=${BASE_URL}

echo "✅ Build completed! Output is in build/web/"