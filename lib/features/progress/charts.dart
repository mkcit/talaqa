import 'dart:math' as math;

import 'package:assessment_engine/assessment_engine.dart';
import 'package:material_ui/material_ui.dart';

/// رسم راداري للأبعاد الستة على مقياس 1–5 (FR-33): الحالي ممتلئ، والبداية خط متقطع.
class RadarChart extends StatelessWidget {
  const RadarChart({super.key, required this.current, this.baseline, this.size = 280});
  final Map<Dimension, double> current;
  final Map<Dimension, double>? baseline;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelMedium!;
    return Semantics(
      label: [for (final d in Dimension.values) if (current[d] case final v?) '${d.labelAr} ${v.toStringAsFixed(1)}'].join('، '),
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _RadarPainter(current, baseline, scheme, style, Directionality.of(context))),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter(this.current, this.baseline, this.scheme, this.label, this.dir);
  final Map<Dimension, double> current;
  final Map<Dimension, double>? baseline;
  final ColorScheme scheme;
  final TextStyle label;
  final TextDirection dir;

  static const _min = 1.0, _max = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 38;
    final n = Dimension.values.length;
    Offset at(int i, double v) {
      final a = -math.pi / 2 + 2 * math.pi * i / n;
      final k = ((v - _min) / (_max - _min)).clamp(0.0, 1.0) * r;
      return c + Offset(math.cos(a) * k, math.sin(a) * k);
    }

    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..color = scheme.outlineVariant;
    for (var ring = 1; ring <= 4; ring++) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = at(i, _min + ring);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path..close(), grid);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(c, at(i, _max), grid);
      final tp = TextPainter(text: TextSpan(text: Dimension.values[i].labelAr, style: label), textDirection: dir)
        ..layout(maxWidth: 80);
      final p = at(i, _max + 0.55);
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }

    Path shape(Map<Dimension, double> v) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = at(i, v[Dimension.values[i]] ?? _min);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
    }

    if (baseline case final b? when b.isNotEmpty) {
      canvas.drawPath(
        shape(b),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = scheme.outline,
      );
    }
    if (current.isNotEmpty) {
      final s = shape(current);
      canvas.drawPath(s, Paint()..color = scheme.primary.withValues(alpha: 0.22));
      canvas.drawPath(
        s,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = scheme.primary,
      );
      for (var i = 0; i < n; i++) {
        if (current[Dimension.values[i]] case final v?) canvas.drawCircle(at(i, v), 4, Paint()..color = scheme.primary);
      }
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) => old.current != current || old.baseline != baseline || old.scheme != scheme;
}

/// منحنى المستوى الكلي عبر الأيام (FR-33)، مع خطوط حدود المراحل.
class LevelCurve extends StatelessWidget {
  const LevelCurve({super.key, required this.points, required this.stages, this.height = 180});
  final List<(DateTime, double)> points;
  final List<({String code, double min})> stages;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _CurvePainter(points, stages, Theme.of(context).colorScheme, Theme.of(context).textTheme.labelSmall!),
        ),
      );
}

class _CurvePainter extends CustomPainter {
  _CurvePainter(this.points, this.stages, this.scheme, this.label);
  final List<(DateTime, double)> points;
  final List<({String code, double min})> stages;
  final ColorScheme scheme;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final values = points.map((p) => p.$2);
    final lo = (values.reduce(math.min) - 0.3).floorToDouble().clamp(1.0, 5.0);
    final hi = (values.reduce(math.max) + 0.3).ceilToDouble().clamp(lo + 1, 5.0);
    const left = 40.0, bottom = 8.0, top = 8.0;
    final w = size.width - left - 8, h = size.height - top - bottom;
    double y(double v) => top + h * (1 - (v - lo) / (hi - lo));
    final t0 = points.first.$1, t1 = points.last.$1;
    final span = math.max(1, t1.difference(t0).inHours);
    double x(DateTime t) => points.length == 1 ? left + w / 2 : left + w * t.difference(t0).inHours / span;

    final grid = Paint()..color = scheme.outlineVariant;
    for (final s in stages.where((s) => s.min >= lo && s.min <= hi)) {
      canvas.drawLine(Offset(left, y(s.min)), Offset(left + w, y(s.min)), grid);
      // الأرقام والرموز من اليسار إلى اليمين أينما كانت الواجهة.
      final tp = TextPainter(text: TextSpan(text: s.code, style: label), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(0, y(s.min) - tp.height / 2));
    }
    final line = Paint()
      ..color = scheme.primary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (final (i, p) in points.indexed) {
      final o = Offset(x(p.$1), y(p.$2));
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      canvas.drawCircle(o, 3.5, Paint()..color = scheme.primary);
    }
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(_CurvePainter old) => old.points != points || old.scheme != scheme;
}
