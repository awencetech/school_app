import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // Set up global error handling to prevent app crashes from unhandled exceptions
  FlutterError.onError = (FlutterErrorDetails details) {
    debugPrintStack(
      label: 'FLUTTER ERROR: ${details.exception}',
      stackTrace: details.stack,
    );
  };

  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
      runApp(const SchoolApp());
      unawaited(_initializeFirebase());
    },
    (Object error, StackTrace stackTrace) {
      debugPrint('UNHANDLED ASYNC ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);
    },
  );
}

Future<void> _initializeFirebase() async {
  try {
    final firebaseApp = await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 8));
    debugPrint(
      'Firebase initialized: projectId=${firebaseApp.options.projectId}, '
      'appId=${firebaseApp.options.appId}, authDomain=${firebaseApp.options.authDomain}',
    );
  } catch (error, stackTrace) {
    debugPrint('FIREBASE INITIALIZATION ERROR: ${error.runtimeType}: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}
