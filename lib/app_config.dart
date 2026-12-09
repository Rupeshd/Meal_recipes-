import 'package:flutter/material.dart';

// Your own app name. Shown in the app bar and as the app title.
// (Also change the launcher label: android/app/src/main/AndroidManifest.xml -> android:label)
const String appName = 'Recipe Explorer';

// The main brand color (teal). The whole color scheme is generated from it.
// Try Color(0xFFD84315) (orange) or Color(0xFF1565C0) (blue) to change the look.
const Color seedColor = Color(0xFF14A38B);

// Shared by main.dart (reads it) and the Home screen (changes it).
final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.light);