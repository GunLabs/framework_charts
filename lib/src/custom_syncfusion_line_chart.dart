import 'package:flutter/material.dart';
import 'base_chart_mixin.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as sf;

export 'package:syncfusion_flutter_charts/charts.dart'
    show DateTimeIntervalType;

/// Syncfusion线图数据模型
/// 用于定义线图中每个数据点的信息
class SyncfusionLineChartData {
  /// X轴数值（通常为时间戳或索引）
  final dynamic x;

  /// Y轴数值
  final double y;

  /// 数据点的颜色（可选，用于多系列时区分）
  final Color? color;

  const SyncfusionLineChartData({required this.x, required this.y, this.color});
}

/// 线图系列数据模型
/// 用于支持多条线的显示
class SyncfusionLineSeriesData {
  /// 系列名称，显示在图例中
  final String name;

  /// 系列数据点列表
  final List<SyncfusionLineChartData> data;

  /// 线条颜色
  final Color color;

  /// 线条宽度
  final double width;

  /// 是否显示数据点标记
  final bool showMarkers;

  const SyncfusionLineSeriesData({
    required this.name,
    required this.data,
    required this.color,
    this.width = 2.0,
    this.showMarkers = true,
  });
}

/// 自定义Syncfusion线图组件
///
/// 这是一个封装了Syncfusion图表库的线图组件，提供了统一的卡片样式布局
/// 和全屏显示功能。支持单线和多线显示，丰富的自定义选项。
///
/// 主要特性：
/// - 内置卡片样式布局（遵循StatisticsCard设计）
/// - 支持全屏模式（自动横屏显示）
/// - 支持单线和多线显示
/// - 丰富的自定义选项
/// - 智能标签布局，避免重叠
/// - 响应式手势处理
///
/// 使用示例：
/// ```dart
/// // 单线图
/// CustomSyncfusionLineChart.single(
///   title: "销售趋势",
///   data: [
///     SyncfusionLineChartData(x: "1月", y: 100),
///     SyncfusionLineChartData(x: "2月", y: 150),
///   ],
///   lineColor: Colors.blue,
/// )
///
/// // 多线图
/// CustomSyncfusionLineChart(
///   title: "多指标对比",
///   series: [
///     SyncfusionLineSeriesData(name: "销售", data: salesData, color: Colors.blue),
///     SyncfusionLineSeriesData(name: "成本", data: costData, color: Colors.red),
///   ],
/// )
/// ```
class CustomSyncfusionLineChart extends StatefulWidget {
  // ====================
  // 数据和基本配置
  // ====================

  /// 图表系列列表，支持多条线显示
  final List<SyncfusionLineSeriesData> series;

  /// 图表标题，显示在卡片顶部，必填参数
  final String title;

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

  /// 工具提示格式，默认 'point.x: point.y'
  /// 可使用占位符：series.name, point.x, point.y
  final String? tooltipFormat;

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

  /// 卡片高度，默认400
  final double? height;

  /// 卡片宽度，默认自适应
  final double? width;

  // ====================
  // 线图特有配置
  // ====================

  /// X轴标题
  final String? primaryXAxisTitle;

  /// Y轴标题
  final String? primaryYAxisTitle;

  /// Y轴数值格式化
  final NumberFormat? yAxisNumberFormat;

  /// X轴是否为数值轴（false为分类轴）
  final bool isNumericXAxis;

  /// X轴是否为日期时间轴
  final bool isDateTimeXAxis;

  /// 日期轴最小值。为空时由图表按数据自动计算。
  final DateTime? dateAxisMinimum;

  /// 日期轴最大值。为空时由图表按数据自动计算。
  final DateTime? dateAxisMaximum;

  /// 日期轴刻度间隔。为空时使用自动间隔。
  final sf.DateTimeIntervalType? dateAxisIntervalType;

  /// 日期轴标签格式。为空时使用图表默认格式。
  final DateFormat? dateAxisFormat;

  /// 是否启用平滑曲线
  final bool enableSmoothCurves;

  /// 数据点标记类型
  final sf.DataMarkerType markerType;

  /// 数据点标记大小
  final double markerSize;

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

  /// 为 false 时不包 Card。
  final bool showCard;

  /// 为 true 时不显示全屏按钮，标题和图形的左右内边距为 0。
  final bool flushHorizontal;

