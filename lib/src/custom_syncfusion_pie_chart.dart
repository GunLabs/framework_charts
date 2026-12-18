import 'package:flutter/material.dart';
import 'base_chart_mixin.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as sf;

/// Syncfusion饼图数据模型
/// 用于定义饼图中每个扇形的信息
class SyncfusionPieChartData {
  /// 标签文本，显示在图例和标签中
  final String label;

  /// 数值，决定扇形的大小
  final double value;

  /// 扇形的颜色
  final Color color;

  const SyncfusionPieChartData({
    required this.label,
    required this.value,
    required this.color,
  });
}

/// 自定义Syncfusion饼图组件
///
/// 这是一个封装了Syncfusion图表库的饼图组件，提供了统一的卡片样式布局
/// 和全屏显示功能。支持丰富的自定义选项和交互功能。
///
/// 主要特性：
/// - 内置卡片样式布局（遵循StatisticsCard设计）
/// - 支持全屏模式（自动横屏显示）
/// - 丰富的自定义选项
/// - 智能标签布局，避免重叠
/// - 响应式设计
///
/// 使用示例：
/// ```dart
/// CustomSyncfusionPieChart(
///   title: "销售分布",
///   data: [
///     SyncfusionPieChartData(label: "产品A", value: 30, color: Colors.blue),
///     SyncfusionPieChartData(label: "产品B", value: 45, color: Colors.green),
///   ],
/// )
/// ```
class CustomSyncfusionPieChart extends StatefulWidget {
  // ====================
  // 数据和基本配置
  // ====================

  /// 图表数据列表，每个数据点包含标签、数值和颜色
  final List<SyncfusionPieChartData> data;

  /// 图表标题，显示在卡片顶部，必填参数
  final String title;

  // ====================
  // 图表显示选项
  // ====================

  /// 是否显示图例
  final bool showLegend;

  /// 图例位置
  final sf.LegendPosition legendPosition;

  /// 全屏模式下的图例位置（可选）。
  /// 未设置时默认使用 bottom。
  final sf.LegendPosition? fullscreenLegendPosition;

  /// 是否显示数据标签
  final bool showDataLabels;

  /// 是否启用工具提示
  final bool enableTooltip;

  // ====================
  // 样式配置
  // ====================

  /// 背景颜色，默认使用主题卡片颜色
  final Color? backgroundColor;

  /// 标题文字样式
  final TextStyle? titleStyle;

  /// 外边距
  final EdgeInsetsGeometry? margin;

  /// 卡片高度，默认400
  final double? height;

  /// 卡片宽度，默认自适应
  final double? width;

  // ====================
  // 饼图特有配置
  // ====================

  /// 饼图半径（字符串百分比，如"80%"）
  final String radius;

  /// 突出显示的扇形索引
  final int? explodeIndex;

  /// 突出显示的距离（字符串百分比，如"10%"）
  final String explodeRadius;

  /// 标签位置
  final sf.ChartDataLabelPosition labelPosition;

  /// 连接线类型
  final sf.ConnectorType connectorType;

  /// 连接线长度（字符串百分比，如"10%"）
  final String connectorLength;

  // ====================
  // 动画和交互配置
  // ====================

  /// 是否启用动画
  final bool enableAnimation;

  /// 动画持续时间
  final Duration animationDuration;

  // ====================
  // 布局配置
  // ====================

  /// 是否在图表周围添加内边距
  final bool showPadding;

  /// 为 false 时不包 Card。
  final bool showCard;

  /// 为 true 时不显示全屏按钮，标题和图形的左右内边距为 0。
  final bool flushHorizontal;

  /// 点中扇区时回传数据下标。为空则不给系列挂点击。
  final void Function(int pointIndex)? onPointTap;

  /// 饼图没有笛卡尔轴。参数与折线、柱图对齐，不参与绘制。
  final TextStyle? axisLabelStyle;

  /// 图例文字。为空时沿用 12 号、w500，不写颜色。
  final TextStyle? legendTextStyle;

  /// 扇区数据标签。为空时沿用 12 号、w500，不写颜色。
  final TextStyle? dataLabelStyle;

