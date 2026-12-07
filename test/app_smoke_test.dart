import 'package:asisten_keuangan_bulanan/app/app.dart';
import 'package:asisten_keuangan_bulanan/data/database.dart';
import 'package:asisten_keuangan_bulanan/data/repository.dart';
import 'package:asisten_keuangan_bulanan/data/seed.dart';
import 'package:asisten_keuangan_bulanan/services/reminder.dart';
import 'package:asisten_keuangan_bulanan/state/providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    Intl.defaultLocale = 'id_ID';
  });

  Future<Repository> pumpApp(
    WidgetTester tester, {
    bool showTips = false,
    Size size = const Size(412, 915),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final repo = Repository(AppDatabase(NativeDatabase.memory()));
    await tester.runAsync(() => seedDemo(repo));
    if (!showTips) await tester.runAsync(() => repo.setSetting('tip_dismissed_home_intro', 'true'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repo), reminderProvider.overrideWithValue(Reminder())],
        child: const MonthlyFinanceApp(),
      ),
    );
    // Let drift streams deliver their first values and entrance animations finish.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(repo.db.close);
    });
    return repo;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('home shows the seeded running cycle', (tester) async {
    await pumpApp(tester);
    expect(find.textContaining('Hari ke-'), findsOneWidget);
    expect(find.text('Sisa uang pengeluaran'), findsOneWidget);
    expect(find.text('Rp2.071.000'), findsWidgets);
    expect(find.text('Bensin'), findsOneWidget);
    expect(find.text('Dana mengendap'), findsOneWidget);
  });

  testWidgets('expense form opens from the Catat button', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Catat pengeluaran'));
    await settle(tester);
    expect(find.text('Catat pengeluaran'), findsOneWidget);
    expect(find.text('Simpan & tambah lagi'), findsOneWidget);
  });

  testWidgets('all tabs render', (tester) async {
    await pumpApp(tester);
    for (final tab in ['Riwayat', 'Laporan', 'Atur']) {
      await tester.tap(find.text(tab).last);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: tab);
    }
    expect(find.text('Kelompok & pos anggaran'), findsOneWidget);
  });

  testWidgets('payday wizard opens after the info dialog', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Gajian'));
    await settle(tester);
    expect(find.text('Mulai Gajian?'), findsOneWidget);
    await tester.tap(find.text('Mulai'));
    await settle(tester);
    expect(find.text('Rekap siklus sekarang'), findsOneWidget);
  });

  testWidgets('theme can be switched to dark from settings', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Atur').last);
    await settle(tester);
    await tester.tap(find.text('Gelap'));
    await settle(tester);
    expect(Theme.of(tester.element(find.text('Kelompok & pos anggaran'))).brightness, Brightness.dark);
  });

  testWidgets('help button opens the help sheet', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Bantuan').first);
    await settle(tester);
    expect(find.text('Cara pakai Beranda'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);
    expect(find.text('Cara pakai Beranda'), findsNothing);
  });

  group('responsive layout', () {
    Future<void> visitAllTabs(WidgetTester tester) async {
      for (final tab in ['Riwayat', 'Laporan', 'Atur', 'Beranda']) {
        await tester.tap(find.text(tab).last);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: tab);
      }
    }

    testWidgets('small phone with large text uses the bottom bar without overflow', (tester) async {
      await pumpApp(tester, size: const Size(320, 640), textScale: 1.5);
      expect(find.byType(NavigationRail), findsNothing);
      await visitAllTabs(tester);
    });

    testWidgets('tablet uses a navigation rail and a centred column', (tester) async {
      await pumpApp(tester, size: const Size(1024, 1366));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.getSize(find.byType(ListView).first).width, lessThanOrEqualTo(720));
      await visitAllTabs(tester);
      await tester.tap(find.byTooltip('Catat pengeluaran'));
      await settle(tester);
      expect(find.text('Simpan & tambah lagi'), findsOneWidget);
    });

    testWidgets('landscape phone uses the rail and stays usable', (tester) async {
      await pumpApp(tester, size: const Size(915, 412));
      expect(find.byType(NavigationRail), findsOneWidget);
      await visitAllTabs(tester);
    });
  });
}
