import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

// Shows a food or restaurant photo. Shows a soft orange box when there is none.
// Small photos fill their box (a little is cut). Big photos use wholePhoto,
// so nothing is cut.
class FoodImage extends StatelessWidget {
  const FoodImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.iconSize = 40,
    this.wholePhoto = false,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final double borderRadius;
  final double iconSize;

  // True: the whole photo shows, with a soft blurred copy behind it.
  final bool wholePhoto;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: imageUrl.isEmpty ? _defaultBox() : _photo(),
      ),
    );
  }

  Widget _photo() {
    if (wholePhoto) {
      return WholePhoto(
        image: NetworkImage(imageUrl),
        fallback: _defaultBox(),
      );
    }
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      // Show the default box while loading and if the link is broken.
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : _defaultBox(),
      errorBuilder: (context, error, stackTrace) => _defaultBox(),
    );
  }

  Widget _defaultBox() {
    return ColoredBox(
      color: AppTheme.brandOrange.withValues(alpha: 0.12),
      child: Center(
        child: Icon(
          Icons.fastfood_rounded,
          size: iconSize,
          color: AppTheme.brandOrange,
        ),
      ),
    );
  }
}

// The whole photo, never cut, in the middle of its box. A soft blurred
// copy of the same photo fills the empty sides, so there are no plain bars.
class WholePhoto extends StatelessWidget {
  const WholePhoto({
    super.key,
    required this.image,
    required this.fallback,
    this.photoKey,
  });

  static const double blur = 18;

  final ImageProvider image;

  // Shown while loading and if the photo is broken.
  final Widget fallback;

  // Goes on the sharp photo, so tests can find it.
  final Key? photoKey;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Its own layer, so scrolling does not redraw the blur.
        RepaintBoundary(
          child: ClipRect(
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: Image(
                key: const Key('whole-photo-blur'),
                image: image,
                fit: BoxFit.cover,
                // Only the sharp photo shows the fallback, so it shows once.
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        // Softens the blur, so the sharp photo stands out.
        const ColoredBox(color: Color(0x33FFFFFF)),
        Image(
          key: photoKey,
          image: image,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : fallback,
          errorBuilder: (context, error, stackTrace) => fallback,
        ),
      ],
    );
  }
}