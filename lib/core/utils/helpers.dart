import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';

/// General-purpose helpers.
class Helpers {
  Helpers._();

  /// Show a floating snackbar.
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.textPrimary,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// Format a DateTime to readable string.
  static String formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  /// Format number with K/M suffix.
  static String formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }

  /// Get responsive padding based on screen width.
  static EdgeInsets responsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return const EdgeInsets.symmetric(horizontal: 200);
    if (width > 800) return const EdgeInsets.symmetric(horizontal: 80);
    return const EdgeInsets.symmetric(horizontal: 20);
  }

  /// Check if screen is mobile-width.
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  /// Check if screen is tablet-width.
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;

  /// Map icon name string to IconData.
  static IconData getIconData(String iconName) {
    const iconMap = <String, IconData>{
      'language': Icons.language,
      'camera_alt': Icons.camera_alt,
      'tag': Icons.tag,
      'play_circle': Icons.play_circle,
      'work': Icons.work,
      'code': Icons.code,
      'music_note': Icons.music_note,
      'email': Icons.email,
      'phone': Icons.phone,
      'location_on': Icons.location_on,
      'shopping_bag': Icons.shopping_bag,
      'article': Icons.article,
      'podcasts': Icons.podcasts,
      'forum': Icons.forum,
      'headphones': Icons.headphones,
      'link': Icons.link,
    };
    return iconMap[iconName] ?? Icons.link;
  }
}
