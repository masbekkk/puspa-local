import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_flora_app/constants/app_theme.dart';
import 'package:local_flora_app/constants/routes.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

// Conditionally import webview web implementation only for web platform
import 'package:webview_flutter_web/webview_flutter_web.dart'
    if (dart.library.html) 'package:webview_flutter_web/webview_flutter_web.dart';
import 'package:webview_flutter/webview_flutter.dart'
    show WebViewPlatform;

void main() {
  // Register web platform implementation for webview_flutter
  // This must be called before runApp() when running on web platform
  if (kIsWeb) {
    // Set the web implementation directly
    // WebWebViewPlatform is only available when compiling for web (dart.library.html)
    WebViewPlatform.instance = WebWebViewPlatform();
  }

  runApp(
    const ProviderScope(
      child: LocalFloraApp(),
    ),
  );
}

class LocalFloraApp extends StatelessWidget {
  const LocalFloraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Local Flora Learning',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: Routes.home,
      routes: AppRoutes.routes,
    );
  }
}
