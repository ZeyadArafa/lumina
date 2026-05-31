# ✨ Lumina

> *Daily motivational quotes to keep you inspired.*

Lumina is a full-featured motivational quote application built with Flutter. It delivers daily inspiration through an elegant interface, combining a rich quote library with productivity tools like a Pomodoro timer, reading streak tracker, and personal journal — all in one seamless experience.

---

## 📸 Screenshots

| Light Mode | Dark Mode | Favorites |
|:---:|:---:|:---:|
| <img src="screenshots/01_home.png" width="220"> | <img src="screenshots/07_home_dark.png" width="220"> | <img src="screenshots/02_favorites.png" width="220"> |

| Journal | Focus Timer | Settings |
|:---:|:---:|:---:|
| <img src="screenshots/03_journal.png" width="220"> | <img src="screenshots/04_focus.png" width="220"> | <img src="screenshots/05_settings.png" width="220"> |

| Reading Calendar | Reading Streaks | About |
|:---:|:---:|:---:|
| <img src="screenshots/06_calendar.png" width="220"> | <img src="screenshots/08_reading_streaks.png" width="220"> | <img src="screenshots/09_about.png" width="220"> |

---

## 🚀 Features

### 📖 Quote Discovery
- **121 curated motivational quotes** across 8 categories (Wisdom, Success, Courage, Love, Growth, Perseverance, Mindfulness, Happiness)
- **Order mode** — cycle through quotes in a shuffled sequence
- **Shuffle mode** — truly random quote selection
- **Infinite navigation** — never run out of inspiration
- **Animated transitions** — smooth fade between quotes
- **Quote of the day** — deterministic daily message + featured author

### 🎯 Mood-Based Filtering
- **6 moods** — Motivated, Calm, Happy, Strong, Reflective, Loved
- Each mood maps to relevant categories
- Filter the entire quote library by how you feel

### 💾 Favorites & Sharing
- **Save favorites** with a heart button — syncs instantly across all tabs
- **Copy to clipboard** — one tap to copy any quote
- **Share with friends** — native share sheet via `share_plus`
- **Export favorites** — save all favorites as a `.txt` file and share
- **Swipe to delete** — remove favorites with a swipe gesture
- **Favorites counter** — see how many quotes you've saved

### 📝 Daily Reflection Journal
- **Reflect after every quote** — a dialog opens inviting you to journal your thoughts
- **Browse entries** — dedicated Journal tab shows all past entries
- **Entry details** — each entry shows the quote text, author, date, and your reflection
- **Swipe to delete** — remove journal entries

### 🎨 Quote Collage Generator
- **Multi-select** your favorite quotes from the favorites list
- **Preview** the collage before sharing
- **Render as PNG** — uses `RepaintBoundary.toImage()` for crisp output
- **Share directly** — share the generated collage image

### ⏱️ Focus / Pomodoro Mode
- **25-minute focus timer** with circular progress indicator
- **5-minute break** between sessions
- **Random quote display** — inspirational quotes during your focus session
- **Session counter** — track completed focus rounds
- **Pause / Resume / Reset** controls

### 📊 Reading Streak Calendar
- **GitHub-style contribution grid** — shows your reading activity over 14 weeks
- **Color intensity** — darker cells = more quotes read that day
- **Streak counter** — current consecutive days of reading
- **Total reads** — lifetime quote count
- **Automatic tracking** — every quote read is recorded

### 🏆 Daily Achievements
- **6 milestones** — Morning Spark (1), On a Roll (5), Quote Lover (10), Inspiration Seeker (25), Wisdom Hunter (50), Legendary (100)
- **Progress bar** — shows distance to next achievement
- **Unlock celebration** — snackbar notification when you unlock one
- **Achievement dialog** — view all achievements and their status
- **Daily reset** — achievements refresh each day

### 🧩 Home Screen Widget (Android)
- **Live quote display** — shows the current quote on your home screen
- **Next Quote button** — tap to get a new quote without opening the app
- **Background updates** — quote changes are processed via Dart background callbacks
- **Auto-sync** — opening the app shows the same quote as the widget
- **Dark theme** — widget matches the app's dark aesthetic

### 🌓 Theme
- **Light & Dark mode** — system-independent toggle
- **Persisted preference** — your choice is saved across sessions
- **Material 3** — modern Material Design with Indigo color scheme

### 🔔 Daily Notifications
- **Optional daily notification** — get a motivational quote every morning
- **Time picker** — choose your preferred delivery time
- **Persisted setting** — notification preference saved

