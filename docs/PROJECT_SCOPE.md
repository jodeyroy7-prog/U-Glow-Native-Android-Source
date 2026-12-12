# U-Glow Native Android App

This repository is intended to become a standalone Android application for Samsung Galaxy devices. The final app must not be a website or a WebView wrapper.

## Main areas

- Home: live capsule preview, charging state, media activity, and quick controls.
- Appearance: capsule size, position, colors, animation presets, and separate One UI-inspired and U-Glow themes.
- Permissions: clear status and launchers for overlay, notification access, and notification permission.
- Effects: original charging animations inspired by classic Galaxy eras, decorative screen-wake effects, and an AOD-inspired in-app preview.
- Advanced: battery-conscious animation scheduling, reduced redraws, and background behavior controls.

## Platform integrations

- Infinity-U style floating capsule using Android's application overlay permission.
- Battery and charging state from Android battery broadcasts.
- Media information through user-approved notification listener or media-session access.
- Explicit, transparent permission requests. No password capture or private text inspection.

## Important Android limitations

- A normal third-party app cannot read whether fingerprint authentication itself succeeded. Decorative effects may respond to supported screen wake or unlock-state events only.
- A normal app cannot replace Samsung's secure Always On Display or draw over every secure lock screen.
- Overlay and background execution behavior is controlled by Android and may vary by OS version and device settings.

## Performance goals

Keep the app suitable for budget hardware: avoid continuous polling, heavy blur, unnecessary redraws, and animations when the overlay is not visible. Any overlay has some resource cost; the app must not claim zero impact.

## Build target

Produce a real Android APK from the native Flutter Android project, with Android-side Kotlin services for system integrations where required. Do not treat a web prototype as the finished app.
