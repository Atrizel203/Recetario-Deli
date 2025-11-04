import 'package:device_preview/device_preview.dart' show DevicePreview;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hotreload/core/router/app_router.dart';
import 'package:hotreload/core/theme/app_theme.dart';
import 'package:provider/provider.dart';

import 'core/application/app_state.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final appRouter = AppRouter(appState: appState);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Recetario',
      routerConfig: appRouter.router,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
    );
  }
}
