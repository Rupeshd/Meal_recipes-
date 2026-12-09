import 'package:flutter/material.dart';

const String appName = 'Recipe Explorer';

const Color seedColor = Color(0xFF14A38B);

final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.light);
