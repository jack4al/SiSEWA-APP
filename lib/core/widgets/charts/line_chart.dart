import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class LineDataPoint {
  final String label;
  final double value;

  const LineDataPoint({required this.label, required this.value});
}

class LineChartWidget extends StatefulWidget {
  final List<LineDataPoint> data;
  final String title;
  final String? subtitle;
  final double height;
  final String Function(double)? valueFormatter;

  const LineChartWidget({
    super.key,
    required this.data,
    required this.title,
    this.subtitle,
    this.height = 280,
    this.valueFormatter,
  });

  @override
  State<LineChartWidget> createState() => _LineChartWidgetState();
}

class _LineChartWidgetState extends State<LineChartWidget> {
  int? _hoveredIndex;

  String _formatCurrency(double val) {
    if (widget.valueFormatter != null) return widget.valueFormatter!(val);
    if (val >= 1000000) {
      return 'Rp ${(val / 1000000).toStringAsFixed(1)}jt';
    } else if (val >= 1000) {
      return 'Rp ${(val / 1000).toStringAsFixed(0)}rb';
    }
    return 'Rp ${val.toInt()}';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return _buildEmpty();
    }

    final totalKas = widget.data.fold<double>(0, (sum, d) => sum + d.value);
    final maxValue = widget.data.map((e) => e.value).fold<double>(0, math.max);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (widget.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.trending_up_rounded, size: 14, color: AppColors.success),
                    const SizedBox(width: 4),
                    Text(
                      _formatCurrency(totalKas),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Chart Canvas
          SizedBox(
            height: widget.height - 90,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    // Canvas with curved line & area gradient
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight - 24),
                      painter: _LineChartPainter(
                        data: widget.data,
                        maxValue: maxValue > 0 ? maxValue * 1.15 : 100000,
                        hoveredIndex: _hoveredIndex,
                      ),
                    ),
                    // Invisible interaction regions
                    Row(
                      children: List.generate(widget.data.length, (idx) {
                        final item = widget.data[idx];
                        final isHovered = _hoveredIndex == idx;

                        return Expanded(
                          child: MouseRegion(
                            onEnter: (_) => setState(() => _hoveredIndex = idx),
                            onExit: (_) => setState(() => _hoveredIndex = null),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Tooltip popup on hover
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 150),
                                  opacity: isHovered ? 1.0 : 0.0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.textPrimary,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _formatCurrency(item.value),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                // Month Label at bottom
                                Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isHovered ? FontWeight.w700 : FontWeight.w500,
                                    color: isHovered ? AppColors.superAdminPrimary : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: Text(
          'Belum ada data kas masuk untuk grafik',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<LineDataPoint> data;
  final double maxValue;
  final int? hoveredIndex;

  _LineChartPainter({
    required this.data,
    required this.maxValue,
    this.hoveredIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    // Draw horizontal dashed grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFFF3F4F6)
      ..strokeWidth = 1.0;

    for (int i = 0; i <= 3; i++) {
      final y = size.height * (i / 3.0);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = <Offset>[];
    final stepX = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = size.height - (data[i].value / maxValue * size.height).clamp(0.0, size.height);
      points.add(Offset(x, y));
    }

    // Path for line
    final path = Path();
    path.moveTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      path.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, p1.dx, p1.dy);
    }

    // Gradient Area under curve
    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.superAdminPrimary.withValues(alpha: 0.28),
          AppColors.superAdminPrimary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Stroke line
    final linePaint = Paint()
      ..color = AppColors.superAdminPrimary
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, linePaint);

    // Dots on points
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      final isHovered = hoveredIndex == i;

      final dotBg = Paint()
        ..color = isHovered ? AppColors.superAdminPrimary : Colors.white
        ..style = PaintingStyle.fill;

      final dotBorder = Paint()
        ..color = AppColors.superAdminPrimary
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;

      canvas.drawCircle(pt, isHovered ? 6 : 4, dotBg);
      canvas.drawCircle(pt, isHovered ? 6 : 4, dotBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.hoveredIndex != hoveredIndex ||
        oldDelegate.maxValue != maxValue ||
        oldDelegate.data != data;
  }
}
