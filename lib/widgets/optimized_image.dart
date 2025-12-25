import 'package:flutter/widgets.dart';

/// Utility helpers to avoid decoding huge images into memory.
/// Usage:
/// - For Image widgets: Image(image: optimizedAsset(context, 'assets/...', width: 300), ...)
/// - For DecorationImage: image: optimizedNetwork(context, url, width: 300)

ImageProvider optimizedAsset(BuildContext context, String assetPath, {double? width, double? height, int maxPixels = 2048}) {
  final dpr = MediaQuery.of(context).devicePixelRatio;
  final targetWidthPx = ((width ?? MediaQuery.of(context).size.width) * dpr).clamp(1, maxPixels).toInt();
  final targetHeightPx = height != null ? ((height * dpr).clamp(1, maxPixels).toInt()) : null;
  return ResizeImage(AssetImage(assetPath), width: targetWidthPx, height: targetHeightPx);
}

ImageProvider optimizedNetwork(BuildContext context, String url, {double? width, double? height, int maxPixels = 2048}) {
  final dpr = MediaQuery.of(context).devicePixelRatio;
  final targetWidthPx = ((width ?? MediaQuery.of(context).size.width) * dpr).clamp(1, maxPixels).toInt();
  final targetHeightPx = height != null ? ((height * dpr).clamp(1, maxPixels).toInt()) : null;
  return ResizeImage(NetworkImage(url), width: targetWidthPx, height: targetHeightPx);
}

/// A convenience widget that picks the right optimized provider.
class OptimizedImage extends StatelessWidget {
  final String src;
  final bool network;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;

  const OptimizedImage.asset(this.src, {Key? key, this.width, this.height, this.fit = BoxFit.cover, this.alignment = Alignment.center})
      : network = false,
        super(key: key);

  const OptimizedImage.network(this.src, {Key? key, this.width, this.height, this.fit = BoxFit.cover, this.alignment = Alignment.center})
      : network = true,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = network ? optimizedNetwork(context, src, width: width, height: height) : optimizedAsset(context, src, width: width, height: height);
    return Image(
      image: provider,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
    );
  }
}
