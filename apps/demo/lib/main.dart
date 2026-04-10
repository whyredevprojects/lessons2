import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:data_mock/data_mock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Hive init
  final userState = await LocalUserStateDataSource.init();

  // 2. Run app with provider overrides
  runApp(
    ProviderScope(
      overrides: [
        contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
        userStateDataSourceProvider.overrideWithValue(userState),
      ],
      child: const DemoApp(),
    ),
  );
}

class DemoApp extends ConsumerWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Lecture App Demo',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      routerConfig: router,
    );
  }
}
