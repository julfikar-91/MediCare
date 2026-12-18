import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/pages/splash_page.dart';
import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const DrProApp());
}

/// Root widget for the DrPro Android application.
class DrProApp extends StatelessWidget {
  const DrProApp({super.key});

  @override
  Widget build(BuildContext context) {
    const SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: MaterialApp(
        title: 'NIRMANAKAYA HEALTCARE',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const FluidScrollBehavior(),
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.creamBackground,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.creamBackground,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            systemOverlayStyle: overlayStyle,
          ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryEmerald,
            primary: AppColors.primaryEmerald,
            secondary: AppColors.secondaryGreen,
            surface: AppColors.creamBackground,
            brightness: Brightness.light,
          ),
        ),
        home: const SplashPage(),
      ),
    );
  }
}
