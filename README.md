# DGS Hazırlık: Dikey Geçiş

Exam prep for Türkiye's Dikey Geçiş Sınavı (DGS, vertical transfer exam),
run by ÖSYM for ön lisans graduates transferring to lisans programs.

- 183 original multiple-choice questions (none from real exams), each with a rationale
- Six banks: Türkçe meaning, paragraph, verbal logic, core math, word problems, geometry
- Exam structure per ÖSYM: one 150-minute session, 120 questions (60 verbal + 60 quantitative)
- Free Türkçe meaning bank (30 questions); Pro unlocks the rest + timed mock (50 q / 60 min)
- Offline-first, privacy: all data on-device; UI in English + Arabic, questions in Turkish
- Sources: ÖSYM DGS kılavuzu (osym.gov.tr), MEB DGS information sheet

Not affiliated with ÖSYM or the Republic of Türkiye.

## Generate questions

    python3 tools/gen_questions.py

## Gates

    flutter analyze   # zero issues
    flutter test
