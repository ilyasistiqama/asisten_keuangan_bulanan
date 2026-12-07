import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repository.dart';
import '../state/providers.dart';
import '../ui/responsive.dart';
import '../ui/splash.dart';
import 'router.dart';
import 'theme.dart';

class MonthlyFinanceApp extends ConsumerStatefulWidget {
  const MonthlyFinanceApp({super.key});

  @override
  ConsumerState<MonthlyFinanceApp> createState() => _MonthlyFinanceAppState();
}

class _MonthlyFinanceAppState extends ConsumerState<MonthlyFinanceApp> {
  final _router = createRouter();
  final _light = buildTheme(Brightness.light);
  final _dark = buildTheme(Brightness.dark);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Asisten Keuangan Bulanan',
    debugShowCheckedModeBanner: false,
    theme: _light,
    darkTheme: _dark,
    themeMode: themeModeFrom(ref.watch(settingProvider(SettingKey.themeMode)).value),
    locale: const Locale('id'),
    supportedLocales: const [Locale('id'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: _router,
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      child: LockGate(child: child ?? const SizedBox.shrink()),
    ),
  );
}

/// Covers the app with a lock screen when the app lock is enabled: on start,
/// and after the app has been in the background for more than a minute
/// (short trips to the share sheet or file picker don't re-lock).
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> {
  static const _relockAfter = Duration(minutes: 1);

  bool _locked = true;
  bool _checked = false;
  bool _authenticating = false;
  DateTime? _hiddenAt;
  late final AppLifecycleListener _lifecycle;

  /// Holds the native splash on screen until the Flutter splash logo is decoded,
  /// so the hand-off never shows an empty frame.
  bool _firstFrameDeferred = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.deferFirstFrame();
    _lifecycle = AppLifecycleListener(
      onHide: () => _hiddenAt = DateTime.now(),
      onShow: () {
        final at = _hiddenAt;
        if (at != null && DateTime.now().difference(at) > _relockAfter) _lockIfEnabled();
      },
    );
    _lockIfEnabled();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_firstFrameDeferred) {
      precacheImage(
        splashLogo,
        context,
      ).timeout(const Duration(seconds: 1), onTimeout: () {}).whenComplete(_allowFirstFrame);
    }
  }

  void _allowFirstFrame() {
    if (!_firstFrameDeferred) return;
    _firstFrameDeferred = false;
    WidgetsBinding.instance.allowFirstFrame();
  }

  @override
  void dispose() {
    _allowFirstFrame();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _lockIfEnabled() async {
    final enabled = await ref.read(repositoryProvider).getSetting(SettingKey.lockEnabled) == 'true';
    if (!mounted) return;
    setState(() {
      _checked = true;
      _locked = enabled;
    });
    if (enabled) _unlock();
  }

  Future<void> _unlock() async {
    if (_authenticating) return;
    _authenticating = true;
    final ok = await ref.read(appLockProvider).authenticate();
    _authenticating = false;
    if (ok && mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 400),
    switchInCurve: Curves.easeOut,
    // The app is laid out underneath, and the splash fades away above it.
    layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [?current, ...previous]),
    child: _checked ? KeyedSubtree(key: const ValueKey('app'), child: _app(context)) : const BrandSplash(),
  );

  /// The lock screen sits over the app in the same Stack either way,
  /// so locking and unlocking never rebuilds the pages underneath.
  Widget _app(BuildContext context) => Stack(
    children: [
      widget.child,
      if (_locked)
        Positioned.fill(
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline, size: 56, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 16),
                  const Text('Asisten Keuangan terkunci'),
                  const SizedBox(height: 24),
                  FilledButton.icon(onPressed: _unlock, icon: const Icon(Icons.fingerprint), label: const Text('Buka')),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
