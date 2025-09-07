import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../features/call/data/models/my_call_model.dart';
import '../../features/call/presentation/pages/video.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static BuildContext? get context =>
      navigatorKey.currentState?.overlay?.context;

  static Future<dynamic> push(Widget page) {
    return navigatorKey.currentState!.push(
      CupertinoPageRoute(builder: (_) => page),
    );
  }

  static Future<dynamic> pushNamed(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamed(
      routeName,
      arguments: arguments,
    );
  }

  static Future<dynamic> pushReplacement(Widget page) {
    return navigatorKey.currentState!.pushReplacement(
      CupertinoPageRoute(builder: (_) => page),
    );
  }

  static Future<dynamic> pushReplacementNamed(String routeName,
      {Object? arguments}) {
    return navigatorKey.currentState!.pushReplacementNamed(
      routeName,
      arguments: arguments,
    );
  }

  static void pop() {
    return navigatorKey.currentState!.pop();
  }

  static void popUntil(String routeName) {
    return navigatorKey.currentState!.popUntil(
      (route) => route.settings.name == routeName,
    );
  }

  static void popWithResult<T>(T result) {
    return navigatorKey.currentState!.pop<T>(result);
  }

  static Future<dynamic> pushAndRemoveUntil(Widget page) {
    return navigatorKey.currentState!.pushAndRemoveUntil(
      CupertinoPageRoute(builder: (_) => page),
      (route) => false,
    );
  }

  static Future<dynamic> pushNamedAndRemoveUntil(String routeName,
      {Object? arguments}) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  static bool canPop() {
    return navigatorKey.currentState!.canPop();
  }

  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void showToast(String message) {
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  static void changeLanguage() {
    final context = navigatorKey.currentContext;
    if (context != null) {
      final newlocal = context.locale == const Locale('en')
          ? const Locale('ar')
          : const Locale('en');
      context.setLocale(newlocal);
    }
  }

  static Locale getCurrentLocale() {
    final context = navigatorKey.currentContext;
    if (context != null) {
      return context.locale;
    }
    // Fallback locale
    return const Locale('en', 'US');
  }

  // Guarded navigation to Video screen to avoid duplicates
  static bool _isNavigatingToVideo = false;
  static Future<void> navigateToVideoOnce(MyCallModel call) async {
    if (_isNavigatingToVideo) return;
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    _isNavigatingToVideo = true;
    try {
      await nav.push(CupertinoPageRoute(builder: (_) => Video(call: call)));
    } finally {
      _isNavigatingToVideo = false;
    }
  }
}

extension ContextExtension on BuildContext {
  void navigateToVideoCall(MyCallModel call) {
    Navigator.push(this,MaterialPageRoute(builder: (context) => Video(call: call)));
  }
}
