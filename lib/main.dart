import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'core/state/time_entry_state.dart';
import 'ui/pages/dashboard_page.dart';
import 'data/storage/storage_resolver.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: 'assets/config/app.env');

  final storageService = createStorageService();
  final timeEntryProvider = TimeEntryProvider(storageService);
  await timeEntryProvider.loadData();

  runApp(
    ChangeNotifierProvider.value(
      value: timeEntryProvider,
      child: const TimeTrackerApp(),
    ),
  );
}

class TimeTrackerApp extends StatelessWidget {
  const TimeTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Time Tracking',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3E897E),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
