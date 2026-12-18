import 'package:material_ui/material_ui.dart';

/// Refined production healthcare color palette.
abstract final class AppColors {
  static const Color primaryEmerald = Color(0xFF0866E8);
  static const Color secondaryGreen = Color(0xFF3B82F6);
  static const Color successGreen = Color(0xFF16A36A);
  static const Color lightMint = Color(0xFFEAF2FE);
  static const Color lightMintEnd = Color(0xFFD5E6FD);
  static const Color creamBackground = Color(0xFFF4F7FC);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color darkText = Color(0xFF101B33);
  static const Color secondaryText = Color(0xFF718096);
  static const Color border = Color(0xFFE4EAF3);

  static const LinearGradient lightGreenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFFFFFFFF), Color(0xFFEAF2FE)],
  );

  static const LinearGradient creamMintGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFFFFFFFF), Color(0xFFF1F5FB)],
  );
}
