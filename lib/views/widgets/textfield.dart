import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AuthTextfield extends StatelessWidget {
  final TextInputType keyboardType;
  final String labelText;
  final bool obsureText;
  final IconData icon;
  final double iconSize;
  final double labelSize;
  final double fontSize;
  final TextEditingController controller; // Accept a controller

  AuthTextfield({
    required this.keyboardType,
    required this.labelText,
    required this.obsureText,
    required this.icon,
    required this.iconSize,
    required this.labelSize,
    required this.fontSize,
    required this.controller, // Make controller required
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller, // Use the controller
      textAlign: TextAlign.start,
      textInputAction: TextInputAction.none,
      keyboardType: keyboardType,
      obscureText: obsureText,
      style: GoogleFonts.poppins(color: Colors.black, fontSize: fontSize),
      decoration: InputDecoration(
        fillColor: const Color(0xffE7E7F2),
        filled: true,
        prefixIcon: Icon(
          icon,
          size: iconSize,
        ),
        label: Text(labelText),
        labelStyle:
            GoogleFonts.poppins(color: Colors.black, fontSize: labelSize),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
