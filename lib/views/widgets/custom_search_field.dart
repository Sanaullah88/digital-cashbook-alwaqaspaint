import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomSearchField extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final FocusNode? focusNode;
  final String hintText;
  final VoidCallback? onClear;

  const CustomSearchField({
    Key? key,
    required this.controller,
    this.focusNode,
    required this.onChanged,
    this.hintText = "Search by name...",
    this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300, width: 1),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: TextField(
          focusNode: focusNode,
          controller: controller,
          onChanged: onChanged,
          style: TextStyle(fontSize: 14.sp),
          decoration: InputDecoration(
            contentPadding:
                EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            hintText: hintText,
            hintStyle: TextStyle(fontSize: 14.sp, color: Colors.grey),
            border: InputBorder.none,
            suffixIcon: controller.text.isNotEmpty && onClear != null
                ? IconButton(
                    icon: Icon(Icons.close, color: Colors.grey),
                    onPressed: () {
                      controller.clear();
                      onClear!();
                    },
                  )
                : Icon(Icons.search, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
