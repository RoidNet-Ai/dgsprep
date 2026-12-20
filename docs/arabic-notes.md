# Arabic notes - DGS Prep

Read this before adding or changing an Arabic string in this app.

## What an audit found (20 December 2026)

Strings changed: 3 - 1 wrong name (a placeholder that shipped), 1 dropped
content, 1 in the support message.

1. `AppConfig.appNameAr` and `appNameEn` were both the repo slug, 'dgsprep'. The
   only place they are used is the prefilled WhatsApp message, so an Arabic
   reader tapping support sent "أنا قادم من تطبيق (dgsprep)" - the app introducing
   itself by its folder name. Now مراجعة امتحان DGS / DGS Hazırlık.
2. `aboutBody` said "عبر ستة أقسام" for "across six banks (Türkçe meaning,
   paragraph, verbal logic, core math, word problems, geometry)". The six topics
   are what the app sells and the Arabic did not name one of them. Now it does.
3. The fleet's support-message boilerplate: the adjective مخصصة stranded at the
   end of the sentence and أنا قادم من تطبيق a calque. Same sentence in at least
   six apps.

Nothing else was changed. This app's Arabic is careful where it matters: the exam
facts are all there (100 questions, 50 verbal and 50 quantitative, one 135-minute
session, reasoning rather than program knowledge), the sources paragraph names the
ÖSYM kılavuz sections and the date it was checked, the disclaimer says it is not
affiliated with ÖSYM or the Republic of Türkiye, and `unansweredNote` tells the
reader that blank answers count wrong.

## How much was looked at

One table, `lib/l10n/strings.dart`, keyed by string with en/ar/tr under each key:
120 keys, all read against the English. The Arabic outside it is app_config.dart
and the settings chrome; both read. The practice questions stay in Turkish on
purpose - the DGS is administered in Turkish, and the app says so - so there is no
Arabic content layer to sample.

Digits are Latin throughout the Arabic strings, matching the owner's rule of
15 December 2026.

## The three cross-string checks

One word for two things: none found. One thing with two names: none found -
القسم is the bank, الاختبار التجريبي الموقوت is the mock, التعليل is the rationale,
and the paywall uses the same three words as the practice screen. Register: MSA
throughout, no dialect.

## Gates

Run here: Flutter 3.50.3, `flutter analyze` no issues, `flutter test` 67 passed,
3 skipped. One flake worth knowing about: `offering_cancel_test.dart` ("a store
that never answers still answers the caller") failed once in a full run and
passed in isolation and on the next full run - it is a timing test, not a string
test, and it is not caused by this change.
