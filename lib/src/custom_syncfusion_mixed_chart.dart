import 'package:flutter/material.dart';
import 'base_chart_mixin.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as sf;

/// 混合图表数据模型
/// 用于定义混合图表中每个数据点的信息
class SyncfusionMixedChartData {
  /// 类别名称（X轴标签）
  final String category;

  /// 主要数值（柱状图显示）
  final int primaryValue;

  /// 参考数值（折线图显示）
  final int referenceValue;

  /// 柱状图颜色（可选）
  final Color? columnColor;

  /// 折线图颜色（可选）
  final Color? lineColor;

  const SyncfusionMixedChartData({
    required this.category,
    required this.primaryValue,
    required this.referenceValue,
    this.columnColor,
    this.lineColor,
  });

  /// 计算主要数值与参考数值的比例
  double get completionRate => primaryValue / referenceValue * 100;

  /// 是否达到参考标准
  bool get isTargetReached => primaryValue >= referenceValue;
}

/// 自定义Syncfusion混合图表组件
///
/// 这是一个封装了Syncfusion图表库的混合图表组件，结合了柱状图和折线图，
/// 用于对比展示两组相关联的数据。提供了统一的卡片样式布局和全屏显示功能。
///
/// 主要特性：
/// - 内置卡片样式布局（遵循StatisticsCard设计）
/// - 支持全屏模式（自动横屏显示）
/// - 柱状图显示主要数值
/// - 折线图显示参考数值
/// - 支持数据标签和工具提示
/// - 响应式设计和丰富的自定义选项
///
/// 使用场景：
/// - 实际值vs目标值对比
/// - 完成情况vs计划情况对比
/// - 任何需要双指标对比的数据可视化
///
/// 使用示例：
/// ```dart
/// CustomSyncfusionMixedChart(
///   title: "数据对比分析",
///   data: [
///     SyncfusionMixedChartData(category: "项目A", primaryValue: 80, referenceValue: 100),
///     SyncfusionMixedChartData(category: "项目B", primaryValue: 95, referenceValue: 120),
///   ],
///   primaryYAxisTitle: "数值",
///   primarySeriesName: "实际值",
///   referenceSeriesName: "目标值",
/// )
/// ```
class CustomSyncfusionMixedChart extends StatefulWidget {
  // ====================
  // 数据和基本配置
  // ====================

  /// 混合图表数据列表，每个数据点包含类别名称、主要数值和参考数值
  final List<SyncfusionMixedChartData> data;

  /// 图表标题，显示在卡片顶部，必填参数
  final String title;

  /// 主要系列名称（柱状图图例显示名称）
  final String primarySeriesName;

  /// 参考系列名称（折线图图例显示名称）
  final String referenceSeriesName;

  // ====================
  // 图表显示选项
  // ====================

  /// 是否显示图例
  final bool showLegend;

  /// 图例位置
  final sf.LegendPosition legendPosition;

  /// 是否显示数据标签
  final bool showDataLabels;

  /// 是否启用工具提示
  final bool enableTooltip;

  /// 是否显示网格线
  final bool showGridLines;

  // ====================
  // 样式配置
  // ====================

  /// 背景颜色，默认使用主题卡片颜色
  final Color? backgroundColor;

  /// 标题文字样式
  final TextStyle? titleStyle;

  /// 外边距
  final EdgeInsetsGeometry? margin;

  /// 卡片高度，默认300
  final double? height;

  /// 卡片宽度，默认自适应
  final double? width;

  // ====================
  // 图表配置
  // ====================

  /// 柱子宽度（0.0-1.0）
  final double columnWidth;

  /// X轴标题
  final String? primaryXAxisTitle;

  /// Y轴标题
  final String? primaryYAxisTitle;

  /// Y轴最大值，如果为null则自动计算
  final double? yAxisMaximum;

  /// 主要系列柱状图颜色
  final Color? primaryColumnColor;

  /// 参考系列折线图颜色
  final Color? referenceLineColor;

  // ====================
  // 动画和交互配置
  // ====================

  /// 是否启用动画
  final bool enableAnimation;

  /// 动画持续时间
  final Duration animationDuration;

  /// 是否支持滚动和缩放（数据量大时启用）
  final bool scrollable;

  // ====================
  // 布局配置
  // ====================

  /// 是否在图表周围添加内边距
  final bool showPadding;

