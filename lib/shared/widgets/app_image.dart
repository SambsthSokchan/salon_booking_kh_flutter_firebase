import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Displays an image from either a network URL or a `data:image/...;base64,...` URI.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.src,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String src;
  final BoxFit fit;
  final double? width;
  final double? height;

  Widget _fallback() => Container(
        width: width,
        height: height,
        color: AppColors.primarySoft,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_outlined,
          color: AppColors.onPrimarySoft,
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (src.startsWith('data:')) {
      final commaIdx = src.indexOf(',');
      if (commaIdx != -1) {
        try {
          final bytes = base64Decode(src.substring(commaIdx + 1));
          return Image.memory(
            bytes,
            fit: fit,
            width: width,
            height: height,
            errorBuilder: (_, _, _) => _fallback(),
          );
        } catch (_) {
          return _fallback();
        }
      }
    }
    return Image.network(
      src,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, _, _) => _fallback(),
    );
  }
}
