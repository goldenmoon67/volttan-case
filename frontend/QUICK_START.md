# Quick Start Guide - 5 Minutes ⚡

## Prerequisites
- Flutter installed
- Chrome browser

## 3 Steps to Run

### 1️⃣ Install Dependencies
```bash
flutter pub get
```

### 2️⃣ Generate Code (1 min)
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3️⃣ Run App (1 min)
```bash
flutter run -d chrome
```

**That's it!** The app will open in Chrome.

---

## Alternative: Use Scripts

```bash
# Make executable (first time only)
chmod +x run_dev.sh

# Run
./run_dev.sh
```

---

## Quick Test

1. **Upload**: Click the upload area, select an image
2. **Prompt**: Type "make the sky purple"
3. **Generate**: Click "Generate Edited Image"
4. **Wait**: ~30-180 seconds for AI processing
5. **View**: See before/after comparison
6. **Download**: Click download button

---

## Change Base URL

Edit `lib/core/config/app_config.dart`:

```dart
static String get baseUrl {
  return 'http://localhost:8000'; // Change this line
}
```

Then restart the app.

---

## Build for Production

```bash
flutter build web --release
```

Output: `build/web/`

---

## Common Issues

### "Target of URI doesn't exist"
**Fix**: You forgot step 2 (code generation)
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### "Connection refused"
**Fix**: Verify API server is running and base URL is correct

### CORS errors in console
**Fix**: Ensure CORS is properly configured on the API server

---

## Need Help?

- 📖 Full docs: `README.md`
- 🔧 Setup guide: `SETUP.md`
- ✅ Feature checklist: `CHECKLIST.md`
- 📊 Project info: `PROJECT_SUMMARY.md`

---

**Ready to code! 🚀**

