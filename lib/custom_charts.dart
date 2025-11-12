
import 'package:custom_charts/custom_pie_charts.dart';
import 'package:flutter/material.dart';

class Score{
  late double value;
  late DateTime time;
  Score(this.value, this.time);
}

class CustomCharts extends StatefulWidget {
  final List<Score> scores;
  const CustomCharts({super.key, required this.scores});

  @override
  State<CustomCharts> createState() => _CustomChartsState();
}

const WeekDays = ["","Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

class _CustomChartsState extends State<CustomCharts> {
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
    return SizedBox(
      //height: 150,
      child: CustomPaint(
        painter: LineChartPainter(_X, _Y, _max, _min),
        child: Container(),
      ),
    );
  }
}

class LineChartPainter extends CustomPainter{
  final List<String> x;
  final List<double> y;
  final double max;
  final double min;

  LineChartPainter(this.x, this.y, this.max, this.min);

  final Color backgroundColor = Color(0xff1a1e23);
  final linePaint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;




  final labelStyle = TextStyle(color: Colors.white38, fontSize: 14);
  final xLabelStyle = TextStyle(color: Colors.white38, fontSize: 16, fontWeight: FontWeight.bold);
  static double border = 10.0;

  @override
  void paint(Canvas canvas, Size size) {

    final dotPaintFill = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill
      ..strokeWidth = 1.0;


    final clipRect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.clipRect(clipRect);
    canvas.drawPaint(Paint()..color = backgroundColor);

    // compute the drawable chart width and height
    final drawableHeight = size.height - 2.0 * border;
    final drawableWidth = size.width - 2.0 * border;
    final hd = drawableHeight / 5.0;
    final wd = drawableWidth / x.length.toDouble();

    final height = hd * 3.0;
    final width = drawableWidth;

    //escape if values are invalid
    if (height <= 0.0 || width <= 0.0) return;
    if (max - min <  1.0e-6) return;

    final hr = height / (max - min); // height per unit volume

    final left = border;
    final top = border;
    final c = Offset(left + wd / 2.0, top + height / 2.0);
    //_drawOutline(canvas, c, wd, height);

    final points = _computePoint(c, wd, height, hr);
    final path = _computePath(points);
    final labels = _computeLabels();
    canvas.drawPath(path, linePaint);
    _drawDataPoints(points, canvas, dotPaintFill);
    _drawLabels(canvas, labels, points, wd, top);

    // draw x labels
    final c1 = Offset(c.dx, top + 4.5 * hd);
    _drawXLabels(canvas, c1,  wd);


  }
  void _drawXLabels(Canvas canvas, Offset c, double wd) {
    x.forEach((xp) {
      drawTextCentered(canvas, c, xp, xLabelStyle, wd);
      c += Offset(wd, 0);
    });

  }
  void _drawLabels(Canvas canvas, List<String> labels, List<Offset> points, double wd, double top) {
    var i = 0;
    for (var label in labels) {
      final dp = points[i];
      final dy = (dp.dy - 15.0) < top ? 15.0 : -15.0;
      final ly = dp + Offset(0, dy);
      drawTextCentered(canvas, ly, label, labelStyle, wd);
      i++;
      //c += Offset(wd, 0);
    }
  }


  void _drawDataPoints(List<Offset> points, Canvas canvas,Paint dotPaintFill) {
    for (var p in points) {

      canvas.drawCircle(p, 5.0, dotPaintFill);
      canvas.drawCircle(p, 5.0, linePaint);
    }
  }

  List<String> _computeLabels() {
    return y.map((yp) => "${yp.toStringAsFixed(1)}").toList();

  }

  Path _computePath(List<Offset> points) {
    final path = Path();
    for(var i=0; i<points.length; i++) {
      final p = points[i];
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }

    }
    return path;
  }

  List<Offset> _computePoint(Offset c, double width, double height, double hr) {
    List<Offset> points = [];
    y.forEach((yp) {
      final yy = (yp - min) * hr;
      final dp = Offset(c.dx, c.dy - height/2.0 + yy);
      points.add(dp);
      c += Offset(width, 0);

    });
    return points;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }

  final Paint outlinePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0
    ..color = Colors.white;

  void _drawOutline(Canvas canvas, Offset c, double width, double height) {
    x.forEach((p) {
        final rect = Rect.fromCenter(center: c, width: width, height: height);
        canvas.drawRect(rect, outlinePaint);
        c += Offset(width, 0);
    });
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



}