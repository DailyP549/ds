# AgriSmart Android

A Kotlin + Jetpack Compose starter application for a farmer assistant.

## Included
- Home dashboard and quick navigation
- Add and view crops (in-memory demo data)
- Mark farm tasks complete
- Weather screen (clearly labeled sample values)
- Crop health guidance form (not an AI diagnosis)
- Market price examples (not live prices)
- Add income and expense transactions
- Settings/profile placeholder

## Run
1. Install Android Studio (Hedgehog or newer recommended).
2. Open this folder as an existing Gradle project.
3. Allow Gradle to sync and install the required Android SDK (compileSdk 35).
4. Run the `app` configuration on an Android emulator or device.

## Important demo limitations
This is a runnable UI prototype. Crop, task, and finance data are held in memory and reset when the app process restarts. Weather and market figures are illustrative only. Disease guidance is rule-free general advice, not image-based AI diagnosis. Production use requires persistent storage, live weather/market data providers, secure accounts, and expert-reviewed crop diagnosis.
