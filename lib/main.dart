import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jong/utils/configure_web.dart';
import 'app.dart';
import 'utils/mock_data.dart';

Future<void> main() async {
  configureApp();
  
  WidgetsFlutterBinding.ensureInitialized();
  await MockData.seedIfEmpty();
  runApp(const ProviderScope(child: App()));
}