  const CustomSyncfusionMixedChart({
    super.key,
    // 必填参数
    required this.data,
    required this.title,
    // 系列名称
    required this.primarySeriesName,
    required this.referenceSeriesName,
    // 显示选项
    this.showLegend = true,
    this.legendPosition = sf.LegendPosition.bottom,
    this.showDataLabels = true,
    this.enableTooltip = true,
    this.showGridLines = true,
    // 样式配置
    this.backgroundColor,
    this.titleStyle,
    this.margin,
    this.height = 300,
    this.width,
    // 图表配置
    this.columnWidth = 0.8,
    this.primaryXAxisTitle,
    this.primaryYAxisTitle,
    this.yAxisMaximum,
    this.primaryColumnColor,
    this.referenceLineColor,
    // 动画和交互
    this.enableAnimation = true,
    this.animationDuration = const Duration(milliseconds: 1500),
    this.scrollable = false,
    // 布局配置
    this.showPadding = true,
  });

  @override
  State<CustomSyncfusionMixedChart> createState() =>
      _CustomSyncfusionMixedChartState();
}

class _CustomSyncfusionMixedChartState
    extends State<CustomSyncfusionMixedChart>
    with ChartCardMixin<CustomSyncfusionMixedChart> {

  // ──────────────────────────────────────────────
  // ChartCardMixin abstract interface
  // ──────────────────────────────────────────────

  @override
  String? get chartTitle => widget.title;

  @override
  IconData get chartEmptyIcon => Icons.stacked_bar_chart;

  @override
  bool chartNoData() {
    if (widget.data.isEmpty) return true;
    // 全为0或小于等于0
    return widget.data
        .every((e) => (e.primaryValue <= 0) && (e.referenceValue <= 0));
  }

  // ──────────────────────────────────────────────
  // ChartCardMixin overridable getters
  // ──────────────────────────────────────────────

  @override
  TextStyle? get chartTitleStyle => widget.titleStyle;

  @override
  bool get chartShowLegend => widget.showLegend;

  @override
  sf.LegendPosition get chartLegendPosition => widget.legendPosition;

  @override
  sf.LegendPosition? get chartFullscreenLegendPosition => null;

  @override
  bool get chartEnableTooltip => widget.enableTooltip;

  @override
  Color? get chartBackgroundColor => widget.backgroundColor;

  @override
  EdgeInsetsGeometry? get chartMargin => widget.margin;

  @override
  double? get chartHeight => widget.height;

  @override
  double? get chartWidth => widget.width;

  @override
  bool get chartShowPadding => widget.showPadding;

  @override
  bool get chartEnableAnimation => widget.enableAnimation;

  @override
  String? get chartTooltipFormat => 'point.x: point.y';

  @override
  String? get chartTooltipHeader => null;

  // ──────────────────────────────────────────────
  // Build
  // ──────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return buildCardView();
  }

  // ──────────────────────────────────────────────
  // Chart-specific Syncfusion builders
  // ──────────────────────────────────────────────

  @override
  Widget buildSfChart() {
    return sf.SfCartesianChart(
      backgroundColor: Colors.transparent,
      legend: buildLegend(),
      tooltipBehavior: buildTooltipBehavior(),
      enableAxisAnimation: widget.enableAnimation,
      primaryXAxis: _buildPrimaryXAxis(),
      primaryYAxis: _buildPrimaryYAxis(),
      zoomPanBehavior: _buildZoomPanBehavior(),
      series: _buildSeries(),
    );
  }

  @override
  Widget buildFullscreenSfChart() {
    if (chartNoData()) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: buildEmptyState(),
      );
    }
    return sf.SfCartesianChart(
      backgroundColor: Colors.transparent,
      legend: buildFullscreenLegend(),
      tooltipBehavior: buildTooltipBehavior(),
      enableAxisAnimation: widget.enableAnimation,
      primaryXAxis: _buildPrimaryXAxis(),
      primaryYAxis: _buildFullscreenPrimaryYAxis(),
      margin: const EdgeInsets.fromLTRB(40, 20, 40, 20),
      zoomPanBehavior: _buildZoomPanBehavior(),
      series: _buildSeries(),
    );
  }

  // ──────────────────────────────────────────────
  // Axis builders
  // ──────────────────────────────────────────────

  /// 构建X轴
  sf.CategoryAxis _buildPrimaryXAxis() {
    return sf.CategoryAxis(
      title: !chartIsCardView && widget.primaryXAxisTitle != null
          ? sf.AxisTitle(text: widget.primaryXAxisTitle!)
          : const sf.AxisTitle(text: ''),
      majorGridLines: widget.showGridLines
          ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
          : const sf.MajorGridLines(width: 0),
      // 数据点过多时旋转标签防止重叠
      labelRotation: widget.data.length > 8 ? -45 : 0,
      labelStyle: const TextStyle(fontSize: 11),
    );
  }

  /// 构建Y轴
  sf.NumericAxis _buildPrimaryYAxis() {
    return sf.NumericAxis(
      title: !chartIsCardView && widget.primaryYAxisTitle != null
          ? sf.AxisTitle(text: widget.primaryYAxisTitle!)
          : const sf.AxisTitle(text: ''),
      majorGridLines: widget.showGridLines
          ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
          : const sf.MajorGridLines(width: 0),
      labelStyle: const TextStyle(fontSize: 11),
      maximum: widget.yAxisMaximum ?? _calculateMaxValue(),
      minimum: 0,
    );
  }

  /// 构建全屏模式的Y轴
  sf.NumericAxis _buildFullscreenPrimaryYAxis() {
    return sf.NumericAxis(
      title: widget.primaryYAxisTitle != null
          ? sf.AxisTitle(
              text: widget.primaryYAxisTitle!,
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold, // 全屏模式下标题加粗
              ),
            )
          : const sf.AxisTitle(text: ''),
      majorGridLines: widget.showGridLines
          ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
          : const sf.MajorGridLines(width: 0),
      labelStyle: const TextStyle(fontSize: 11),
      labelAlignment: sf.LabelAlignment.center,
      maximum: widget.yAxisMaximum ?? _calculateMaxValue(),
      minimum: 0,
    );
  }

  // ──────────────────────────────────────────────
  // Zoom / Pan
  // ──────────────────────────────────────────────

  /// 构建缩放和平移行为
  sf.ZoomPanBehavior? _buildZoomPanBehavior() {
    if (!widget.scrollable) return null;

    return sf.ZoomPanBehavior(
      enablePinching: true,
      enablePanning: true,
      enableDoubleTapZooming: true,
      enableMouseWheelZooming: true,
      enableSelectionZooming: true,
      zoomMode: sf.ZoomMode.x,
    );
  }

  // ──────────────────────────────────────────────
  // Series builders
  // ──────────────────────────────────────────────

  /// 构建混合图表系列（柱状图 + 折线图）
  List<sf.CartesianSeries> _buildSeries() {
    final primaryColor = widget.primaryColumnColor ?? Colors.green.shade600;
    final referenceColor = widget.referenceLineColor ?? Colors.red.shade600;
    final primarySeriesName = widget.primarySeriesName;
    final referenceSeriesName = widget.referenceSeriesName;

    return [
      // 主要数值的柱状图系列
      sf.ColumnSeries<SyncfusionMixedChartData, String>(
        name: primarySeriesName,
        dataSource: widget.data,
        xValueMapper: (data, _) => data.category,
        yValueMapper: (data, _) => data.primaryValue.toDouble(),
        color: primaryColor,
        width: widget.columnWidth,
        // 数据标签配置
        dataLabelSettings: widget.showDataLabels
            ? const sf.DataLabelSettings(
                isVisible: true,
                labelPosition: sf.ChartDataLabelPosition.outside,
                textStyle: TextStyle(fontSize: 10),
              )
            : const sf.DataLabelSettings(isVisible: false),
        // 动画配置
        animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
        enableTooltip: widget.enableTooltip,
      ),
      // 参考数值的折线图系列
      sf.LineSeries<SyncfusionMixedChartData, String>(
        name: referenceSeriesName,
        dataSource: widget.data,
        xValueMapper: (data, _) => data.category,
        yValueMapper: (data, _) => data.referenceValue.toDouble(),
        color: referenceColor,
        width: 2.5,
        markerSettings: sf.MarkerSettings(
          isVisible: true,
          height: 6,
          width: 6,
          color: referenceColor,
        ),
        // 数据标签配置
        dataLabelSettings: widget.showDataLabels
            ? const sf.DataLabelSettings(
                isVisible: true,
                labelPosition: sf.ChartDataLabelPosition.outside,
                textStyle: TextStyle(fontSize: 10),
              )
            : const sf.DataLabelSettings(isVisible: false),
        // 动画配置
        animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
        enableTooltip: widget.enableTooltip,
      ),
    ];
  }

  // ──────────────────────────────────────────────
  // Helpers
  // ──────────────────────────────────────────────

  /// 计算Y轴最大值
  double _calculateMaxValue() {
    if (widget.data.isEmpty) return 100;

    final maxReference = widget.data
        .map((e) => e.referenceValue)
        .reduce((a, b) => a > b ? a : b);
    final maxPrimary =
        widget.data.map((e) => e.primaryValue).reduce((a, b) => a > b ? a : b);
    final maxValue = maxReference > maxPrimary ? maxReference : maxPrimary;

    // 增加10%的余量
    return (maxValue * 1.1).ceilToDouble();
  }
}
