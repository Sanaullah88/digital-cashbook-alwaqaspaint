import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed; // Changed to nullable
  final String? tooltip; // Added tooltip parameter
  final double? width;
  final double? height;

  const CustomActionButton({
    super.key,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.tooltip, // Added
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 40.w,
      height: height ?? 30.h,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: IconButton(
        icon: Icon(icon, size: 16.w, color: color),
        onPressed: onPressed,
        padding: EdgeInsets.all(8.w),
        splashRadius: 20.r,
        tooltip: tooltip, // Pass tooltip to IconButton
      ),
    );
  }
}
