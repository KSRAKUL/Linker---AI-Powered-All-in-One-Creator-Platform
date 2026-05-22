import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_colors.dart';

/// Circular profile avatar with optional edit overlay.
class ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final VoidCallback? onEdit;
  final String? placeholder;

  const ProfileAvatar({
    super.key,
    this.imageUrl,
    this.radius = 48,
    this.onEdit,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.surfaceVariant,
          child: imageUrl != null && imageUrl!.isNotEmpty
              ? ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: imageUrl!,
                    width: radius * 2,
                    height: radius * 2,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Icon(
                      Icons.person,
                      size: radius,
                      color: AppColors.textTertiary,
                    ),
                    errorWidget: (_, __, ___) => Icon(
                      Icons.person,
                      size: radius,
                      color: AppColors.textTertiary,
                    ),
                  ),
                )
              : Text(
                  placeholder ?? '👤',
                  style: TextStyle(fontSize: radius * 0.7),
                ),
        ),
        if (onEdit != null)
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: onEdit,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: Icon(
                  Icons.camera_alt,
                  size: radius * 0.3,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
