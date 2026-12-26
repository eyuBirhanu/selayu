import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const ink = Color(0xFF30253E);
const forest = Color(0xFF1F7A57);
const forestEdge = Color(0xFF155C40);
const mint = Color(0xFFE8F6EF);
const paper = Color(0xFFFFFFFF);
const gold = Color(0xFFFFC554);
const goldEdge = Color(0xFFDE9C22);
const cream = Color(0xFFFFF1CC);
const coral = Color(0xFFF0907B);
const muted = Color(0xFF6B6178);
const rule = Color(0xFFE6E0D4);

/// Seat colors. Each player keeps the same one for the whole round.
const seatColors = [gold, Color(0xFF7CC6A6), coral, Color(0xFFB9A5DB)];

/// Android 14 and older tint the status bar grey unless it is transparent.
const darkStatusBar = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
);
const lightStatusBar = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

TextStyle heading(double size, {Color color = ink}) => TextStyle(
  fontSize: size,
  fontWeight: FontWeight.w800,
  height: 1.3,
  color: color,
);

class JebenaMark extends StatelessWidget {
  const JebenaMark({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size / 4),
    child: CustomPaint(size: Size.square(size), painter: const JebenaIcon()),
  );
}

/// Master artwork shared by the launcher icon, lobby mark and playing card.
class JebenaIcon extends CustomPainter {
  const JebenaIcon();
  static const gold = Color(0xFFFFC554);
  static const plum = Color(0xFF30253E);
  static const ivory = Color(0xFFFFEFC8);
  static const clay = Color(0xFFC95B43);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = gold);
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    drawPot(canvas);
    canvas.restore();
  }

  /// [blink] closes the eyes and [lift] raises the lid, both from 0 to 1.
  /// Only the spy wears the mask.
  static void drawPot(
    Canvas c, {
    double blink = 0,
    double lift = 0,
    bool masked = true,
  }) {
    final body = Paint()..color = plum;
    final handle = Path()
      ..moveTo(58, 45)
      ..cubicTo(83, 27, 92, 56, 68, 66);
    c.drawPath(
      handle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round
        ..color = plum,
    );
    final pot = Path()
      ..moveTo(41, 25)
      ..lineTo(57, 23)
      ..cubicTo(54, 33, 55, 40, 62, 46)
      ..cubicTo(71, 52, 77, 60, 74, 70)
      ..cubicTo(72, 81, 62, 88, 49, 87)
      ..cubicTo(35, 86, 26, 78, 25, 67)
      ..cubicTo(24, 60, 26, 55, 29, 52)
      ..lineTo(13, 37)
      ..quadraticBezierTo(12, 35, 15, 35)
      ..lineTo(22, 36)
      ..lineTo(36, 46)
      ..cubicTo(46, 41, 46, 33, 41, 25)
      ..close();
    c.drawPath(pot, body);
    c.save();
    c.translate(49, 25 - lift * 4);
    c.rotate(lift * .16);
    c.translate(-49, -25);
    final lid = Path()
      ..moveTo(38, 25)
      ..quadraticBezierTo(38, 21, 45, 19)
      ..quadraticBezierTo(45, 13, 49, 13)
      ..quadraticBezierTo(53, 13, 53, 18)
      ..quadraticBezierTo(59, 18, 60, 22)
      ..lineTo(60, 24)
      ..lineTo(39, 27)
      ..close();
    c.drawPath(lid, body);
    c.drawLine(
      const Offset(40.5, 26),
      const Offset(58.5, 23.5),
      Paint()
        ..strokeWidth = 2
        ..color = gold,
    );
    c.restore();
    if (masked) {
      final mask = Path()
        ..moveTo(27, 60)
        ..cubicTo(39, 59, 57, 55, 72, 54)
        ..lineTo(71, 62)
        ..quadraticBezierTo(64, 72, 52, 64)
        ..quadraticBezierTo(46, 74, 35, 69)
        ..close();
      c.drawPath(mask, Paint()..color = ivory);
      void eye(Offset center, Path shape) {
        c.save();
        c.translate(center.dx, center.dy);
        c.scale(1, 1 - blink * .85);
        c.translate(-center.dx, -center.dy);
        c.drawPath(shape, body);
        c.restore();
      }

      eye(
        const Offset(39, 63),
        Path()
          ..moveTo(33, 62)
          ..lineTo(45, 61)
          ..quadraticBezierTo(41, 68, 33, 62)
          ..close(),
      );
      eye(
        const Offset(61, 60),
        Path()
          ..moveTo(56, 60)
          ..lineTo(67, 56.8)
          ..quadraticBezierTo(65, 64, 56, 60)
          ..close(),
      );
    } else {
      for (final eye in const [Offset(41, 63), Offset(60, 61)]) {
        c.drawCircle(eye, 5, Paint()..color = ivory);
        c.drawCircle(eye + const Offset(.6, .4), 2.4, body);
      }
    }
    c.drawPath(
      Path()
        ..moveTo(38, 78)
        ..quadraticBezierTo(48, 84, 58, 79),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.2
        ..color = clay,
    );
  }

  @override
  bool shouldRepaint(JebenaIcon oldDelegate) => false;
}

