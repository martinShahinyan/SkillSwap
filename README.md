# SkillSwap

Armenian-language, local-first Flutter skill-exchange app. The screens follow the eight supplied PDF wireframes: warm beige surfaces, dark teal outlines, compact user cards, profile chips, and a persistent three-tab navigation bar.

## Run

Flutter 3.50.3 is supported. Dependencies are resolved with `flutter pub get`; launch the desktop app with `flutter run -d linux`. SQLite uses the FFI database factory on Linux and the native sqflite plugin on mobile platforms.

The first run seeds demonstration profiles and skills in SQLite. Create your own account to test authentication, profile editing, skill additions, search, and recommendations. Seed profiles are not login accounts.

## Checks

Run `dart format .`, `flutter analyze`, and `flutter test` from the project root.

## Local authentication notice

Passwords are stored as salted SHA-256 hashes for this educational, offline prototype. Local-only authentication is not a substitute for production server-side authentication; use a vetted password KDF and a secure backend for production.

database - Daniel
design - Simon
screens - Grish
rest - Martin