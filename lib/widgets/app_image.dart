import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

Uint8List? _dataImageBytes(String source) {
  final value = source.trim();
  if (!value.startsWith('data:image/')) return null;
  final comma = value.indexOf(',');
  if (comma == -1) return null;
  try {
    return base64Decode(value.substring(comma + 1));
  } on FormatException {
    return null;
  }
}

class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.source,
    required this.width,
    required this.height,
    this.fit = BoxFit.cover,
    required this.placeholder,
  });

  final String source;
  final double width;
  final double height;
  final BoxFit fit;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    final value = source.trim();
    if (value.isEmpty) return placeholder;

    final bytes = _dataImageBytes(value);
    if (bytes != null) {
      return Image.memory(bytes, width: width, height: height, fit: fit);
    }

    return Image.network(
      value,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return placeholder;
      },
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}

ImageProvider? appImageProvider(String source) {
  final value = source.trim();
  if (value.isEmpty) return null;

  final bytes = _dataImageBytes(value);
  if (bytes != null) return MemoryImage(bytes);

  return NetworkImage(value);
}
