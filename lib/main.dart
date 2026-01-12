import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:safety_checkin/core/router/app_router.dart';
import 'package:safety_checkin/core/theme/app_theme.dart';

// TODO: Import firebase_options sau khi setup Firebase
import 'package:safety_checkin/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // TODO: Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(
    const ProviderScope(
      child: SafetyCheckinApp(),
    ),
  );
}

class SafetyCheckinApp extends ConsumerWidget {
  const SafetyCheckinApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Safety Check-in',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
