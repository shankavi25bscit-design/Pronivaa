import 'package:flutter/material.dart';

import 'app.dart';
import 'services/storage_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = SharedPreferencesStorageService();
  final appState = AppState(storageService: storageService);
  await appState.initialize();

  runApp(PronivaApp(appState: appState));
}
