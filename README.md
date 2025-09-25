# 🏋️ Workout Timer App

A **beautiful interval workout timer** built with Flutter.  
Supports **Bodyweight** and **Dumbbell** workout plans with audio, haptic, and visual cues.  
Perfect for guided 60-minute sessions with smooth UI and modern design.

---

## ✨ Features

- 🏃 **Workout Plans**
    - Bodyweight plan (push-ups, squats, planks, etc.)
    - Dumbbell plan (goblet squats, curls, presses, etc.)
    - Structured in 5-exercise blocks, each repeated 3×

- ⏱️ **Timers & Progress**
    - Automatic per-exercise countdown
    - Circular + Linear progress indicators
    - Start, Pause, Skip, and Reset controls

- 🔊 **Audio & Haptic Feedback**
    - Beep sounds (single + double for workout completion)
    - Vibration feedback on supported devices
    - Sound toggle option

- 🎨 **Modern UI**
    - Gradient backgrounds + vibrant accents
    - Bold headings, soft body text
    - Glassmorphic/Neumorphic exercise cards
    - Smooth transitions between exercises

- 📱 **Extra Goodies**
    - Wakelock keeps the screen awake
    - Instructions popup for each exercise
    - Upcoming exercise preview
    - Workout completion dialog

---

## 📸 Screenshots

*(Add screenshots here once you run the app)*

---

## 🛠️ Tech Stack

- [Flutter](https://flutter.dev/) – Cross-platform framework
- [audioplayers](https://pub.dev/packages/audioplayers) – Sound playback
- [wakelock_plus](https://pub.dev/packages/wakelock_plus) – Prevent screen sleep
- [percent_indicator](https://pub.dev/packages/percent_indicator) – Circular/linear progress indicators
- Material 3 theming + custom gradients

---

## 🚀 Getting Started

### 1. Clone the repo
```bash
git clone https://github.com/your-username/workout_timer.git
cd workout_timer
flutter pub get


flutter:
  assets:
    - assets/beep_single.wav
    - assets/beep_double.wav

flutter run
lib/
 ├── main.dart        # App entry point
 ├── models/          # Exercise data models
 ├── screens/         # Home + Workout screens
 ├── widgets/         # Reusable UI components
assets/
 ├── beep_single.wav
 └── beep_double.wav
🏆 Roadmap...