/// The jebena spy. It blinks and hops now and then, and when tapped.
/// The picture on a secret card: masked for the spy, plain for everyone else.
/// Both have the same size and outline, so the others can't tell from afar.
class RolePot extends StatelessWidget {
  const RolePot({super.key, required this.spy});
  final bool spy;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size.square(120),
      painter: _RolePotPainter(spy),
    ),
  );
}

class _RolePotPainter extends CustomPainter {
  const _RolePotPainter(this.spy);
  final bool spy;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    JebenaIcon.drawPot(canvas, masked: spy);
  }

  @override
  bool shouldRepaint(_RolePotPainter oldDelegate) => oldDelegate.spy != spy;
}

class Mascot extends StatefulWidget {
  const Mascot({
    super.key,
    this.size = 190,
    this.tilt = 0,
    this.shadow = const Color(0xFFEADFC4),
  });
  final double size;
  final double tilt;
  final Color shadow;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  late final Timer _idle;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    // Short, spaced-out moves instead of a constant loop spare the battery.
    _idle = Timer.periodic(const Duration(milliseconds: 3600), (_) => _hop());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
  }

  void _hop() {
    if (_still || !TickerMode.getValuesNotifier(context).value.enabled) return;
    _motion.forward(from: 0);
  }

  @override
  void dispose() {
    _idle.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: GestureDetector(
      onTap: _hop,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _MascotPainter(_motion, widget.tilt, widget.shadow),
        ),
      ),
    ),
  );
}

class _MascotPainter extends CustomPainter {
  const _MascotPainter(this.motion, this.tilt, this.shadow)
    : super(repaint: motion);
  final Animation<double> motion;
  final double tilt;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final t = motion.value;
    final arc = math.sin(math.pi * t);
    canvas.scale(size.width / 90, size.height / 90);
    canvas.translate(-6, -7);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(50, 92),
        width: 48 - arc * 10,
        height: 5,
      ),
      Paint()..color = shadow,
    );
    canvas.translate(50, 88 - arc * 5);
    canvas.rotate(tilt + math.sin(math.pi * 2 * t) * .045);
    canvas.translate(-50, -88);
    final blink = (1 - (t - .5).abs() / .16).clamp(0.0, 1.0);
    JebenaIcon.drawPot(canvas, blink: blink, lift: arc);
  }

  @override
  bool shouldRepaint(_MascotPainter old) =>
      old.tilt != tilt || old.shadow != shadow;
}

/// A soft button that sits on a solid edge and sinks onto it when pressed.
class Chunky extends StatefulWidget {
  const Chunky({
    super.key,
    required this.onPressed,
    required this.child,
    this.face = paper,
    this.edge = rule,
    this.outline,
    this.foreground = ink,
    this.radius = 18,
    this.minHeight = 48,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  });
  final VoidCallback? onPressed;
  final Widget child;
  final Color face;
  final Color edge;
  final Color? outline;
  final Color foreground;
  final double radius;
  final double minHeight;
  final EdgeInsets padding;

  @override
  State<Chunky> createState() => _ChunkyState();
}

