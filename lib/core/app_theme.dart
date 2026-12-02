import 'package:flutter/material.dart';

class AppTheme {
  static const Color orange = Color(0xFFF59E0B);
  static const Color orangeDark = Color(0xFFD97706);
  static const Color orangeLight = Color(0xFFFEF3C7);
  static const Color orangeBorder = Color(0xFFFBBF24);
  static const Color bgMain = Color(0xFFF8FAFC);
  static const Color borderColor = Color(0xFFE5E7EB);
  static const Color textMain = Color(0xFF111827);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textBrown = Color(0xFF92400E);

  static InputDecoration inputDecoration({
    String? hint,
    String? label,
    Widget? prefixIcon,
  }) {
    final displayLabel = label ?? hint;
    return InputDecoration(
      labelText: displayLabel,
      labelStyle: const TextStyle(fontSize: 14, color: textMuted),
      floatingLabelStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: orangeDark,
      ),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: orange, width: 1.5),
      ),
    );
  }
}
