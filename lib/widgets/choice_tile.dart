import 'package:material_ui/material_ui.dart';

/// One answer option: letter badge + text. Large tap target, clear colours.
/// [state]: 0 idle, 1 correct, 2 wrong, 3 dimmed (answered, not chosen).
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.letter,
    required this.text,
    required this.onTap,
    this.state = 0,
  });

  final String letter;
  final String text;
  final VoidCallback? onTap;
  final int state;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (Color bg, Color border, Color badge, Color badgeFg, IconData? icon) =
        switch (state) {
      // Pale fills need a dark ink in BOTH themes: using onSurface made the
      // text unreadable in dark mode (light text on pale green/red).
      1 => (const Color(0xFFE6F4EA), const Color(0xFF1E7B3A), const Color(0xFF1E7B3A), Colors.white, Icons.check_rounded),
      2 => (const Color(0xFFFDECEA), const Color(0xFFB3261E), const Color(0xFFB3261E), Colors.white, Icons.close_rounded),
      3 => (cs.surface, cs.outlineVariant, cs.surfaceContainerHighest, cs.onSurfaceVariant, null),
      _ => (cs.surface, cs.outlineVariant, cs.primaryContainer, cs.onPrimaryContainer, null),
    };
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border, width: state == 1 || state == 2 ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: badge,
                child: icon != null
                    ? Icon(icon, size: 20, color: badgeFg)
                    : Text(letter,
                        style: TextStyle(
                            color: badgeFg, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 12),
              Expanded(
                // The label keeps its own direction (the options are Turkish
                // and their numbers are Latin), but it hugs the badge: a row
                // laid out right-to-left put a bare number at the far edge,
                // a chip-width away from the letter it belongs to.
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(text,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                        fontSize: 16,
                        height: 1.35,
                        color: switch (state) {
                          1 || 2 => const Color(0xFF1B1B1B),
                          3 => cs.onSurfaceVariant,
                          _ => cs.onSurface,
                        })),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
