import 'package:material_ui/material_ui.dart';

/// Material 3 window-size breakpoints.
/// Below [compactMaxWidth] the app uses the phone layout (bottom bar);
/// at or above it, a navigation rail and a centred content column.
const compactMaxWidth = 600.0;

/// Widest a page's content may grow on tablets, foldables and landscape phones,
/// so lists and forms keep a comfortable reading width.
const contentMaxWidth = 720.0;

/// Largest text scale honoured: keeps very large system font settings
/// from breaking the bars and cards while still enlarging text a lot.
const maxTextScale = 1.4;

bool isWideLayout(BuildContext context) => MediaQuery.sizeOf(context).width >= compactMaxWidth;

/// Centres a page and caps its width on wide windows; a no-op on phones in portrait.
class ResponsiveFrame extends StatelessWidget {
  const ResponsiveFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth <= contentMaxWidth) return child;
      return ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: contentMaxWidth),
            child: child,
          ),
        ),
      );
    },
  );
}
