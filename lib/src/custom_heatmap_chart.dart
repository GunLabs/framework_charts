import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:framework/framework_core.dart';
import 'chart_card_container.dart';

/// 热力图数据项
class HeatmapData {
  final DateTime date;
  final int value;
  final String? tooltip;

  HeatmapData({
    required this.date,
    required this.value,
    this.tooltip,
  });
}

/// Github风格的热力图组件
class CustomHeatmapChart extends StatefulWidget {
  final List<HeatmapData> data;
  final String? title;
  final Color? backgroundColor;
  final Color? baseColor;
  final List<Color>? intensityColors;
  final double cellSize;
  final double cellSpacing;
  final int maxIntensity;
  final bool showMonthLabels;
  final bool showWeekdayLabels;
  final bool showTooltip;
  // 是否在初始时将滚动位置定位到最右侧（通常为“今天”所在列）
  final bool initialScrollToToday;
  // 可选：星期标签构建回调（参数：1=周一..7=周日）
  final String Function(int weekday)? weekdayLabelBuilder;
  // 可选：月份标签构建回调（参数：1..12）
  final String Function(int month)? monthLabelBuilder;
  // 周起始设置：0=周一，1=周日（默认与当前实现一致：周日）
  final int firstDayOfWeek;

  /// Tooltip 背景色（含箭头），默认 Colors.black87
  final Color tooltipBackground;

  /// Tooltip 标题文字颜色，默认 Colors.white
  final Color tooltipTitleColor;

  /// Tooltip 数值文字颜色，默认 Colors.white70
  final Color tooltipValueColor;

  /// Tooltip Material 阴影色，默认 Colors.black.withValues(alpha: 0.3)
  final Color? tooltipShadowColor;

  /// Tooltip BoxShadow 颜色，默认 Colors.black.withValues(alpha: 0.2)
  final Color? tooltipBoxShadowColor;

  const CustomHeatmapChart({
    super.key,
    required this.data,
    this.title,
    this.backgroundColor,
    this.baseColor,
    this.intensityColors,
    this.cellSize = 12.0,
    this.cellSpacing = 2.0,
    this.maxIntensity = 10,
    this.showMonthLabels = true,
    this.showWeekdayLabels = true,
    this.showTooltip = true,
  this.initialScrollToToday = false,
  this.weekdayLabelBuilder,
  this.monthLabelBuilder,
  this.firstDayOfWeek = 1,
    this.tooltipBackground = Colors.black87,
    this.tooltipTitleColor = Colors.white,
    this.tooltipValueColor = Colors.white70,
    this.tooltipShadowColor,
    this.tooltipBoxShadowColor,
  });

  @override
  State<CustomHeatmapChart> createState() => _CustomHeatmapChartState();
}

