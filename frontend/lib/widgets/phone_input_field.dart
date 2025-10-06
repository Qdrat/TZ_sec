import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utils/app_colors.dart';

class PhoneInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;

  const PhoneInputField({
    Key? key,
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        
        SizedBox(height: 8.h),
        
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            PhoneNumberFormatter(),
          ],
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Container(
              width: 56.w,
              padding: EdgeInsets.only(left: 16.w, right: 8.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '🇷🇺',
                    style: TextStyle(fontSize: 18.sp),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    '+7',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            prefixIconConstraints: BoxConstraints(minWidth: 56.w),
          ),
        ),
      ],
    );
  }
}

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    
    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }
    
    // Убираем все символы кроме цифр
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    
    // Ограничиваем до 10 цифр (без +7)
    final limitedDigits = digitsOnly.length > 10 
        ? digitsOnly.substring(0, 10) 
        : digitsOnly;
    
    String formatted = '';
    
    if (limitedDigits.isNotEmpty) {
      formatted = '+7 ';
      
      if (limitedDigits.length >= 1) {
        formatted += limitedDigits.substring(0, 1);
      }
      if (limitedDigits.length >= 2) {
        formatted += limitedDigits.substring(1, 2);
      }
      if (limitedDigits.length >= 3) {
        formatted += limitedDigits.substring(2, 3);
      }
      if (limitedDigits.length >= 4) {
        formatted += ' ' + limitedDigits.substring(3, 4);
      }
      if (limitedDigits.length >= 5) {
        formatted += limitedDigits.substring(4, 5);
      }
      if (limitedDigits.length >= 6) {
        formatted += limitedDigits.substring(5, 6);
      }
      if (limitedDigits.length >= 7) {
        formatted += '-' + limitedDigits.substring(6, 7);
      }
      if (limitedDigits.length >= 8) {
        formatted += limitedDigits.substring(7, 8);
      }
      if (limitedDigits.length >= 9) {
        formatted += '-' + limitedDigits.substring(8, 9);
      }
      if (limitedDigits.length >= 10) {
        formatted += limitedDigits.substring(9, 10);
      }
    }
    
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
