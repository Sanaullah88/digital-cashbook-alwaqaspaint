import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomText extends StatelessWidget {
  final String text;
  final double? fontsize;
  final FontWeight? fontWeight;
  final Color? textColor;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextDecoration? decoration;
  final TextDirection? textDirection;
  final double? letterSpacing;
  final String? fontFamily;
  final bool? softWrap;

  const CustomText({
    super.key,
    required this.text,
    this.fontsize = 16.0,
    this.fontWeight,
    this.textColor,
    this.textAlign,
    this.maxLines,
    this.decoration,
    this.letterSpacing,
    this.fontFamily,
    this.softWrap,
    this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: fontsize,
        fontWeight: fontWeight,
        color: textColor,
        letterSpacing: letterSpacing,
        decoration: decoration,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      textDirection: textDirection,
      softWrap: softWrap,
    );
  }
}
