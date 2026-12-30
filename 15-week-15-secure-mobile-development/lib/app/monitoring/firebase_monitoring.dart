import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show FlutterError;

import '../../core/monitoring.dart';

class FirebaseMonitoring implements Monitoring {
  @override
  String get mode => 'Firebase (perlu verifikasi dashboard)';

  static Future<Monitoring> initialize() async {
    if (!const bool.fromEnvironment('ENABLE_FIREBASE')) {
      return LocalMonitoring();
    }
    try {
      await Firebase.initializeApp();
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
      FlutterError.onError = (details) {
        FirebaseCrashlytics.instance.recordError(
          StateError('flutter_error_redacted'),
          details.stack ?? StackTrace.current,
          fatal: true,
        );
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(
          StateError('unhandled_error_redacted'),
          stack,
          fatal: true,
        );
        return true;
      };
      return FirebaseMonitoring();
    } catch (_) {
      return LocalMonitoring();
    }
  }

  @override
  Future<void> feedbackSent() async {
    await FirebaseAnalytics.instance.logEvent(
      name: 'beta_feedback_sent',
      parameters: {'screen_name': 'home'},
    );
  }

  @override
  Future<void> recordTestError() async {
    await FirebaseCrashlytics.instance.recordError(
      StateError('beta_nonfatal_test'),
      StackTrace.current,
      fatal: false,
    );
  }
}
