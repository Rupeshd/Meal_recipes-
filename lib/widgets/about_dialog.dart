import 'package:flutter/material.dart';

import '../app_config.dart';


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
              'images/profile.jpg',
              width: 96,
              height: 96,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const SizedBox(
                width: 96,
                height: 96,
                child: Icon(Icons.person, size: 56),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Dahal Ruepsh',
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