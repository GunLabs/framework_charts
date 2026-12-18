import 'package:flutter/material.dart';
import 'base_chart_mixin.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as sf;

/// Syncfusion径向条形图数据模型
/// 用于定义径向条形图中每个数据点的信息
class SyncfusionRadialBarChartData {
  /// 标签文本，显示在图例和标签中
  final String label;

  /// 数值，决定径向条的长度
  final double value;

  /// 径向条的颜色
  final Color color;

  const SyncfusionRadialBarChartData({
    required this.label,
    required this.value,
    required this.color,
  });
}

/// 自定义Syncfusion径向条形图组件
///
/// 这是一个封装了Syncfusion图表库的径向条形图组件，提供了统一的卡片样式布局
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
/// CustomSyncfusionRadialBarChart(
///   title: "任务完成进度",
///   data: [
///     SyncfusionRadialBarChartData(label: "已完成", value: 75, color: Colors.green),
///     SyncfusionRadialBarChartData(label: "进行中", value: 60, color: Colors.blue),
///   ],
///   maximumValue: 100,
/// )
/// ```
class CustomSyncfusionRadialBarChart extends StatefulWidget {
  // ====================
  // 数据和基本配置
  // ====================

  /// 图表数据列表，每个数据点包含标签、数值和颜色
  final List<SyncfusionRadialBarChartData> data;

  /// 图表标题，显示在卡片顶部
  final String? title;

  // ====================
  // 图表显示选项
  // ====================

  /// 是否显示图例
  final bool showLegend;

  /// 图例位置
  final sf.LegendPosition legendPosition;

  /// 全屏图例位置（为空时默认使用右侧）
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
  // 径向条形图特有配置
  // ====================

  /// 内圆半径（字符串百分比，如"40%"）
  final String innerRadius;

  /// 径向条半径（字符串百分比，如"90%"）
  final String radius;

  /// 最大值，用于计算百分比
  final double maximumValue;

  /// 径向条之间的间隔（字符串百分比，如"2%"）
  final String gap;

  /// 轨道颜色
  final Color? trackColor;

  /// 轨道边框宽度
  final double trackBorderWidth;

  /// 角样式
  final sf.CornerStyle cornerStyle;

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

  /// 是否启用图例点击切换功能
  final bool enableToggleLegend;

  // ====================
  // 布局配置
  // ====================

  /// 是否在图表周围添加内边距
  final bool showPadding;

  const CustomSyncfusionRadialBarChart({
    super.key,
    // 必填参数
    required this.data,
    this.title,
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
    // 径向条形图特有配置
    this.innerRadius = '40%',
    this.radius = '90%',
    this.maximumValue = 100,
    this.gap = '2%',
    this.trackColor,
    this.trackBorderWidth = 0,
    this.cornerStyle = sf.CornerStyle.bothCurve,
    this.labelPosition = sf.ChartDataLabelPosition.outside,
    this.connectorType = sf.ConnectorType.curve,
    this.connectorLength = '10%',
    // 动画和交互
    this.enableAnimation = true,
    this.animationDuration = const Duration(milliseconds: 1500),
    this.enableToggleLegend = true,
    // 布局配置
    this.showPadding = true,
  });

  @override
  State<CustomSyncfusionRadialBarChart> createState() =>
      _CustomSyncfusionRadialBarChartState();
}

