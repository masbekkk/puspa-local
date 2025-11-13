import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_flora_app/constants/app_theme.dart';
import 'package:local_flora_app/constants/routes.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

// Conditionally import webview web implementation only for web platform
// Temporarily disabled due to dart:js_interop compatibility issues
// import 'package:webview_flutter_web/webview_flutter_web.dart'
//     if (dart.library.html) 'package:webview_flutter_web/webview_flutter_web.dart';
// import 'package:webview_flutter/webview_flutter.dart'
//     show WebViewPlatform;

void main() {
  // Register web platform implementation for webview_flutter
  // Temporarily disabled - uncomment when web platform support is needed
  // if (kIsWeb) {
  //   WebViewPlatform.instance = WebWebViewPlatform();
  // }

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
      title: 'AR-PUSPA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: Routes.home,
      routes: AppRoutes.routes,
    );
  }
}