  /// 点中数据点时回传点下标，不是线的下标。为空则不给系列挂点击。
  final void Function(int pointIndex)? onPointTap;

  /// 轴标签。为空时沿用 11 号，不写颜色。
  final TextStyle? axisLabelStyle;

  /// 图例文字。为空时沿用 12 号，不写颜色。
  final TextStyle? legendTextStyle;

  /// 与 [selectedBorderColor] 同时非空时，该下标的标记画 2px 边。
  final int? selectedPointIndex;

  /// 选中标记的描边色。只改颜色和边宽，不改标记直径。
  final Color? selectedBorderColor;

  const CustomSyncfusionLineChart({
    super.key,
    // 必填参数
    required this.series,
    required this.title,
    // 显示选项
    this.showLegend = true,
    this.legendPosition = sf.LegendPosition.bottom,
    this.showDataLabels = false,
    this.enableTooltip = true,
    this.tooltipFormat,
    this.showGridLines = true,
    // 样式配置
    this.backgroundColor,
    this.titleStyle,
    this.margin,
    this.height = 400,
    this.width,
    // 线图特有配置
    this.primaryXAxisTitle,
    this.primaryYAxisTitle,
    this.yAxisNumberFormat,
    this.isNumericXAxis = false,
    this.isDateTimeXAxis = false,
    this.dateAxisMinimum,
    this.dateAxisMaximum,
    this.dateAxisIntervalType,
    this.dateAxisFormat,
    this.enableSmoothCurves = true,
    this.markerType = sf.DataMarkerType.circle,
    this.markerSize = 6,
    // 动画和交互
    this.enableAnimation = true,
    this.animationDuration = const Duration(milliseconds: 1500),
    this.scrollable = false,
    // 布局配置
    this.showPadding = true,
    this.showCard = true,
    this.flushHorizontal = false,
    this.onPointTap,
    this.axisLabelStyle,
    this.legendTextStyle,
    this.selectedPointIndex,
    this.selectedBorderColor,
  });

  /// 单线图便捷构造函数
  factory CustomSyncfusionLineChart.single({
    Key? key,
    required List<SyncfusionLineChartData> data,
    required String title,
    Color lineColor = Colors.blue,
    double lineWidth = 2.0,
    bool showMarkers = true,
    bool showLegend = false,
    sf.LegendPosition legendPosition = sf.LegendPosition.bottom,
    bool showDataLabels = false,
    bool enableTooltip = true,
    String? tooltipFormat,
    bool showGridLines = true,
    Color? backgroundColor,
    TextStyle? titleStyle,
    EdgeInsetsGeometry? margin,
    double? height = 400,
    double? width,
    String? primaryXAxisTitle,
    String? primaryYAxisTitle,
    NumberFormat? yAxisNumberFormat,
    bool isNumericXAxis = false,
    bool isDateTimeXAxis = false,
    bool enableSmoothCurves = true,
    sf.DataMarkerType markerType = sf.DataMarkerType.circle,
    double markerSize = 6,
    bool enableAnimation = true,
    Duration animationDuration = const Duration(milliseconds: 1500),
    bool scrollable = false,
    bool showPadding = true,
    bool showCard = true,
  }) {
    return CustomSyncfusionLineChart(
      key: key,
      series: [
        SyncfusionLineSeriesData(
          name: title,
          data: data,
          color: lineColor,
          width: lineWidth,
          showMarkers: showMarkers,
        ),
      ],
      title: title,
      showLegend: showLegend,
      legendPosition: legendPosition,
      showDataLabels: showDataLabels,
      enableTooltip: enableTooltip,
      tooltipFormat: tooltipFormat,
      showGridLines: showGridLines,
      backgroundColor: backgroundColor,
      titleStyle: titleStyle,
      margin: margin,
      height: height,
      width: width,
      primaryXAxisTitle: primaryXAxisTitle,
      primaryYAxisTitle: primaryYAxisTitle,
      yAxisNumberFormat: yAxisNumberFormat,
      isNumericXAxis: isNumericXAxis,
      isDateTimeXAxis: isDateTimeXAxis,
      enableSmoothCurves: enableSmoothCurves,
      markerType: markerType,
      markerSize: markerSize,
      enableAnimation: enableAnimation,
      animationDuration: animationDuration,
      scrollable: scrollable,
      showPadding: showPadding,
      showCard: showCard,
    );
  }

