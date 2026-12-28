import 'package:flutter/material.dart';

import 'app.dart';
import 'services/database_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final databaseService = PronivaDatabaseService();
  final appState = AppState(storageService: databaseService);
  await appState.initialize();

  runApp(PronivaApp(appState: appState));
}
