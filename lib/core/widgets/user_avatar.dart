import 'dart:typed_data';

import 'package:exium_rx_app/core/config/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The user's photo, or else their initials on the brand's yellow to orange,
/// in a white ring.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.image, this.size = 36});

  /// Shows a person when null or empty.
  final String? name;
  final double size;

  /// The photo, shown instead of the initials.
  final Uint8List? image;

  /// The first letters of the first and last word: "Abdul Karim" is "AK".
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+'))
      ..removeWhere((w) => w.isEmpty);
    if (words.isEmpty) return '';
    final first = words.first.characters.first;
    if (words.length == 1) return first.toUpperCase();
    return (first + words.last.characters.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final initials = initialsOf(name ?? '');
    final ring = size * 0.06;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ring),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.logoOrange.withValues(alpha: 0.35),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.logoOrange],
          ),
        ),
        child: image != null
            ? ClipOval(
                child: Image.memory(
                  image!,
                  fit: BoxFit.cover,
                  width: size,
                  height: size,
                  // Decoded at the size it is shown, not the photo's
                  cacheWidth: (size * 3).round(),
                  gaplessPlayback: true,
                  semanticLabel: 'Profile photo',
                  errorBuilder: (context, _, _) => _initials(initials),
                ),
              )
            : _initials(initials),
      ),
    );
  }

  Widget _initials(String initials) => Center(
    child: initials.isEmpty
        ? Icon(Icons.person_rounded, size: size * 0.55, color: Colors.white)
        : Text(
            initials,
            // Stays inside the circle at any text size
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.38,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              height: 1,
            ),
          ),
  );
}