class _ChunkyState extends State<Chunky> {
  static const _depth = 4.0;
  bool _down = false;

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final sunk = enabled && _down;
    final outline = widget.outline;
    return Listener(
      onPointerDown: (_) => _press(true),
      onPointerMove: (event) {
        if (event.delta.distance > 3) _press(false);
      },
      onPointerUp: (_) => _press(false),
      onPointerCancel: (_) => _press(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        margin: EdgeInsets.only(top: sunk ? _depth : 0),
        padding: EdgeInsets.only(bottom: sunk ? 0 : _depth),
        decoration: BoxDecoration(
          color: enabled ? widget.edge : const Color(0xFFDCD6CB),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
        child: FilledButton(
          onPressed: widget.onPressed,
          style: FilledButton.styleFrom(
            elevation: 0,
            backgroundColor: widget.face,
            foregroundColor: widget.foreground,
            disabledBackgroundColor: const Color(0xFFF1EDE5),
            disabledForegroundColor: const Color(0xFF8A8296),
            minimumSize: Size(0, widget.minHeight - _depth),
            padding: widget.padding,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(widget.radius),
              side: outline == null
                  ? BorderSide.none
                  : BorderSide(color: outline, width: 2),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Noto Sans Ethiopic',
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// The one main action of a screen.
class PrimaryAction extends StatelessWidget {
  const PrimaryAction(
    this.label,
    this.onPressed, {
    super.key,
    this.warm = false,
  });
  final String label;
  final VoidCallback? onPressed;

  /// Gold instead of green, for the start button and green screens.
  final bool warm;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Chunky(
      onPressed: onPressed,
      face: warm ? gold : forest,
      edge: warm ? goldEdge : forestEdge,
      foreground: warm ? ink : Colors.white,
      minHeight: 62,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
      ),
    ),
  );
}

/// The numbered circle that stands for a player.
class SeatBadge extends StatelessWidget {
  const SeatBadge(this.seat, {super.key, this.done = false});
  final int seat;
  final bool done;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 21,
    backgroundColor: done ? rule : seatColors[seat % seatColors.length],
    child: done
        ? const Icon(Icons.check_rounded, color: muted)
        : Text(
            '${seat + 1}',
            textScaler: TextScaler.noScaling,
            style: heading(17),
          ),
  );
}

/// What the mascot is saying.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        decoration: BoxDecoration(
          color: paper,
          border: Border.all(color: rule, width: 2),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(text, textAlign: TextAlign.center, style: heading(23)),
      ),
      Transform.translate(
        offset: const Offset(0, -2),
        child: const CustomPaint(size: Size(24, 13), painter: _BubbleTail()),
      ),
    ],
  );
}

class _BubbleTail extends CustomPainter {
  const _BubbleTail();

  @override
  void paint(Canvas canvas, Size size) {
    final tail = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0);
    canvas.drawPath(tail, Paint()..color = paper);
    canvas.drawPath(
      tail,
      Paint()
        ..color = rule
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_BubbleTail oldDelegate) => false;
}

/// A thick progress bar that glides to each new value.
class AnimatedProgress extends StatelessWidget {
  const AnimatedProgress(this.value, {super.key, this.label});
  final double value;
  final String? label;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: value),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutCubic,
    builder: (context, v, _) => LinearProgressIndicator(
      value: v,
      semanticsLabel: label,
      color: gold,
      backgroundColor: const Color(0x1F30253E),
      borderRadius: BorderRadius.circular(8),
      minHeight: 15,
    ),
  );
}

/// A single burst of paper confetti behind a winning result.
class Confetti extends StatelessWidget {
  const Confetti({super.key});

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 2200),
            builder: (context, t, _) =>
                CustomPaint(painter: _ConfettiPainter(t), size: Size.infinite),
          ),
        );
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(this.t);
  final double t;
  static const _colors = [forest, paper, coral, Color(0xFFB9A5DB)];

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final random = math.Random(7);
    for (var i = 0; i < 44; i++) {
      final x = random.nextDouble() * size.width;
      final speed = .7 + random.nextDouble() * .6;
      final sway = math.sin(t * 9 + i) * 14;
      canvas.save();
      canvas.translate(
        x + sway,
        size.height * 1.15 * t * speed - 40 - random.nextDouble() * 120,
      );
      canvas.rotate(t * 8 * speed + i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-5, -7, 10, 14),
          const Radius.circular(3),
        ),
        Paint()..color = _colors[i % _colors.length],
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// Centers its child, and scrolls when the child is taller than the screen.
/// New content fades and rises in.
class CenteredScroll extends StatelessWidget {
  const CenteredScroll({super.key, required this.child, this.top = false});
  final Widget child;
  final bool top;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: bounds.maxHeight,
          minWidth: bounds.maxWidth,
        ),
        child: Align(
          alignment: top ? Alignment.topCenter : Alignment.center,
          child: Entrance(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Fades and lifts a child into place once, shortly after it first appears.
class Entrance extends StatelessWidget {
  const Entrance({super.key, this.delay = Duration.zero, required this.child});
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
