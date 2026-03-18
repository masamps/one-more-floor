import 'package:flutter/material.dart';

import 'services/ad_service.dart';
import 'services/analytics_service.dart';
import 'services/purchase_service.dart';
import 'services/retention_service.dart';
import 'services/save_service.dart';
import 'ui/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final saveService = SaveService();
  await saveService.init();

  runApp(
    OneMoreFloorApp(
      saveService: saveService,
      adService: AdService(saveService: saveService),
      analyticsService: AnalyticsService(),
      purchaseService: PurchaseService(saveService: saveService),
      retentionService: RetentionService(saveService: saveService),
    ),
  );
}

class OneMoreFloorApp extends StatelessWidget {
  const OneMoreFloorApp({
    required this.saveService,
    required this.adService,
    required this.analyticsService,
    required this.purchaseService,
    required this.retentionService,
    super.key,
  });

  final SaveService saveService;
  final AdService adService;
  final AnalyticsService analyticsService;
  final PurchaseService purchaseService;
  final RetentionService retentionService;

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFF6F8FC);
    const ink = Color(0xFF162033);
    const accent = Color(0xFF84A8FF);
    final baseTheme = ThemeData.light();

    return MaterialApp(
      title: 'One More Floor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: surface,
        colorScheme: const ColorScheme.light(
          primary: accent,
          secondary: Color(0xFF9AD9C7),
          surface: Colors.white,
          onPrimary: Colors.white,
          onSecondary: ink,
          onSurface: ink,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          foregroundColor: ink,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            fontFamily: 'SF Pro Display',
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: ink,
            letterSpacing: -0.4,
          ),
        ),
        textTheme: baseTheme.textTheme
            .copyWith(
              headlineLarge: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.2,
                height: 0.96,
              ),
              headlineMedium: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                height: 0.98,
              ),
              titleLarge: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.45,
              ),
              titleMedium: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
              bodyLarge: const TextStyle(
                fontSize: 16,
                height: 1.45,
                letterSpacing: -0.1,
              ),
              bodyMedium: const TextStyle(fontSize: 14, height: 1.45),
              labelLarge: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.05,
              ),
            )
            .apply(
              bodyColor: ink,
              displayColor: ink,
              fontFamily: 'SF Pro Display',
            ),
        dividerColor: Colors.white.withValues(alpha: 0.35),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: accent,
          selectionColor: Color(0x3384A8FF),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: ZoomPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      home: HomeScreen(
        saveService: saveService,
        adService: adService,
        analyticsService: analyticsService,
        purchaseService: purchaseService,
        retentionService: retentionService,
      ),
    );
  }
}
