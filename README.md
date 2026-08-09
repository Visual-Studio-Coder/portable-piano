# Portable Piano

![Portable Piano icon](Design/AppIcon-source.png)

Portable Piano is a small native macOS instrument. It opens as a floating glass panel without a standard title bar.

## Features

- Borderless floating glass interface
- Global show and hide shortcut
- Customizable piano-key layout and app shortcuts
- Searchable library of 70 General MIDI instruments
- Multiple octaves with mouse and computer-keyboard input
- Window and app-audio recording to MP4
- Menu bar access

## Download

1. Open the [latest release](https://github.com/Visual-Studio-Coder/portable-piano/releases/latest).
2. Download `Portable-Piano-1.0.dmg`.
3. Open the DMG and drag Portable Piano to the Applications folder.
4. Start Portable Piano from the Applications folder.

The ZIP file contains the same application without the DMG installer.

Version 1.0 has an ad-hoc signature. It does not have Apple Developer ID signing or notarization. macOS can block the first start. If this occurs, Control-click the application, select **Open**, and confirm the action. You can also approve the application in **System Settings > Privacy & Security**.

## Run it

1. Open `PortablePiano.xcodeproj` in Xcode 26 or later.
2. Select the **Portable Piano** scheme.
3. Press **Run**.
4. If macOS asks for Screen Recording access when you record, allow it in System Settings.

The app stays in the menu bar. Press **Command-Shift-P** from any app to show or hide the piano.

## Controls

- White keys: `A S D F G H J K L ;`
- Black keys: `W E T Y U O P`
- Octave: left and right arrow keys, or the controls in the panel
- Hide: Escape
- Record: choose **Record**, select an MP4 file, and play. Choose the red timer to stop.
- Find instruments: `Command-Shift-I`, then type an instrument name and press Return
- Change shortcuts: select the gear button in the piano header
- Change the piano key layout: select the gear button, then select **Piano Keys**

Recording uses ScreenCaptureKit. The MP4 contains only the piano window and the audio that the app produces.

## Requirements

- macOS 15 or later
- Xcode 26 or later for development

## Privacy

Portable Piano works locally. It does not include analytics, accounts, advertising, or network services. Screen Recording access is used only when you start an MP4 recording.

## License

Portable Piano is available under the MIT License. See [LICENSE](LICENSE).
