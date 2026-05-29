import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class ImagenProducto extends StatelessWidget {
  final String? url;
  final double width;
  final double height;
  final double borderRadius;

  const ImagenProducto({
    super.key,
    this.url,
    this.width = double.infinity,
    this.height = 200,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: (url != null && url!.isNotEmpty)
          ? CachedNetworkImage(
              imageUrl: url!,
              memCacheWidth: (width >= 800 || !width.isFinite)
                  ? 400
                  : width.toInt() * 2,
              memCacheHeight: (height >= 800 || !height.isFinite)
                  ? 400
                  : height.toInt() * 2,
              width: width,
              height: height,
              fit: BoxFit.cover,
              placeholder: (_, _) => _shimmerPlaceholder(),
              errorWidget: (_, _, _) => _placeholder(),
            )
          : _placeholder(),
    );
  }

  Widget _shimmerPlaceholder() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFF0E6E0),
      highlightColor: const Color(0xFFFDF6F0),
      child: Container(width: width, height: height, color: Colors.white),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF0E6E0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎂', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 4),
            Text(
              'Sin imagen',
              style: TextStyle(fontSize: 12, color: const Color(0xFFC9A8E0)),
            ),
          ],
        ),
      ),
    );
  }
}
