import 'package:flutter/material.dart';

// Image.network that shows a placeholder icon instead of crashing
// when the URL is empty or the image cannot be loaded.
class SafeImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  const SafeImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.black12,
      child: const Icon(Icons.restaurant, color: Colors.black38),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder();
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _placeholder(),
    );
  }
}