import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:thunghiem1/controllers/auth_notifier.dart';
import 'package:thunghiem1/features/herbal_garden/state/herbal_garden_state.dart';
import 'package:thunghiem1/screens/shell/main_shell.dart';
import 'package:thunghiem1/theme/app_theme.dart';
import 'package:thunghiem1/theme/theme_notifier.dart';

final GlobalKey<ScaffoldMessengerState> globalSnackbarKey =
    GlobalKey<ScaffoldMessengerState>();
final GlobalKey<NavigatorState> globalNavigatorKey =
    GlobalKey<NavigatorState>();

class PlantVisionApp extends StatelessWidget {
  const PlantVisionApp({super.key, required this.themeNotifier});

  final ThemeNotifier themeNotifier;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // AuthNotifier is created here once; its init() is called via
        // the lazy:false flag so the token check happens immediately.
        ChangeNotifierProvider<AuthNotifier>(
          create: (_) => AuthNotifier()..init(),
        ),
        // Vườn Dược Liệu — state dùng chung cho màn hình vườn & chi tiết cây.
        ChangeNotifierProvider<HerbalGardenController>(
          create: (_) => HerbalGardenController(),
        ),
      ],
      child: ListenableBuilder(
        listenable: themeNotifier,
        builder: (context, _) {
          final brightness = _resolveBrightness(themeNotifier.themeMode);
          final isDark = brightness == Brightness.dark;

          final overlayStyle = SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: isDark
                ? Brightness.light
                : Brightness.dark,
            statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          );

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: overlayStyle,
            child: ThemeScope(
              notifier: themeNotifier,
              child: MaterialApp(
                scaffoldMessengerKey: globalSnackbarKey,
                navigatorKey: globalNavigatorKey,
                debugShowCheckedModeBanner: false,
                locale: themeNotifier.locale,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeNotifier.themeMode,
                builder: (context, child) {
                  final mediaQuery = MediaQuery.of(context);
                  return MediaQuery(
                    data: mediaQuery.copyWith(
                      textScaler: TextScaler.linear(themeNotifier.fontScale),
                    ),
                    child: child ?? const SizedBox.shrink(),
                  );
                },
                home: MainShell(key: MainShell.shellKey),
              ),
            ),
          );
        },
      ),
    );
  }

  Brightness _resolveBrightness(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return Brightness.dark;
      case ThemeMode.light:
        return Brightness.light;
      case ThemeMode.system:
        return WidgetsBinding.instance.platformDispatcher.platformBrightness;
    }
  }
}

class ThemeScope extends InheritedWidget {
  const ThemeScope({super.key, required this.notifier, required super.child});

  final ThemeNotifier notifier;

  static ThemeNotifier of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'ThemeScope not found in widget tree');
    return scope!.notifier;
  }

  @override
  bool updateShouldNotify(ThemeScope oldWidget) {
    return notifier != oldWidget.notifier;
  }
}
