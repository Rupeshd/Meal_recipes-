import 'package:flutter/material.dart';

import '../app_config.dart';

// About dialog: your name, student ID and photo (like the Name Card app).
// TODO: put your own photo in assets/profile.jpg, declare it in pubspec.yaml
// and change the name / student ID below.
void showAboutAppDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('About'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: Image.asset(
              'assets/profile.jpg',
              width: 96,
              height: 96,
              fit: BoxFit.cover,
              // Shows an icon until your photo is added.
              errorBuilder: (context, error, stackTrace) => const SizedBox(
                width: 96,
                height: 96,
                child: Icon(Icons.person, size: 56),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Dahal Rupesh',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Student ID: 2024591016'), // TODO: your real student ID
          const SizedBox(height: 4),
          const Text('Kyungsung University'),
          const SizedBox(height: 12),
          const Text(appName),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}