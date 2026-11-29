import 'dart:math' as math;

import 'package:flutter/material.dart';

const ink = Color(0xFF173D32);
const forest = Color(0xFF184D3C);
const paper = Color(0xFFF7F4EB);
const cream = Color(0xFFFFE9AB);
const ochre = Color(0xFFF5C55C);
const muted = Color(0xFF57675C);
const rule = Color(0xFFD7DBCD);
const brick = Color(0xFFAB4B39);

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

  static void drawPot(Canvas c) {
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
    final mask = Path()
      ..moveTo(27, 60)
      ..cubicTo(39, 59, 57, 55, 72, 54)
      ..lineTo(71, 62)
      ..quadraticBezierTo(64, 72, 52, 64)
      ..quadraticBezierTo(46, 74, 35, 69)
      ..close();
    c.drawPath(mask, Paint()..color = ivory);
    c.drawPath(
      Path()
        ..moveTo(33, 62)
        ..lineTo(45, 61)
        ..quadraticBezierTo(41, 68, 33, 62)
        ..close(),
      body,
    );
    c.drawPath(
      Path()
        ..moveTo(56, 60)
        ..lineTo(67, 56.8)
        ..quadraticBezierTo(65, 64, 56, 60)
        ..close(),
      body,
    );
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

/// A fan of printed playing cards. Drawn in logical units to stay crisp at
/// every size, including when the layout changes from a phone to a tablet.
class DeckArt extends CustomPainter {
  const DeckArt();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 280, size.height / 216);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    final wash = Paint()
      ..color = const Color(0xFF3C6856)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    for (var r = 82.0; r < 145; r += 12) {
      canvas.drawCircle(Offset.zero, r, wash);
    }
    canvas.save();
    canvas.translate(46, 0);
    canvas.rotate(.29);
    _card(canvas, const Color(0xFFB9644E), const Color(0xFFFFCD96), false);
    canvas.restore();
    canvas.save();
    canvas.translate(-30, 1);
    canvas.rotate(-.22);
    _card(canvas, ochre, ink, true);
    canvas.restore();
    _star(canvas, const Offset(-115, -57), 9, cream);
    _star(canvas, const Offset(112, 44), 6, cream);
    _star(canvas, const Offset(91, -75), 4, ochre);
  }

  void _card(Canvas canvas, Color stock, Color print, bool face) {
    const bounds = Rect.fromLTWH(-52, -76, 104, 152);
    final outer = RRect.fromRectAndRadius(bounds, const Radius.circular(8));
    final border = Paint()
      ..color = print
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRRect(
      outer.shift(const Offset(4, 5)),
      Paint()..color = const Color(0x880F2C26),
    );
    canvas.drawRRect(outer, Paint()..color = stock);
    canvas.drawRRect(outer.deflate(5), border);
    canvas.drawRRect(outer.deflate(8), border..strokeWidth = .65);
    if (face) {
      for (var i = 0; i < 32; i++) {
        final a = math.pi * 2 * i / 32;
        final axis = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(
          Offset(axis.dx * 31, axis.dy * 24),
          Offset(axis.dx * 38, axis.dy * (i.isEven ? 49 : 41)),
          border..strokeWidth = 1.15,
        );
      }
      canvas.save();
      canvas.scale(.76);
      canvas.translate(-50, -50);
      JebenaIcon.drawPot(canvas);
      canvas.restore();
    } else {
      for (var y = -54; y <= 54; y += 18) {
        for (var x = -27; x <= 27; x += 18) {
          final tile = Path()
            ..moveTo(x.toDouble(), y - 6.0)
            ..relativeLineTo(6, 6)
            ..relativeLineTo(-6, 6)
            ..relativeLineTo(-6, -6)
            ..close();
          canvas.drawPath(tile, border);
        }
      }
    }
    _star(canvas, const Offset(-33, -55), 6, print);
    _star(canvas, const Offset(33, 55), 6, print);
  }

  void _star(Canvas canvas, Offset center, double r, Color color) {
    final p = Path()
      ..moveTo(center.dx, center.dy - r)
      ..relativeLineTo(r * .22, r * .72)
      ..relativeLineTo(r * .78, r * .28)
      ..relativeLineTo(-r * .78, r * .28)
      ..relativeLineTo(-r * .22, r * .72)
      ..relativeLineTo(-r * .22, -r * .72)
      ..relativeLineTo(-r * .78, -r * .28)
      ..relativeLineTo(r * .78, -r * .28)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(DeckArt oldDelegate) => false;
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction(this.label, this.icon, this.onPressed, {super.key});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      icon: Icon(icon, size: 21),
      label: Text(label, textAlign: TextAlign.center),
      style: FilledButton.styleFrom(
        backgroundColor: forest,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 54),
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'Noto Sans Ethiopic',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      onPressed: onPressed,
    ),
  );
}

/// A rounded progress bar that glides to each new value.
class AnimatedProgress extends StatelessWidget {
  const AnimatedProgress(this.value, {super.key});
  final double value;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: value),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutCubic,
    builder: (context, v, _) => LinearProgressIndicator(
      value: v,
      backgroundColor: rule,
      borderRadius: BorderRadius.circular(4),
      minHeight: 6,
    ),
  );
}