  @override
  State<CustomSyncfusionLineChart> createState() =>
      _CustomSyncfusionLineChartState();
}

class _CustomSyncfusionLineChartState extends State<CustomSyncfusionLineChart>
    with ChartCardMixin<CustomSyncfusionLineChart> {
  // ──────────────────────────────────────────────
  // ChartCardMixin abstract interface
  // ──────────────────────────────────────────────

  @override
  String? get chartTitle => widget.title;

  @override
  IconData get chartEmptyIcon => Icons.show_chart;

  @override
  bool chartNoData() {
    if (widget.series.isEmpty) return true;
    return widget.series.every(
      (s) => s.data.isEmpty || s.data.every((p) => p.y.abs() <= 0),
    );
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
  bool get chartShowCard => widget.showCard;

  @override
  bool get chartFlushHorizontal => widget.flushHorizontal;

  @override
  bool get chartEnableAnimation => widget.enableAnimation;

  @override
  String? get chartTooltipFormat => widget.tooltipFormat ?? 'point.x: point.y';

  @override
  String? get chartTooltipHeader => null;

  @override
  TextStyle get legendTextStyle =>
      widget.legendTextStyle ?? const TextStyle(fontSize: 12);

  final List<sf.ChartSeriesController<SyncfusionLineChartData, dynamic>>
  _markerControllers = [];

  TextStyle get _axisLabelStyle =>
      widget.axisLabelStyle ?? const TextStyle(fontSize: 11);

  bool get _selectionEnabled =>
      widget.selectedPointIndex != null && widget.selectedBorderColor != null;

  @override
  void initState() {
    super.initState();
    if (_selectionEnabled) _scheduleMarkerRefresh();
  }

  @override
  void didUpdateWidget(covariant CustomSyncfusionLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedPointIndex != widget.selectedPointIndex ||
        oldWidget.selectedBorderColor != widget.selectedBorderColor) {
      _scheduleMarkerRefresh();
    }
  }

  void _rememberMarkerRenderer(
    sf.ChartSeriesController<SyncfusionLineChartData, dynamic> controller,
  ) {
    if (_markerControllers.contains(controller)) return;
    _markerControllers.add(controller);
  }

  void _scheduleMarkerRefresh() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshSelectedMarkers();
    });
  }

  void _refreshSelectedMarkers() {
    _markerControllers.removeWhere(
      (sf.ChartSeriesController<SyncfusionLineChartData, dynamic> controller) =>
          !controller.seriesRenderer.attached,
    );
    for (final sf.ChartSeriesController<SyncfusionLineChartData, dynamic>
        controller
        in _markerControllers) {
      controller.seriesRenderer.markerContainer?.refresh();
    }
  }

  /// 库自己的标记回调。只改选中点的描边，不改直径，也不加透明热点。
  sf.ChartMarkerRenderCallback? _markerRender() {
    if (!_selectionEnabled) return null;
    return (sf.MarkerRenderArgs args) {
      if (args.pointIndex != widget.selectedPointIndex) return;
      args.borderColor = widget.selectedBorderColor;
      args.borderWidth = 2;
    };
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

  // ====================
  // 主构建方法
  // ====================

  @override
  Widget build(BuildContext context) {
    return buildCardView();
  }

  // ====================
  // 图表构建方法 (ChartCardMixin interface)
  // ====================

  /// 构建Syncfusion线图
  @override
  Widget buildSfChart() {
    return sf.SfCartesianChart(
      backgroundColor: Colors.transparent,

      // 图例配置
      legend: buildLegend(),

      // 工具提示配置
      tooltipBehavior: buildTooltipBehavior(),

      // 动画配置
      enableAxisAnimation: widget.enableAnimation,

      // X轴配置
      primaryXAxis: _buildPrimaryXAxis(),

      // Y轴配置
      primaryYAxis: _buildPrimaryYAxis(),

      // 缩放和平移行为
      zoomPanBehavior: _buildZoomPanBehavior(),

      // 数据系列
      series: _buildSeries(),
      onMarkerRender: _markerRender(),
    );
  }

  /// 构建全屏模式的图表
  @override
  Widget buildFullscreenSfChart() {
    return sf.SfCartesianChart(
      backgroundColor: Colors.transparent,
      legend: buildFullscreenLegend(),
      tooltipBehavior: buildTooltipBehavior(),
      enableAxisAnimation: widget.enableAnimation,

      // X轴配置（与普通模式相同）
      primaryXAxis: _buildPrimaryXAxis(),

      // Y轴配置（全屏模式优化）
      primaryYAxis: _buildFullscreenPrimaryYAxis(),

      // 全屏模式的边距设置，为图例和Y轴标题预留更多空间
      margin: const EdgeInsets.fromLTRB(40, 20, 40, 20),

      zoomPanBehavior: _buildZoomPanBehavior(),
      series: _buildSeries(),
      onMarkerRender: _markerRender(),
    );
  }

  // ====================
  // 轴构建方法
  // ====================

  /// 构建X轴
  sf.ChartAxis _buildPrimaryXAxis() {
    if (widget.isNumericXAxis) {
      return sf.NumericAxis(
        title: !chartIsCardView && widget.primaryXAxisTitle != null
            ? sf.AxisTitle(text: widget.primaryXAxisTitle!)
            : const sf.AxisTitle(text: ''),
        majorGridLines: widget.showGridLines
            ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
            : const sf.MajorGridLines(width: 0),
        labelStyle: _axisLabelStyle,
      );
    } else if (widget.isDateTimeXAxis) {
      return sf.DateTimeAxis(
        title: !chartIsCardView && widget.primaryXAxisTitle != null
            ? sf.AxisTitle(text: widget.primaryXAxisTitle!)
            : const sf.AxisTitle(text: ''),
        majorGridLines: widget.showGridLines
            ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
            : const sf.MajorGridLines(width: 0),
        labelStyle: _axisLabelStyle,
        minimum: widget.dateAxisMinimum,
        maximum: widget.dateAxisMaximum,
        intervalType:
            widget.dateAxisIntervalType ?? sf.DateTimeIntervalType.auto,
        dateFormat: widget.dateAxisFormat,
      );
    } else {
      return sf.CategoryAxis(
        title: !chartIsCardView && widget.primaryXAxisTitle != null
            ? sf.AxisTitle(text: widget.primaryXAxisTitle!)
            : const sf.AxisTitle(text: ''),
        majorGridLines: widget.showGridLines
            ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
            : const sf.MajorGridLines(width: 0),
        labelStyle: _axisLabelStyle,
      );
    }
  }

  /// 构建Y轴
  sf.NumericAxis _buildPrimaryYAxis() {
    return sf.NumericAxis(
      title: !chartIsCardView && widget.primaryYAxisTitle != null
          ? sf.AxisTitle(text: widget.primaryYAxisTitle!)
          : const sf.AxisTitle(text: ''),
      numberFormat: widget.yAxisNumberFormat,
      majorGridLines: widget.showGridLines
          ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
          : const sf.MajorGridLines(width: 0),
      labelStyle: _axisLabelStyle,
    );
  }

  /// 构建全屏模式的Y轴
  sf.NumericAxis _buildFullscreenPrimaryYAxis() {
    return sf.NumericAxis(
      title: widget.primaryYAxisTitle != null
          ? sf.AxisTitle(text: widget.primaryYAxisTitle!)
          : const sf.AxisTitle(text: ''),
      numberFormat: widget.yAxisNumberFormat,
      majorGridLines: widget.showGridLines
          ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
          : const sf.MajorGridLines(width: 0),
      labelStyle: _axisLabelStyle,
      labelAlignment: sf.LabelAlignment.center,
    );
  }

  // ====================
  // 缩放和平移
  // ====================

  /// 构建缩放和平移行为
  sf.ZoomPanBehavior? _buildZoomPanBehavior() {
    if (!widget.scrollable) {
      return null;
    }

    int totalDataPoints = widget.series.fold(
      0,
      (sum, series) => sum + series.data.length,
    );
    if (totalDataPoints <= 10) {
      return null;
    }

    return sf.ZoomPanBehavior(
      enablePinching: true,
      enablePanning: true,
      enableDoubleTapZooming: true,
      zoomMode: sf.ZoomMode.x,
    );
  }

  // ====================
  // 数据系列构建方法
  // ====================

  /// 构建数据系列
  List<sf.CartesianSeries> _buildSeries() {
    return widget.series.map((seriesData) {
      if (widget.enableSmoothCurves) {
        return _buildSplineSeries(seriesData);
      } else {
        return _buildLineSeries(seriesData);
      }
    }).toList();
  }

  /// 构建直线系列
  sf.LineSeries<SyncfusionLineChartData, dynamic> _buildLineSeries(
    SyncfusionLineSeriesData seriesData,
  ) {
    return sf.LineSeries<SyncfusionLineChartData, dynamic>(
      name: seriesData.name,
      dataSource: seriesData.data,
      xValueMapper: (SyncfusionLineChartData data, _) => data.x,
      yValueMapper: (SyncfusionLineChartData data, _) => data.y,
      color: seriesData.color,
      width: seriesData.width,
      dataLabelSettings: _buildDataLabelSettings(),
      markerSettings: _buildMarkerSettings(seriesData),
      animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
      onPointTap: _pointTap(),
      onRendererCreated: _rememberMarkerRenderer,
    );
  }

  /// 构建平滑曲线系列
  sf.SplineSeries<SyncfusionLineChartData, dynamic> _buildSplineSeries(
    SyncfusionLineSeriesData seriesData,
  ) {
    return sf.SplineSeries<SyncfusionLineChartData, dynamic>(
      name: seriesData.name,
      dataSource: seriesData.data,
      xValueMapper: (SyncfusionLineChartData data, _) => data.x,
      yValueMapper: (SyncfusionLineChartData data, _) => data.y,
      color: seriesData.color,
      width: seriesData.width,
      dataLabelSettings: _buildDataLabelSettings(),
      markerSettings: _buildMarkerSettings(seriesData),
      animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
      onPointTap: _pointTap(),
      onRendererCreated: _rememberMarkerRenderer,
    );
  }

  /// 构建数据标签设置
  sf.DataLabelSettings _buildDataLabelSettings() {
    return widget.showDataLabels
        ? const sf.DataLabelSettings(
            isVisible: true,
            textStyle: TextStyle(fontSize: 10),
            labelAlignment: sf.ChartDataLabelAlignment.auto,
          )
        : const sf.DataLabelSettings(isVisible: false);
  }

  /// 构建标记设置
  sf.MarkerSettings _buildMarkerSettings(SyncfusionLineSeriesData seriesData) {
    return seriesData.showMarkers
        ? sf.MarkerSettings(
            isVisible: true,
            shape: widget.markerType,
            width: widget.markerSize,
            height: widget.markerSize,
            color: seriesData.color,
            borderColor: seriesData.color,
          )
        : const sf.MarkerSettings(isVisible: false);
  }
}