  const CustomSyncfusionPieChart({
    super.key,
    // 必填参数
    required this.data,
    required this.title,
    // 显示选项
    this.showLegend = true,
    this.legendPosition = sf.LegendPosition.bottom,
    this.fullscreenLegendPosition,
    this.showDataLabels = true,
    this.enableTooltip = true,
    // 样式配置
    this.backgroundColor,
    this.titleStyle,
    this.margin,
    this.height = 400,
    this.width,
    // 饼图特有配置
    this.radius = '80%',
    this.explodeIndex,
    this.explodeRadius = '10%',
    this.labelPosition = sf.ChartDataLabelPosition.outside,
    this.connectorType = sf.ConnectorType.curve,
    this.connectorLength = '10%',
    // 动画和交互
    this.enableAnimation = true,
    this.animationDuration = const Duration(milliseconds: 1500),
    // 布局配置
    this.showPadding = true,
    this.showCard = true,
    this.flushHorizontal = false,
    this.onPointTap,
    this.axisLabelStyle,
    this.legendTextStyle,
    this.dataLabelStyle,
  });

  @override
  State<CustomSyncfusionPieChart> createState() =>
      _CustomSyncfusionPieChartState();
}

class _CustomSyncfusionPieChartState extends State<CustomSyncfusionPieChart>
    with ChartCardMixin {
  // ====================
  // ChartCardMixin implementation
  // ====================

  @override
  String? get chartTitle => widget.title;

  @override
  IconData get chartEmptyIcon => Icons.pie_chart_outline;

  @override
  double get chartContentPadding => 20.0;

  @override
  bool get chartFullscreenLandscape => false;

  @override
  sf.LegendPosition? get chartFullscreenLegendPosition =>
      widget.fullscreenLegendPosition;

  @override
  bool get chartShowLegend => widget.showLegend;

  @override
  sf.LegendPosition get chartLegendPosition => widget.legendPosition;

  @override
  bool get chartEnableTooltip => widget.enableTooltip;

  @override
  Color? get chartBackgroundColor => widget.backgroundColor;

  @override
  TextStyle? get chartTitleStyle => widget.titleStyle;

  @override
  EdgeInsetsGeometry? get chartMargin => widget.margin;

  @override
  double? get chartHeight => widget.height;

  @override
  double? get chartWidth => widget.width;

  @override
  bool get chartShowPadding => widget.showPadding;

  @override
  bool get chartShowCard => widget.showCard;

  @override
  bool get chartFlushHorizontal => widget.flushHorizontal;

  @override
  bool get chartEnableAnimation => widget.enableAnimation;

  @override
  String? get chartTooltipHeader => null;

  @override
  TextStyle get legendTextStyle =>
      widget.legendTextStyle ??
      const TextStyle(fontSize: 12, fontWeight: FontWeight.w500);

  @override
  double get legendItemPadding => 10.0;

  @override
  String? legendWidth(sf.LegendPosition position) {
    if (position == sf.LegendPosition.right ||
        position == sf.LegendPosition.left) {
      return '35%';
    }
    return null;
  }

  @override
  bool chartNoData() {
    if (widget.data.isEmpty) return true;
    return widget.data.every((e) => e.value.abs() <= 0);
  }

  // ====================
  // 主构建方法
  // ====================

  @override
  Widget build(BuildContext context) {
    return buildCardView();
  }

  // ====================
  // Chart-specific build methods
  // ====================

  @override
  Widget buildSfChart() {
    return sf.SfCircularChart(
      backgroundColor: Colors.transparent,
      legend: buildLegend(),
      tooltipBehavior: buildTooltipBehavior(),
      enableMultiSelection: false,
      series: _buildSeries(),
    );
  }

  @override
  Widget buildFullscreenSfChart() {
    return sf.SfCircularChart(
      backgroundColor: Colors.transparent,
      legend: buildFullscreenLegend(),
      tooltipBehavior: buildTooltipBehavior(),
      margin: const EdgeInsets.all(20),
      series: _buildSeries(),
    );
  }

  @override
  sf.Legend buildFullscreenLegend() {
    if (!widget.showLegend) return const sf.Legend(isVisible: false);
    final pos = chartFullscreenLegendPosition ?? sf.LegendPosition.bottom;
    final String? width =
        (pos == sf.LegendPosition.left || pos == sf.LegendPosition.right)
        ? '40%'
        : null;
    return sf.Legend(
      isVisible: true,
      position: pos,
      overflowMode: sf.LegendItemOverflowMode.wrap,
      textStyle: fullscreenLegendTextStyle,
      itemPadding: fullscreenLegendItemPadding,
      width: width,
    );
  }

  /// 构建数据系列
  List<sf.PieSeries<SyncfusionPieChartData, String>> _buildSeries() {
    return [
      sf.PieSeries<SyncfusionPieChartData, String>(
        dataSource: widget.data,
        xValueMapper: (SyncfusionPieChartData data, _) => data.label,
        yValueMapper: (SyncfusionPieChartData data, _) => data.value,
        pointColorMapper: (SyncfusionPieChartData data, _) => data.color,

        // 数据标签配置
        dataLabelSettings: _buildDataLabelSettings(),

        // 饼图样式配置
        radius: widget.radius,
        explode: widget.explodeIndex != null,
        explodeIndex: widget.explodeIndex ?? 0,
        explodeOffset: widget.explodeRadius, // 修正参数名
        // 交互配置。空回调不挂点击，扇区本身就是命中区域。
        enableTooltip: widget.enableTooltip,
        onPointTap: _pointTap(),

        // 动画配置
        animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
      ),
    ];
  }

  sf.ChartPointInteractionCallback? _pointTap() {
    final void Function(int pointIndex)? tap = widget.onPointTap;
    if (tap == null) return null;
    return (sf.ChartPointDetails details) {
      final int? index = details.pointIndex;
      if (index == null) return;
      tap(index);
    };
  }

  /// 构建数据标签设置
  sf.DataLabelSettings _buildDataLabelSettings() {
    return widget.showDataLabels
        ? sf.DataLabelSettings(
            isVisible: true,
            labelPosition: widget.labelPosition,
            textStyle:
                widget.dataLabelStyle ??
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            // 添加标签避免重叠的设置
            overflowMode: sf.OverflowMode.shift,
            // 设置连接线样式，确保标签与扇形的连接清晰
            connectorLineSettings: sf.ConnectorLineSettings(
              type: widget.connectorType,
              length: widget.connectorLength,
              width: 1.5, // 增加连接线宽度
            ),
            // 设置标签的外边距，确保有足够空间
            margin: const EdgeInsets.all(4), // 增加边距
            // 启用智能标签，自动调整位置避免重叠
            labelIntersectAction: sf.LabelIntersectAction.shift,
            // 启用换行显示长标签
            useSeriesColor: false,
          )
        : const sf.DataLabelSettings(isVisible: false);
  }
}

