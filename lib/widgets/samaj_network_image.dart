import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../core/constants/app_colors.dart';

/// Displays URL-based images (Google Drive / Cloudinary) with caching & shimmer.
/// No Firebase Storage required.
class SamajNetworkImage extends StatelessWidget {
  const SamajNetworkImage({
    super.key,
    required this.imageUrl,
    this.height = 180,
    this.width = double.infinity,
    this.borderRadius = 14,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.image_outlined,
  });

  final String imageUrl;
  final double height;
  final double width;
  final double borderRadius;
  final BoxFit fit;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) {
      return _fallbackBox();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: CachedNetworkImage(
        imageUrl: trimmed,
        height: height,
        width: width,
        fit: fit,
        placeholder: (_, __) => Shimmer.fromColors(
          baseColor: AppColors.softTint,
          highlightColor: Colors.white,
          child: Container(height: height, width: width, color: Colors.white),
        ),
        errorWidget: (_, __, ___) => _fallbackBox(),
      ),
    );
  }

  Widget _fallbackBox() {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.softTint,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(fallbackIcon, size: 42, color: AppColors.secondaryMaroon),
    );
  }
}
