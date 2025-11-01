#!/bin/bash

# Flutter AI Image Editor - Development Script

echo "🚀 Starting development environment..."

# Install dependencies
echo "📦 Installing dependencies..."
flutter pub get

# Generate code
echo "🔨 Generating code..."
flutter pub run build_runner build --delete-conflicting-outputs

# Run in Chrome
echo "🌐 Launching in Chrome..."
echo "💡 If .env file is not accessible, BASE_URL will be read from --dart-define"
flutter run -d chrome --dart-define=BASE_URL=http://localhost:8000

