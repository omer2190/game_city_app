import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../auth/controllers/auth_controller.dart';

/// Bottom sheet offering camera / gallery for the profile picture.
void showProfileImageSourcePicker(
  BuildContext context,
  AuthController authController,
) {
  _showPicker(
    context,
    title: 'تغيير الصورة الشخصية',
    onCamera: () => authController.uploadProfileImage(ImageSource.camera),
    onGallery: () => authController.uploadProfileImage(ImageSource.gallery),
  );
}

/// Bottom sheet offering camera / gallery for the profile cover.
void showProfileCoverSourcePicker(
  BuildContext context,
  AuthController authController,
) {
  _showPicker(
    context,
    title: 'تغيير صورة الغلاف',
    onCamera: () =>
        authController.uploadProfileBackgroundImage(ImageSource.camera),
    onGallery: () =>
        authController.uploadProfileBackgroundImage(ImageSource.gallery),
  );
}

void _showPicker(
  BuildContext context, {
  required String title,
  required VoidCallback onCamera,
  required VoidCallback onGallery,
}) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: cs.onSurface.withOpacity(0.1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: TextStyle(
              color: cs.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _option(
                context,
                icon: Icons.camera_alt_rounded,
                label: 'الكاميرا',
                onTap: () {
                  Get.back();
                  onCamera();
                },
              ),
              _option(
                context,
                icon: Icons.photo_library_rounded,
                label: 'المعرض',
                onTap: () {
                  Get.back();
                  onGallery();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    ),
  );
}

Widget _option(
  BuildContext context, {
  required IconData icon,
  required String label,
  required VoidCallback onTap,
}) {
  final cs = Theme.of(context).colorScheme;

  return GestureDetector(
    onTap: onTap,
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: cs.primary, size: 30),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: cs.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
