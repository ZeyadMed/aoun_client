import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Round client photo. [fallback] (e.g. the name's first letter) is shown
/// when there is no photo, while it loads, and if it fails to load.
class ClientPhoto extends StatelessWidget {
  const ClientPhoto({
    super.key,
    required this.imageUrl,
    required this.size,
    required this.fallback,
  });

  final String? imageUrl;
  final double size;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final centered = Center(child: fallback);
    return SizedBox.square(
      dimension: size,
      child: url == null || url.isEmpty
          ? centered
          : ClipOval(
              child: CachedNetworkImage(
                imageUrl: url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                placeholder: (_, _) => centered,
                errorWidget: (_, _, _) => centered,
              ),
            ),
    );
  }
}
