import 'package:flutter/material.dart';

// Your own app name. Shown in the app bar and as the app title.
// (Also change the launcher label: android/app/src/main/AndroidManifest.xml -> android:label)
const String appName = 'Recipe Explorer';

// Shared by main.dart (reads it) and the Home screen (changes it).
final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.light);