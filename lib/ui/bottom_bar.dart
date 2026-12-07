import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

class _Tab {
  const _Tab(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

const _tabs = [
  _Tab(Icons.home_outlined, Icons.home_rounded, 'Beranda'),
  _Tab(Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Riwayat'),
  _Tab(Icons.insights_outlined, Icons.insights_rounded, 'Laporan'),
  _Tab(Icons.tune_outlined, Icons.tune_rounded, 'Atur'),
];

/// Bottom bar with two tabs on each side and a gap in the middle for [RecordButton]
/// (mounted as the Scaffold's centre-docked FAB so all of it stays tappable).
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    Widget tab(int i) => Expanded(
      child: _TabButton(tab: _tabs[i], selected: i == currentIndex, onTap: () => onSelect(i)),
    );

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: dark ? 0.3 : 0.5)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.4 : 0.06),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              tab(0),
              tab(1),
              SizedBox(
                width: 84,
                child: Align(
                  alignment: const Alignment(0, 0.72),
                  child: Text(
                    'Catat',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              tab(2),
              tab(3),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.tab, required this.selected, required this.onTap});
  final _Tab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      label: tab.label,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: selected ? 56 : 40,
              height: 32,
              decoration: BoxDecoration(
                color: selected ? scheme.secondaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(selected ? tab.selectedIcon : tab.icon, color: color, size: 24),
            ),
            const SizedBox(height: 4),
            Text(
              tab.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round gradient button that sticks out above the bar.
class RecordButton extends StatefulWidget {
  const RecordButton({super.key, required this.onTap, this.size = 68, this.ringWidth = 5});
  final VoidCallback onTap;
  final double size;
  final double ringWidth;

  @override
  State<RecordButton> createState() => _RecordButtonState();
}

class _RecordButtonState extends State<RecordButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = brandGradient(scheme);
    return Tooltip(
      message: 'Catat pengeluaran',
      child: Semantics(
        button: true,
        label: 'Catat pengeluaran',
        child: GestureDetector(
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: () {
            HapticFeedback.mediumImpact();
            widget.onTap();
          },
          child: AnimatedScale(
            scale: _down ? 0.9 : 1,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                border: widget.ringWidth > 0 ? Border.all(color: scheme.surface, width: widget.ringWidth) : null,
                boxShadow: [
                  BoxShadow(color: colors.first.withValues(alpha: 0.35), blurRadius: 20, offset: const Offset(0, 6)),
                ],
              ),
              child: Icon(Icons.add_rounded, color: Colors.white, size: widget.size * 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// Side navigation for wide windows (tablets, foldables, landscape phones),
/// with the "Catat" button on top where the bottom bar has it in the middle.
class AppNavigationRail extends StatelessWidget {
  const AppNavigationRail({super.key, required this.currentIndex, required this.onSelect, required this.onRecord});

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final extended = MediaQuery.sizeOf(context).width >= 1100;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(
          right: BorderSide(color: scheme.outlineVariant.withValues(alpha: dark ? 0.3 : 0.5)),
        ),
      ),
      child: SafeArea(
        right: false,
        child: LayoutBuilder(
          // Scrolls when a landscape phone is too short for all destinations.
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: NavigationRail(
                  backgroundColor: Colors.transparent,
                  extended: extended,
                  minExtendedWidth: 200,
                  labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
                  groupAlignment: -0.6,
                  selectedIndex: currentIndex,
                  onDestinationSelected: onSelect,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        RecordButton(onTap: onRecord, size: 56, ringWidth: 0),
                        const SizedBox(height: 6),
                        Text(
                          'Catat',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  destinations: [
                    for (final t in _tabs)
                      NavigationRailDestination(
                        icon: Icon(t.icon),
                        selectedIcon: Icon(t.selectedIcon),
                        label: Text(t.label),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centre-docked, nudged down a little so the button sits deeper in the bar.
class RecordButtonLocation extends FloatingActionButtonLocation {
  const RecordButtonLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry g) {
    final base = FloatingActionButtonLocation.centerDocked.getOffset(g);
    return Offset(base.dx, base.dy + 6);
  }
}