### 📤 Splash Screen
- **Animated gradient** — dark navy to indigo transition
- **App icon + title** — branded entrance with "Lumina"
- **Auto-navigate** — 3-second splash before entering the app
- **Smooth animation** — fade-in and scale effect

### ⭐ Rate App Reminder
- **After 5 opens** — a friendly dialog asks you to rate the app
- **One-time prompt** — shown only once, then never again
- **Elegant design** — matches the app's visual style

---

## 🏗️ Architecture

```
lib/
├── main.dart                    # App entry, routes, theme, interactive callback
├── data/
│   ├── quotes.dart              # 121 motivational quotes
│   ├── categories.dart          # 8 categories with icons
│   └── moods.dart               # 6 moods with category mappings
├── models/
│   ├── quote.dart               # Quote data model
│   └── achievement.dart         # Achievement model + list
├── screens/
│   ├── splash_screen.dart       # Animated splash with app logo
│   ├── home_screen.dart         # Main quote feed, mood/category filters, info panel
│   ├── favorites_screen.dart    # Saved quotes with export & collage
│   ├── journal_screen.dart      # Reflection journal browser
│   ├── pomodoro_screen.dart     # Focus timer with quotes
│   ├── collage_screen.dart      # Quote collage preview & share
│   ├── calendar_screen.dart     # Reading streak contribution grid
│   └── settings_screen.dart     # Theme, notifications, about, streak link
├── services/
│   ├── storage_service.dart     # SharedPreferences persistence layer
│   └── notification_service.dart # Local notification scheduling
└── widgets/
    └── quote_card.dart          # Reusable quote display card
```

### Data Flow

```
User Action → State Update → StorageService (SharedPreferences)
                                  ↓
                    ┌─────────────┼─────────────┐
                    ↓             ↓             ↓
              Favorites      Journal       Calendar/Streak
              (Set<int>)   (List<Map>)    (Map<String,int>)
                    
Widget Action → Background Callback → StorageService + HomeWidget.updateWidget
                                              ↓
                                        App opens → syncs index → shows same quote
```

### Key Packages

| Package | Purpose |
|---------|---------|
| `share_plus` | Share quotes and exported favorites |
| `shared_preferences` | All persistence (favorites, settings, journal, calendar) |
| `flutter_local_notifications` | Daily quote notification |
| `home_widget` | Android home screen widget + background interactivity |
| `path_provider` | File I/O for favorite export and collage |
| `cross_file` | Cross-platform file handling for sharing |

---

## 📲 Installation

### Prerequisites
- Flutter SDK 3.11+
- Android Studio / VS Code
- Android SDK API 21+

### Steps

```bash
# Clone the repository
git clone https://github.com/ZeyadArafa/lumina.git
cd quote_app

# Install dependencies
flutter pub get

# Run on connected device / emulator
flutter run

# Build release APK
flutter build apk --release
```

---

## 🎯 Usage Guide

### Getting Started
1. Launch the app — the splash screen appears for 3 seconds
2. Browse quotes on the **Quotes** tab
3. Tap **Next Quote** or swipe to see more
4. Use mood chips to filter by how you feel
5. Use category chips for specific topics

### Saving & Sharing
- ❤️ **Heart icon** — save to favorites
- 📋 **Copy icon** — copy quote text
- 📤 **Share icon** — share via any app
- 📁 **Export** (Favorites page) — save all favorites as `.txt`

### Daily Features
- 🏆 **Trophy icon** — view achievement progress
- 📊 **Info panel** shows: next achievement, daily stats, tips, daily message, author of the day
- 📝 **Reflect button** — opens journal entry dialog

### Productivity Tools
- ⏱️ **Focus tab** — start a 25-minute Pomodoro session
- 📅 **Reading Streak** (in Settings) — view your contribution grid
- 📓 **Journal tab** — browse all your reflections

### Widget (Android)
1. Long-press on your home screen
2. Select **Widgets** → **Lumina**
3. Place the widget on your home screen
4. Tap **Next Quote** to change quotes without opening the app

---

## 👨‍💻 Credits

**Developer**  
Zeyad Ayman — 211009779

**Supervised by**  
Assoc. Prof. Dr. Ahmed Maher Matar  
ENG Heba Fathy

**Built with**  
[Flutter](https://flutter.dev) — Google's UI toolkit for crafting beautiful, natively compiled applications.

---

*Lumina — Light up your day with inspiration.*
