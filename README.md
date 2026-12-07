# DGS Hazırlık: Dikey Geçiş

Exam prep for Türkiye's Dikey Geçiş Sınavı (DGS, vertical transfer exam),
run by ÖSYM for ön lisans graduates transferring to lisans programs.

- 1,001 original multiple-choice questions (none from real exams), each with a rationale
- Six banks: Türkçe meaning, paragraph, verbal logic, core math, word problems, geometry
- Exam structure per ÖSYM: one 135-minute session, 100 questions (50 verbal + 50 quantitative), per the 2026-DGS kılavuz
- Free Türkçe meaning bank (208 questions); Pro unlocks the rest + timed mock (50 q / 60 min)
- Offline-first, privacy: all data on-device; UI in English + Arabic, questions in Turkish
- Sources: ÖSYM DGS kılavuzu (osym.gov.tr), MEB DGS information sheet

Not affiliated with ÖSYM or the Republic of Türkiye.

## Generate questions

    python3 tools/gen_questions.py

## Gates

    flutter analyze   # zero issues
    flutter test

## RevenueCat keys
Public RevenueCat SDK keys (not secrets) are in `revenuecat.dart_defines.json`. Build with `flutter build ... --dart-define-from-file=revenuecat.dart_defines.json`; the code reads `RC_IOS_KEY` / `RC_ANDROID_KEY` via `String.fromEnvironment`. For CI, pass the same two values as dart-defines.
