import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class BarDataPoint {
  final String label;
  final double value;
  final Color? color;
  final String? subtitle;

  const BarDataPoint({
    required this.label,
    required this.value,
    this.color,
    this.subtitle,
  });
}

class VerticalBarChartWidget extends StatefulWidget {
  final List<BarDataPoint> data;
  final String title;
  final String? subtitle;
  final double height;
  final Color defaultBarColor;
  final String valueSuffix;

  const VerticalBarChartWidget({
    super.key,
    required this.data,
    required this.title,
    this.subtitle,
    this.height = 260,
    this.defaultBarColor = AppColors.superAdminPrimary,
    this.valueSuffix = '',
  });

  @override
  State<VerticalBarChartWidget> createState() => _VerticalBarChartWidgetState();
}

class _VerticalBarChartWidgetState extends State<VerticalBarChartWidget> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return _buildEmptyContainer();
    }

    final maxValue = widget.data.map((e) => e.value).fold<double>(0, math.max);
    final safeMax = maxValue > 0 ? maxValue : 1.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                  color: AppColors.superAdminSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.superAdminBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bar_chart_rounded, size: 14, color: AppColors.superAdminPrimary),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.data.length} Ormawa',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.superAdminPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: widget.height - 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(widget.data.length, (index) {
                final item = widget.data[index];
                final isHovered = _hoveredIndex == index;
                final percentage = (item.value / safeMax).clamp(0.05, 1.0);
                final barColor = item.color ??
                    (isHovered ? AppColors.superAdminPrimary : AppColors.superAdminLight);

                return Expanded(
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _hoveredIndex = index),
                    onExit: (_) => setState(() => _hoveredIndex = null),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Value Tooltip / Label on top
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 150),
                            opacity: isHovered || item.value > 0 ? 1.0 : 0.6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isHovered ? AppColors.textPrimary : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${item.value.toInt()}${widget.valueSuffix}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isHovered ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Animated Bar
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final maxBarHeight = constraints.maxHeight;
                                final barHeight = maxBarHeight * percentage;

                                return Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    // Background Track
                                    Container(
                                      width: double.infinity,
                                      height: maxBarHeight,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3F4F6),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    // Active Bar
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 400),
                                      curve: Curves.easeOutCubic,
                                      width: double.infinity,
                                      height: barHeight,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            barColor,
                                            barColor.withValues(alpha: 0.8),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: isHovered
                                            ? [
                                                BoxShadow(
                                                  color: barColor.withValues(alpha: 0.3),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 3),
                                                ),
                                              ]
                                            : null,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),

                          // X-Axis Label
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: isHovered ? FontWeight.w700 : FontWeight.w600,
                              color: isHovered ? AppColors.textPrimary : AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyContainer() {
    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart_rounded, size: 40, color: Colors.grey.shade300),
            const SizedBox(height: 8),
            const Text(
              'Belum ada data untuk ditampilkan',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
