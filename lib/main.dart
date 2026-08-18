import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'app/config/app_config.dart';
import 'app/config/environment.dart';
import 'core/storage/local_storage_service.dart';
import 'features/auth/presentation/providers/test_account_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize App Configuration (Defaulting to Dev environment)
  AppConfig.initialize(Environment.dev);

  // Initialize Local Storage
  final localStorageService = await LocalStorageService.init();

  runApp(
    ProviderScope(
      overrides: [
        localStorageServiceProvider.overrideWithValue(localStorageService),
      ],
      child: const HRMSApp(),
    ),
  );
}
