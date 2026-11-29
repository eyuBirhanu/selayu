import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'language.dart';
import 'table_style.dart';

class PlayerCards extends StatelessWidget {
  const PlayerCards({
    super.key,
    required this.labels,
    required this.viewed,
    required this.onPick,
  });
  final List<String> labels;
  final Set<int> viewed;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final columns =
          bounds.maxWidth < 280 ||
              MediaQuery.textScalerOf(context).scale(16) > 24
          ? 1
          : 2;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final (seat, label) in labels.indexed)
            _Entrance(
              delay: Duration(milliseconds: 35 * math.min(seat, 12)),
              child: SizedBox(
                width: (bounds.maxWidth - 10 * (columns - 1)) / columns,
                child: OutlinedButton(
                  key: ValueKey('seat-$seat'),
                  onPressed: viewed.contains(seat) ? null : () => onPick(seat),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 88),
                    padding: const EdgeInsets.all(12),
                    backgroundColor: const Color(0xFFFFFAEC),
                    disabledBackgroundColor: const Color(0xFFE6E9DF),
                    foregroundColor: ink,
                    disabledForegroundColor: muted,
                    side: BorderSide(
                      color: viewed.contains(seat)
                          ? rule
                          : const Color(0xFFC7B990),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            viewed.contains(seat)
                                ? Icons.task_alt_rounded
                                : Icons.style_outlined,
                            size: 18,
                          ),
                          if (viewed.contains(seat)) ...[
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                context.l10n.sealedCard,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ] else ...[
                            const Spacer(),
                            const Icon(Icons.chevron_right_rounded, size: 18),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        style: heading(
                          16,
                          color: viewed.contains(seat) ? muted : ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Fades and lifts a child into place once, shortly after it first appears.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.delay, required this.child});
  final Duration delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const travel = Duration(milliseconds: 320);
    final total = travel + delay;
    final start = delay.inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// The private card. Flips in 3D between a patterned back and the secret face.
/// The face is only built while it is turned towards the player.
class SpoilerCard extends StatelessWidget {
  const SpoilerCard({
    super.key,
    required this.revealed,
    required this.onTap,
    required this.title,
    required this.caption,
    this.isSpy = false,
    this.animate = true,
  });

  /// False when the card must hide immediately, such as when the app leaves
  /// the foreground.
  final bool animate;
  final bool revealed;
  final String title;
  final String caption;
  final bool isSpy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: revealed ? 1 : 0),
    duration: animate ? const Duration(milliseconds: 520) : Duration.zero,
    curve: Curves.easeInOutCubic,
    builder: (context, turn, _) {
      final showFace = turn >= 0.5;
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0011)
          ..rotateY(math.pi * turn),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.rotationY(showFace ? math.pi : 0),
          child: _surface(context, showFace),
        ),
      );
    },
  );

  Widget _surface(BuildContext context, bool face) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33173D32),
          blurRadius: 24,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: Material(
      color: face && isSpy ? brick : forest,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: CustomPaint(
          painter: face ? null : const _CardCover(),
          child: Container(
            constraints: const BoxConstraints(minHeight: 320),
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x66FFE9AB)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (face) ...[
                  Icon(
                    isSpy ? Icons.theater_comedy_outlined : Icons.key_rounded,
                    color: cream,
                    size: 34,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: heading(32, color: cream),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    caption,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  const SizedBox(height: 22),
                ] else ...[
                  const JebenaMark(size: 72),
                  const SizedBox(height: 22),
                ],
                _Pill(
                  icon: face
                      ? Icons.visibility_off_outlined
                      : Icons.touch_app_outlined,
                  label: face ? context.l10n.hideCard : context.l10n.showCard,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: cream,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: ink, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(label, textAlign: TextAlign.center, style: heading(15)),
          ),
        ],
      ),
    ),
  );
}

class _CardCover extends CustomPainter {
  const _CardCover();
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0x184FCA9B)
      ..strokeWidth = 3;
    for (var x = -size.height; x < size.width; x += 14) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_CardCover oldDelegate) => false;
}