class _CustomHeatmapChartState extends State<CustomHeatmapChart> {
  String? _hoveredTooltip;
  Rect? _tooltipTargetRect; // 改用 Rect 来存储单元格的完整位置信息
  late Map<String, HeatmapData> _dataMap;
  late DateTime _startDate;
  late DateTime _endDate;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CustomHeatmapChart oldWidget) {
    super.didUpdateWidget(oldWidget);
  if (oldWidget.data != widget.data ||
    oldWidget.firstDayOfWeek != widget.firstDayOfWeek ||
    oldWidget.weekdayLabelBuilder != widget.weekdayLabelBuilder ||
    oldWidget.monthLabelBuilder != widget.monthLabelBuilder) {
      _initializeData();
    }
  }

  void _initializeData() {
    _dataMap = {};
    for (final data in widget.data) {
      final key = DateUtil.format(data.date, 'yyyy-MM-dd');
      _dataMap[key] = data;
    }

    // 计算日期范围：根据传入数据的最小/最大日期来确定范围
    if (widget.data.isNotEmpty) {
      final sorted = [...widget.data]..sort((a, b) => a.date.compareTo(b.date));
      _startDate = DateTime(
        sorted.first.date.year,
        sorted.first.date.month,
        sorted.first.date.day,
      );
      _endDate = DateTime(
        sorted.last.date.year,
        sorted.last.date.month,
        sorted.last.date.day,
      );
    } else {
      // 无数据时，默认从当年1月1日到今天
      final now = DateTime.now();
      _startDate = DateTime(now.year, 1, 1);
      _endDate = DateTime(now.year, now.month, now.day);
    }

    // 尝试在首帧后滚动到最右侧（今天所在列）
    if (widget.initialScrollToToday) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_scrollController.hasClients) {
          final position = _scrollController.position;
          _scrollController.jumpTo(position.maxScrollExtent);
        }
      });
    }
  }

  Color _getIntensityColor(int value) {
    final baseColor = widget.baseColor ?? Colors.green;
    final colors = widget.intensityColors ?? [
      Colors.grey.shade200,  // 0值
      baseColor.withValues(alpha: 0.2),  // 低强度
      baseColor.withValues(alpha: 0.4),  // ���低强度
      baseColor.withValues(alpha: 0.6),  // 中等强度
      baseColor.withValues(alpha: 0.8),  // 中高强度
      baseColor,  // 高强度
    ];

    if (value == 0) return colors[0];

    final normalizedValue = (value / widget.maxIntensity).clamp(0.0, 1.0);
    final colorIndex = (normalizedValue * (colors.length - 2)).round() + 1;
    return colors[colorIndex.clamp(1, colors.length - 1)];
  }

  List<DateTime> _getWeekStartDates() {
    final weekStarts = <DateTime>[];
    DateTime current = _startDate;

    // 找到第一个周起始日（受 firstDayOfWeek 影响：0=周一，1=周日）
    final targetWeekday = widget.firstDayOfWeek == 0
        ? DateTime.monday
        : DateTime.sunday;
    while (current.weekday != targetWeekday) {
      current = current.subtract(const Duration(days: 1));
    }

    while (current.isBefore(_endDate) || current.isAtSameMomentAs(_endDate)) {
      weekStarts.add(current);
      current = current.add(const Duration(days: 7));
    }

    return weekStarts;
  }

  Widget _buildCell(DateTime date) {
    final key = DateUtil.format(date, 'yyyy-MM-dd');
    final data = _dataMap[key];
    final value = data?.value ?? 0;
    final color = _getIntensityColor(value);

    return Builder(
      builder: (context) {
        return GestureDetector(
          onTap: () {
            if (widget.showTooltip) {
              // 获取单元格的精确渲染位置
              final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
              if (renderBox != null) {
                // 获取单元格左上角的全局坐标
                final topLeft = renderBox.localToGlobal(Offset.zero);
                // 创建精确的单元格矩形区域
                final cellRect = Rect.fromLTWH(
                  topLeft.dx,
                  topLeft.dy,
                  widget.cellSize,
                  widget.cellSize,
                );

                final tooltipText = data?.tooltip ?? (() {
                  final dateStr = DateUtil.format(date, 'yyyy-MM-dd');
                  final line1 = 'Framework.Heatmap.TooltipDateLine'.trParams({'date': dateStr});
                  final line2 = 'Framework.Heatmap.TooltipValueLine'.trParams({'value': '$value'});
                  return '$line1\n$line2';
                })();

                setState(() {
                  if (_hoveredTooltip == tooltipText &&
                      _tooltipTargetRect != null &&
                      (_tooltipTargetRect!.center - cellRect.center).distance < 5) {
                    // 如果点击相同的单元格，则隐藏tooltip
                    _hoveredTooltip = null;
                    _tooltipTargetRect = null;
                  } else {
                    // 使用精确的单元格矩形区域
                    _tooltipTargetRect = cellRect;
                    _hoveredTooltip = tooltipText;
                  }
                });
              }
            }
          },
          child: Container(
            width: widget.cellSize,
            height: widget.cellSize,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(
                color: Colors.white,
                width: 0.5,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeekdayLabels() {
    if (!widget.showWeekdayLabels) return const SizedBox.shrink();

    // 生成显示顺序：受 firstDayOfWeek 影响
    final order = widget.firstDayOfWeek == 0
        ? <int>[1, 2, 3, 4, 5, 6, 7] // 周一..周日
        : <int>[7, 1, 2, 3, 4, 5, 6]; // 周日..周六

    String defaultWeekdayLabel(int weekday) {
      // weekday: 1=Mon .. 7=Sun
      switch (weekday) {
        case DateTime.monday:
          return 'Framework.Weekday.Monday'.tr;
        case DateTime.tuesday:
          return 'Framework.Weekday.Tuesday'.tr;
        case DateTime.wednesday:
          return 'Framework.Weekday.Wednesday'.tr;
        case DateTime.thursday:
          return 'Framework.Weekday.Thursday'.tr;
        case DateTime.friday:
          return 'Framework.Weekday.Friday'.tr;
        case DateTime.saturday:
          return 'Framework.Weekday.Saturday'.tr;
        case DateTime.sunday:
        default:
          return 'Framework.Weekday.Sunday'.tr;
      }
    }

    return Column(
      children: order.map((weekday) {
        final label = widget.weekdayLabelBuilder?.call(weekday) ?? defaultWeekdayLabel(weekday);
        return Container(
          height: widget.cellSize + widget.cellSpacing,
          width: widget.cellSize + widget.cellSpacing,
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMonthLabels() {
    if (!widget.showMonthLabels) return const SizedBox.shrink();

    final weekStarts = _getWeekStartDates();
    final monthLabels = <Widget>[];

    // 以显示范围的「每个月的1日」为锚点生成标签
    DateTime cursor = DateTime(_startDate.year, _startDate.month, 1);
    final DateTime endMonth = DateTime(_endDate.year, _endDate.month, 1);

  while (!cursor.isAfter(endMonth)) {
      // 仅当该月的1日处于显示范围内时才显示标签
      if (!cursor.isBefore(_startDate) && !cursor.isAfter(_endDate)) {
        // 找到该1日所在的周列（最后一个 <= cursor 的周起始）
        int columnIndex = 0;
        for (int j = 0; j < weekStarts.length; j++) {
          if (weekStarts[j].isAfter(cursor)) break;
          columnIndex = j;
        }

    final monthName = widget.monthLabelBuilder?.call(cursor.month) ??
      DateUtil.format(cursor, 'MM月');
        monthLabels.add(
          Positioned(
            left: columnIndex * (widget.cellSize + widget.cellSpacing),
            child: Text(
              monthName,
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
        );
      }

      // 下一个月
      cursor = DateTime(cursor.year, cursor.month + 1, 1);
    }

    // 计算Stack的总宽度
    final totalWidth = weekStarts.length * (widget.cellSize + widget.cellSpacing);

    return SizedBox(
      height: 20,
      width: totalWidth,
      child: Stack(children: monthLabels),
    );
  }

  Widget _buildHeatmap() {
    final weekStarts = _getWeekStartDates();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 星期标签 - 固定在左侧
        Column(
          children: [
            // 月份标签占位空间
            const SizedBox(height: 20),
            // 星期标签
            _buildWeekdayLabels(),
          ],
        ),

        const SizedBox(width: 8),

        // 可滚动的热力图主体
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: _scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 月份标签
                _buildMonthLabels(),

                // 热力图网格
                Row(
                  children: weekStarts.map((weekStart) {
                    // 列内顺序从周起始日开始，连续7天
                    final dates = List<DateTime>.generate(7, (i) => weekStart.add(Duration(days: i)));
                    return Column(
                      children: dates.map((date) {
                        return Container(
                          margin: EdgeInsets.all(widget.cellSpacing / 2),
                          child: _buildCell(date),
                        );
                      }).toList(),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegend() {
    final colors = List.generate(6, (index) => _getIntensityColor(index * 2));

    return Row(
      children: [
        Text(
          'Framework.Heatmap.Less'.tr,
          style: TextStyle(
            fontSize: 10,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(width: 8),
        ...colors.map((color) => Container(
          width: widget.cellSize,
          height: widget.cellSize,
          margin: EdgeInsets.symmetric(horizontal: widget.cellSpacing / 2),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        )),
        const SizedBox(width: 8),
        Text(
          'Framework.Heatmap.More'.tr,
          style: TextStyle(
            fontSize: 10,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // 点击空白区域隐藏tooltip
      onTap: () {
        if (_hoveredTooltip != null) {
          setState(() {
            _hoveredTooltip = null;
            _tooltipTargetRect = null;
          });
        }
      },
      child: Stack(
        children: [
          ChartCardContainer(
            backgroundColor: widget.backgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.title != null) ...[
                    Text(
                      widget.title!,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  _buildHeatmap(),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _buildLegend(),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Tooltip - 使用CustomChartTooltip组件
          if (_hoveredTooltip != null && _tooltipTargetRect != null)
            _buildTooltip(),
        ],
      ),
    );
  }

  Widget _buildTooltip() {
    if (_tooltipTargetRect == null) return const SizedBox.shrink();

  // 使用容器的宽度进行边界计算，避免在卡片右侧被裁剪
  final RenderBox? containerBox = context.findRenderObject() as RenderBox?;
  if (containerBox == null) return const SizedBox.shrink();
  final containerWidth = containerBox.size.width;

    // tooltip尺寸
    const tooltipWidth = 160.0;
    const tooltipHeight = 70.0;
    const arrowSize = 6.0;
    const padding = 16.0;
    const gap = 4.0;

    final containerTopLeft = containerBox.localToGlobal(Offset.zero);

    // 计算单元格相对于容器的位置
    final cellRelativeX = _tooltipTargetRect!.left - containerTopLeft.dx;
    final cellRelativeY = _tooltipTargetRect!.top - containerTopLeft.dy;

    // 计算单元格所在的行数（从0开始）
    final cellRowHeight = widget.cellSize + widget.cellSpacing;
    const monthLabelsHeight = 20.0; // 月份标签的高度
    final titleHeight = widget.title != null ? 50.0 : 0.0; // 标题的估算高度
    const topPadding = 16.0; // 容器的内边距

    // 计算单元格在热力图网格中的相对位置
    final gridStartY = titleHeight + topPadding + monthLabelsHeight;
    final cellRowIndex = ((cellRelativeY - gridStartY) / cellRowHeight).round();

    // 计算tooltip在容器中的位置，向上提升半个单元格的高度
    double left = cellRelativeX + (widget.cellSize / 2) - (tooltipWidth / 2);
    double top = gridStartY + (cellRowIndex * cellRowHeight) - tooltipHeight - gap - (widget.cellSize / 2);

    // 水平边界检查
    if (left < padding) {
      left = padding;
    } else if (left + tooltipWidth > containerWidth - padding) {
      left = containerWidth - tooltipWidth - padding;
    }

    // 垂直位置检查
    bool showBelow = false;
    if (top < padding) {
      // 如果上方空间不够，显示在下方，也要考虑半个单元格的偏移
      top = gridStartY + (cellRowIndex * cellRowHeight) + widget.cellSize + gap - (widget.cellSize / 2);
      showBelow = true;
    }

    // 计算箭头位置（相对于tooltip，指向单元格中心）
    final cellCenterX = cellRelativeX + (widget.cellSize / 2);
    final arrowLeft = (cellCenterX - left - arrowSize).clamp(
      8.0,
      tooltipWidth - arrowSize * 2 - 8.0,
    );

    // 计算箭头的垂直位置，当第一行时需要调整
    double arrowTop;
    if (showBelow) {
      arrowTop = -arrowSize;
    } else {
      // 对于第一行，箭头需要向下移动半个单元格的距离以贴近单元格
      if (cellRowIndex == 0) {
        arrowTop = tooltipHeight + (widget.cellSize / 2);
      } else {
        arrowTop = tooltipHeight;
      }
    }

    return Positioned(
      left: left,
      top: top,
      child: Material(
        color: Colors.transparent,
        elevation: 8,
        shadowColor: widget.tooltipShadowColor ?? Colors.black.withValues(alpha: 0.3),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Tooltip主体
            Container(
              width: tooltipWidth,
              height: tooltipHeight,
              decoration: BoxDecoration(
                color: widget.tooltipBackground,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: widget.tooltipBoxShadowColor ?? Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getTooltipTitle(),
                      style: TextStyle(
                        color: widget.tooltipTitleColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getTooltipValue(),
                      style: TextStyle(
                        color: widget.tooltipValueColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 指向箭头
            Positioned(
              left: arrowLeft,
              top: arrowTop,
              child: CustomPaint(
                size: const Size(arrowSize * 2, arrowSize),
                painter: TooltipArrowPainter(
                  color: widget.tooltipBackground,
                  pointUp: showBelow,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTooltipTitle() {
    if (_hoveredTooltip == null) return '';
    final lines = _hoveredTooltip!.split('\n');
    return lines.isNotEmpty ? lines[0] : '';
  }

  String _getTooltipValue() {
    if (_hoveredTooltip == null) return '';
    final lines = _hoveredTooltip!.split('\n');
    return lines.length > 1 ? lines[1] : '';
  }
}

/// 绘制tooltip指向箭头的画笔
class TooltipArrowPainter extends CustomPainter {
  final Color color;
  final bool pointUp;

  TooltipArrowPainter({required this.color, this.pointUp = true});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    if (pointUp) {
      path.moveTo(0, size.height);
      path.lineTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
    } else {
      path.moveTo(0, 0);
      path.lineTo(size.width / 2, size.height);
      path.lineTo(size.width, 0);
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
