import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class LegendItem extends StatelessWidget {
  final String title;
  final Color color;

  const LegendItem({required this.title, required this.color, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 6.w,
          backgroundColor: color,
        ),
        SizedBox(width: 6.w),
        Text(
          title,
          style: GoogleFonts.poppins(fontSize: 12.sp),
        ),
      ],
    );
  }
}
