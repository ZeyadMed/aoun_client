import 'dart:io';

import 'package:aoun_client/core/enum/snack_bar_enum.dart';
import 'package:aoun_client/core/extensions/extensions.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

enum _ImageAction { camera, gallery, remove }

/// Optional client photo: tap to take / choose a picture, or remove it.
class ClientImageField extends StatelessWidget {
  const ClientImageField({
    super.key,
    required this.image,
    required this.onChanged,
  });

  final File? image;
  final ValueChanged<File?> onChanged;

  Future<void> _open(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final action = await showModalBottomSheet<_ImageAction>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _option(
              ctx,
              _ImageAction.camera,
              Icons.photo_camera_rounded,
              'auth.image_camera',
            ),
            _option(
              ctx,
              _ImageAction.gallery,
              Icons.photo_library_rounded,
              'auth.image_gallery',
            ),
            if (image != null)
              _option(
                ctx,
                _ImageAction.remove,
                Icons.delete_outline_rounded,
                'auth.image_remove',
                color: AppColors.error,
              ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
    if (action == null) return;
    if (action == _ImageAction.remove) {
      onChanged(null);
      return;
    }

    try {
      // Resized and re-encoded so the upload stays small.
      final picked = await ImagePicker().pickImage(
        source: action == _ImageAction.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked != null && context.mounted) onChanged(File(picked.path));
    } on PlatformException {
      // Permission denied, or no camera on this device.
      if (!context.mounted) return;
      context.showTopSnackBar(
        message: 'auth.image_pick_failed'.tr(),
        type: SnackBarType.error,
      );
    }
  }

  Widget _option(
    BuildContext context,
    _ImageAction action,
    IconData icon,
    String label, {
    Color? color,
  }) => ListTile(
    leading: Icon(icon, color: color ?? AppColors.mainAppColor),
    title: Text(label.tr(), style: AppTextTheme.body2.copyWith(color: color)),
    onTap: () => Navigator.of(context).pop(action),
  );

  @override
  Widget build(BuildContext context) {
    final size = 92.w;
    return Center(
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: () => _open(context),
        child: Padding(
          padding: EdgeInsets.all(6.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: size,
                height: size,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.mainLight,
                  shape: BoxShape.circle,
                ),
                child: image == null
                    ? Icon(
                        Icons.add_a_photo_rounded,
                        color: AppColors.mainAppColor,
                        size: 30.sp,
                      )
                    : Image.file(image!, fit: BoxFit.cover),
              ),
              SizedBox(height: 8.h),
              Text(
                (image == null ? 'auth.image_optional' : 'auth.image_change')
                    .tr(),
                style: AppTextTheme.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
