import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'data/database.dart';
import 'data/repository.dart';
import 'data/seed.dart';
import 'services/reminder.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  Intl.defaultLocale = 'id_ID';

  final repo = Repository(AppDatabase());
  await seedIfEmpty(repo);

  final reminder = Reminder();
  try {
    await reminder.init();
    await reminder.reschedule(repo);
  } catch (e) {
    debugPrint('Reminder unavailable: $e');
  }

  // Rebuild the reminder schedule shortly after any data change
  // (e.g. skip today's reminder once an expense is recorded).
  Timer? debounce;
  repo.changes.listen((_) {
    debounce?.cancel();
    debounce = Timer(const Duration(seconds: 2), () => reminder.reschedule(repo).catchError((_) {}));
  });

  runApp(
    ProviderScope(
      overrides: [repositoryProvider.overrideWithValue(repo), reminderProvider.overrideWithValue(reminder)],
      child: const MonthlyFinanceApp(),
    ),
  );
}