class _CustomSyncfusionRadialBarChartState
    extends State<CustomSyncfusionRadialBarChart> with ChartCardMixin {
  // ====================
  // ChartCardMixin implementation
  // ====================

  @override
  String? get chartTitle => widget.title;

  @override
  IconData get chartEmptyIcon => Icons.donut_large;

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
  bool get chartEnableAnimation => widget.enableAnimation;

  @override
  String? get chartTooltipHeader => null;

  @override
  bool get legendToggleSeriesVisibility => widget.enableToggleLegend;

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
      margin: EdgeInsets.zero,
      legend: buildLegend(),
      tooltipBehavior: buildTooltipBehavior(),
      series: _buildSeries(),
    );
  }

  @override
  Widget buildFullscreenSfChart() {
    return sf.SfCircularChart(
      key: UniqueKey(),
      backgroundColor: Colors.transparent,
      margin: const EdgeInsets.all(20),
      legend: buildFullscreenLegend(),
      tooltipBehavior: buildTooltipBehavior(),
      series: _buildSeries(),
    );
  }

  @override
  sf.Legend buildFullscreenLegend() {
    if (!widget.showLegend) return const sf.Legend(isVisible: false);
    if (chartNoData()) return const sf.Legend(isVisible: false);
    return sf.Legend(
      isVisible: true,
      position: widget.fullscreenLegendPosition ?? sf.LegendPosition.bottom,
      overflowMode: sf.LegendItemOverflowMode.wrap,
      textStyle: fullscreenLegendTextStyle,
      itemPadding: fullscreenLegendItemPadding,
      toggleSeriesVisibility: widget.enableToggleLegend,
    );
  }

  /// 构建数据系列
  List<sf.RadialBarSeries<SyncfusionRadialBarChartData, String>>
      _buildSeries() {
    return [
      sf.RadialBarSeries<SyncfusionRadialBarChartData, String>(
        dataSource: widget.data,
        xValueMapper: (SyncfusionRadialBarChartData data, _) => data.label,
        yValueMapper: (SyncfusionRadialBarChartData data, _) => data.value,
        pointColorMapper: (SyncfusionRadialBarChartData data, _) => data.color,

        // 数据标签配置
        dataLabelSettings: _buildDataLabelSettings(),

        // 径向条形图样式配置
        innerRadius: widget.innerRadius,
        radius: widget.radius,
        maximumValue: widget.maximumValue,
        gap: widget.gap,
        trackColor: widget.trackColor ?? Colors.grey.withValues(alpha: 0.2),
        trackBorderWidth: widget.trackBorderWidth,
        cornerStyle: widget.cornerStyle,

        // 交互配置
        enableTooltip: widget.enableTooltip,

        // 动画配置
        animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
      ),
    ];
  }

  /// 构建数据标签设置
  sf.DataLabelSettings _buildDataLabelSettings() {
    return widget.showDataLabels
        ? sf.DataLabelSettings(
            isVisible: true,
            labelPosition: widget.labelPosition,
            textStyle: const TextStyle(fontSize: 10),
            // 添加标签避免重叠的设置
            overflowMode: sf.OverflowMode.shift,
            // 设置连接线样式，确保标签与径向条的连接清晰
            connectorLineSettings: sf.ConnectorLineSettings(
              type: widget.connectorType,
              length: widget.connectorLength,
            ),
            // 设置标签的外边距，确保有足够空间
            margin: const EdgeInsets.all(2),
            // 启用智能标签，自动调整位置避免重叠
            labelIntersectAction: sf.LabelIntersectAction.shift,
          )
        : const sf.DataLabelSettings(isVisible: false);
  }
}

// ====================
// 扩展方法
// ====================

/// 便捷构造函数，用于快速创建带有默认颜色的径向条形图数据
extension SyncfusionRadialBarChartDataExtension
    on SyncfusionRadialBarChartData {
  /// 从Map创建径向条形图数据列表
  ///
  /// 参数：
  /// - [dataMap]: 包含标签和数值的映射
  /// - [colors]: 可选的颜色列表，如果未提供则使用默认颜色
  static List<SyncfusionRadialBarChartData> fromMap(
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

      return SyncfusionRadialBarChartData(
        label: entry.key,
        value: entry.value,
        color: color,
      );
    }).toList();
  }

  /// 从数值列表创建径向条形图数据
  ///
  /// 参数：
  /// - [labels]: 标签列表
  /// - [values]: 数值列表
  /// - [colors]: 可选的颜色列表
  static List<SyncfusionRadialBarChartData> fromLists(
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

// ====================
// 便捷构造函数
// ====================

/// 简化版本的径向条形图构造函数
extension CustomSyncfusionRadialBarChartSimple
    on CustomSyncfusionRadialBarChart {
  /// 创建简化版径向条形图
  ///
  /// 使用预设的配置，适合快速创建图表
  static CustomSyncfusionRadialBarChart simple({
    Key? key,
    required List<SyncfusionRadialBarChartData> data,
    required String title,
    double maximumValue = 100,
    double height = 300,
  }) {
    return CustomSyncfusionRadialBarChart(
      key: key,
      data: data,
      title: title,
      showLegend: true,
      legendPosition: sf.LegendPosition.bottom,
      showDataLabels: false,
      enableTooltip: true,
      maximumValue: maximumValue,
      height: height,
      innerRadius: '50%',
    );
  }
}
