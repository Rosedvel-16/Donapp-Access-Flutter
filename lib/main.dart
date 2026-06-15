import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'router/app_router.dart';
import 'services/app_state.dart';
import 'services/notification_service.dart';
import 'services/preferences_service.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  await PreferencesService.instance.init();
  await NotificationService.instance.init();
  AppState.instance.checkVencimientosProximos();

  runApp(const DonappAccessApp());
}

class DonappAccessApp extends StatelessWidget {
  const DonappAccessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PreferencesService.instance,
      builder: (context, _) {
        final prefs = PreferencesService.instance;
        final theme = prefs.highContrast ? AppTheme.highContrast : AppTheme.dark;

        return MaterialApp.router(
          title: 'Donapp Access',
          debugShowCheckedModeBanner: false,
          theme: theme,
          routerConfig: appRouter,
          builder: (context, child) {
            return ListenableBuilder(
              listenable: AppState.instance,
              builder: (context, _) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(prefs.fontScale),
                  ),
                  child: Semantics(
                    label: prefs.talkback ? 'Donapp Access — lector activo' : null,
                    child: ColoredBox(
                      color: prefs.highContrast ? Colors.black : AppColors.bg,
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
