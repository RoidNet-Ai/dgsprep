# Publishing to the App Store

Two workflows, in this order:

| Workflow | What it does |
| --- | --- |
| `.github/workflows/ios-build.yml` | builds a signed `.ipa` on a macOS runner and uploads it as the `ipa` artifact |
| `.github/workflows/ios_publish.yml` | takes that artifact and puts it, with the store copy, into App Store Connect |

`ios_publish.yml` runs by itself when `iOS build` finishes, and can be dispatched by
hand (`run_id` picks an older build run; `skip_build` publishes only text and images).

The work itself is `tools/ios/asc_publish.py`:

- **text** comes from `fastlane/metadata/ios/<locale>/*.txt`, the same file layout
  fastlane deliver uses: `description.txt`, `keywords.txt`, `support_url.txt`,
  `marketing_url.txt`, `promotional_text.txt`, `release_notes.txt` for the version,
  and `name.txt`, `subtitle.txt`, `privacy_url.txt` for the app info.
- **screenshots** come from `store/ios/screenshots/<locale>/<DISPLAY_TYPE>/*.png`,
  where `DISPLAY_TYPE` is an App Store Connect value such as `APP_IPHONE_67` or
  `APP_IPAD_PRO_3GEN_129`. A set is replaced only when that folder holds PNGs, so an
  empty tree leaves the store's existing images alone.
- **the build** is uploaded through Apple's build-upload API, waited for until it is
  `VALID`, and attached to the version whose number matches `version:` in `pubspec.yaml`.

It never submits for review, and it never answers a declaration on his behalf.

## Re-running is safe

- A build number App Store Connect already has is not uploaded again. The existing
  build is attached instead, and the log says so.
- Metadata that already matches is not written; a second run prints `metadata
  unchanged`.
- Screenshot sets are only touched when the repo holds files for them.

## Secrets

Already in the repo (Settings -> Secrets and variables -> Actions):

| Secret | Used by | What it is |
| --- | --- | --- |
| `IOS_KEY_A`, `IOS_KEY_B` | ios-build | the two halves of the Apple Distribution certificate's private key |
| `CERT_PEM_B64` | ios-build | that certificate, base64 |
| `PROFILE_B64` | ios-build | the App Store provisioning profile, base64 |
| `RC_IOS_KEY`, `ADMOB_*_IOS`, `ADMOB_APP_ID_IOS` | ios-build | RevenueCat public key and the AdMob ids baked into the build |

The one secret this needs and the repo does not have:

| Secret | What it is | Where to paste it |
| --- | --- | --- |
| `ASC_KEY_P8` | the App Store Connect API key (`.p8`), whole file including the `-----BEGIN PRIVATE KEY-----` and `-----END PRIVATE KEY-----` lines | GitHub -> the dgsprep repo -> Settings -> Secrets and variables -> Actions -> New repository secret, name `ASC_KEY_P8` |

The key id (`XNCL6YSP92`) and issuer id are not secret and are already in both
workflow files. The `.p8` itself must never be committed: the workflows read it from
the secret into the step environment and nothing writes it to disk in the workspace.

Until `ASC_KEY_P8` exists, `ios_publish.yml` stops on its first step with
`missing environment: ASC_KEY_P8`.

## What is not automated

- **Review submission.** Submitting a version is a separate decision and is done on
  purpose, not by a build.
- **The App Store screenshots that are already on the store** were never committed to
  this repo: `store/frames/apple/<lang>/` holds device-resolution frames, not the
  finished store images, and the files that produced the current sets are not in the
  tree. Put the finished PNGs in `store/ios/screenshots/` and the next publish will
  own them; until then the store keeps what it has.
- **Declarations** (age rating, content rights, pricing, export compliance) are
  answered once per app in App Store Connect, not per build.
