# App Store screenshots

Drop finished store screenshots here as:

    store/ios/screenshots/<locale>/<DISPLAY_TYPE>/01.png
    store/ios/screenshots/en-US/APP_IPHONE_67/01.png

`<locale>` is the App Store locale (`en-US`, `tr`, `ar-SA`). `<DISPLAY_TYPE>` is the
App Store Connect value for the device class, for example:

| Display type | Pixel size |
| --- | --- |
| `APP_IPHONE_67` | 1290 x 2796 |
| `APP_IPAD_PRO_3GEN_129` | 2048 x 2732 |

`tools/ios/asc_publish.py` replaces a set only when the folder holds PNGs, so leaving
this tree empty leaves the store's current images alone. Apple rejects a set whose
images are the wrong size, and the upload stops with that error rather than guessing.

The frames in `store/frames/apple/<lang>/` are device captures, not store images: they
carry no headline text and are the input to a screenshot build, not its output.
