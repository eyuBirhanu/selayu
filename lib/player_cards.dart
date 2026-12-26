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
          bounds.maxWidth < 260 ||
              MediaQuery.textScalerOf(context).scale(16) > 24
          ? 1
          : 2;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final (seat, label) in labels.indexed)
            Entrance(
              delay: Duration(milliseconds: 35 * math.min(seat, 12)),
              child: SizedBox(
                width: (bounds.maxWidth - 12 * (columns - 1)) / columns,
                child: _seat(context, seat, label),
              ),
            ),
        ],
      );
    },
  );

  Widget _seat(BuildContext context, int seat, String label) {
    final seen = viewed.contains(seat);
    return Chunky(
      key: ValueKey('seat-$seat'),
      onPressed: seen ? null : () => onPick(seat),
      outline: rule,
      radius: 22,
      minHeight: 124,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SeatBadge(seat, done: seen),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: heading(17, color: seen ? muted : ink),
          ),
          if (seen)
            Text(
              context.l10n.sealedCard,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: muted),
            ),
        ],
      ),
    );
  }
}

/// The private card. Flips in 3D between the mascot and the secret.
///
/// The secret is only built while it is turned towards the player. Spies and
/// word holders get the same layout and colors, so a glance from the side
/// gives nobody away.
class SpoilerCard extends StatelessWidget {
  const SpoilerCard({
    super.key,
    required this.revealed,
    required this.onTap,
    required this.cover,
    required this.title,
    required this.caption,
    required this.spy,
    this.category,
    this.animate = true,
  });

  /// False when the card must hide immediately, such as when the app leaves
  /// the foreground.
  final bool animate;
  final bool revealed;
  final Widget cover;
  final String title;
  final String caption;
  final String? category;
  final bool spy;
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
          child: GestureDetector(
            onTap: onTap,
            child: showFace ? _face() : cover,
          ),
        ),
      );
    },
  );

  Widget _face() {
    final category = this.category;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 270),
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [BoxShadow(color: forestEdge, offset: Offset(0, 7))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RolePot(spy: spy),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: heading(36, color: spy ? JebenaIcon.clay : ink),
          ),
          if (category != null) ...[
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: cream,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                child: Text(
                  category,
                  textAlign: TextAlign.center,
                  style: heading(15),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, fontSize: 16, height: 1.55),
          ),
        ],
      ),
    );
  }
}
