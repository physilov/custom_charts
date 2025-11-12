import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'custom_charts.dart';

class CustomPieCharts extends StatefulWidget {
  final List<Score> scores;
  const CustomPieCharts({super.key, required this.scores});

  @override
  State<CustomPieCharts> createState() => _CustomPieChartsState();
}

class _CustomPieChartsState extends State<CustomPieCharts> {
  late double _max, _min;
  late List<double> _Y;
  late List<String> _X;

  @override
  void initState(){
    super.initState();
    var min = double.maxFinite;
    var max = -double.maxFinite;
    for (var p in widget.scores) {
      min = min > p.value ? p.value : min;
      max = max < p.value ? p.value : max;

    }
    setState(() {
      _max = max;
      _min = min;
      _Y = widget.scores.map((p) => p.value).toList();
      _X = widget.scores.map((p) => "${WeekDays[p.time.weekday]}\n${p.time.weekday}").toList();

    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: CustomPaint(
        painter: CustomPieChartPainter(_X, _Y, _max, _min),
        child: Container(),
      ),
    );
  }
}



class CustomPieChartPainter extends CustomPainter{
  final List<String> x;
  final List<double> y;
  final double max;
  final double min;

  CustomPieChartPainter(this.x, this.y, this.max, this.min);

  @override
  void paint(Canvas canvas, Size size) {
    // Don't draw if there's no data
    if (y.isEmpty) return;

    final double totalValue = y.reduce((sum, element) => sum + element);


    //Avoid division by zero
    if (totalValue <= 0) return;


    final center = Offset(size.width / 2.0, size.height / 2.0);
    final radius = (size.width < size.height ? size.width : size.height) / 2.0 * 0.8;

    final rect = Rect.fromCircle(center: center, radius: radius);

    double currentStartAngle = -math.pi / 2; // Start at the top

    // Create a list of colors to cycle through
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.black,
      Colors.yellow
    ];

    final labelStyle = TextStyle(color: Colors.black, fontSize: 14);

    for (int i = 0; i < y.length; i++) {
      final value = y[i];
      // 1. Calculate the sweep angle for this slice
      final sweepAngle = (value / totalValue) * 2 * math.pi;


      // Pick a color for the slice
      final slicePaint = Paint()..color = colors[i % colors.length];

      // Draw the arc
      canvas.drawArc(
        rect,
        currentStartAngle,
        sweepAngle,
        true,
        slicePaint,
      );

      // Update the start angle for the next slice
      currentStartAngle += sweepAngle;
      final labelAngle = currentStartAngle - (sweepAngle / 2);
      final labelRadius = radius * 1.20;

      final labelX = center.dx + labelRadius * math.cos(labelAngle);
      final labelY = center.dy + labelRadius * math.sin(labelAngle);
      final labelPosition = Offset(labelX, labelY);

      drawTextCentered(canvas, labelPosition, "Label", labelStyle, 50.0);
    }

  }

  TextPainter measureText(String s, TextStyle style, double maxWidth, TextAlign align) {
    final span = TextSpan(text: s, style: style);
    final tp = TextPainter(text: span, textAlign: align, textDirection: TextDirection.ltr);
    tp.layout(minWidth: 0, maxWidth: maxWidth);
    return tp;
  }

  Size drawTextCentered(Canvas canvas, Offset c, String text, TextStyle style, double width) {
    final tp = measureText(text, style, width, TextAlign.center);
    final pos = c + Offset(-tp.width / 2.0, -tp.height / 2.0);
    tp.paint(canvas, pos);
    return tp.size;

  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }


}