// ====================
// 扩展方法
// ====================

/// 便捷构造函数，用于快速创建带有默认颜色的线图数据
extension SyncfusionLineChartDataExtension on SyncfusionLineChartData {
  /// 从Map创建线图数据列表
  ///
  /// 参数：
  /// - [dataMap]: 包含X值和Y值的映射
  static List<SyncfusionLineChartData> fromMap(Map<dynamic, double> dataMap) {
    return dataMap.entries.map((entry) {
      return SyncfusionLineChartData(x: entry.key, y: entry.value);
    }).toList();
  }

  /// 从数值列表创建线图数据
  ///
  /// 参数：
  /// - [xValues]: X轴值列表
  /// - [yValues]: Y轴值列表
  static List<SyncfusionLineChartData> fromLists(
    List<dynamic> xValues,
    List<double> yValues,
  ) {
    assert(xValues.length == yValues.length, 'X值和Y值列表长度必须相同');

    return List.generate(xValues.length, (index) {
      return SyncfusionLineChartData(x: xValues[index], y: yValues[index]);
    });
  }

  /// 从时间序列数据创建线图数据
  ///
  /// 参数：
  /// - [timeValues]: 时间列表
  /// - [yValues]: Y轴值列表
  static List<SyncfusionLineChartData> fromTimeSeries(
    List<DateTime> timeValues,
    List<double> yValues,
  ) {
    assert(timeValues.length == yValues.length, '时间和数值列表长度必须相同');

    return List.generate(timeValues.length, (index) {
      return SyncfusionLineChartData(x: timeValues[index], y: yValues[index]);
    });
  }
}