// ====================
// 扩展方法
// ====================

/// 便捷构造函数，用于快速创建带有默认颜色的饼图数据
extension SyncfusionPieChartDataExtension on SyncfusionPieChartData {
  /// 从Map创建饼图数据列表
  ///
  /// 参数：
  /// - [dataMap]: 包含标签和数值的映射
  /// - [colors]: 可选的颜色列表，如果未提供则使用默认颜色
  static List<SyncfusionPieChartData> fromMap(
    Map<String, double> dataMap, {
    List<Color>? colors,
  }) {
    final defaultColors = [
      const Color(0xFF3366CC), // 蓝色
      const Color(0xFFDC3912), // 红色
      const Color(0xFFFF9900), // 橙色
      const Color(0xFF109618), // 绿色
      const Color(0xFF990099), // 紫色
      const Color(0xFF0099C6), // 青色
      const Color(0xFFDD4477), // 粉色
      const Color(0xFF66AA00), // 黄绿色
      const Color(0xFFB82E2E), // 深红色
      const Color(0xFF316395), // 深蓝色
    ];

    return dataMap.entries.map((entry) {
      final index = dataMap.keys.toList().indexOf(entry.key);
      final color = colors != null && index < colors.length
          ? colors[index]
          : defaultColors[index % defaultColors.length];

      return SyncfusionPieChartData(
        label: entry.key,
        value: entry.value,
        color: color,
      );
    }).toList();
  }

  /// 从数值列表创建饼图数据
  ///
  /// 参数：
  /// - [labels]: 标签列表
  /// - [values]: 数值列表
  /// - [colors]: 可选的颜色列表
  static List<SyncfusionPieChartData> fromLists(
    List<String> labels,
    List<double> values, {
    List<Color>? colors,
  }) {
    assert(labels.length == values.length, '标签和数值列表长度必须相同');

    final Map<String, double> dataMap = {};
    for (int i = 0; i < labels.length; i++) {
      dataMap[labels[i]] = values[i];
    }

    return fromMap(dataMap, colors: colors);
  }
}
