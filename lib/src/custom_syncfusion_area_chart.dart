import 'package:flutter/material.dart';
import 'package:framework/framework_core.dart';
import 'base_chart_mixin.dart';
import 'fullscreen_chart_overlay.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as sf;

/// Syncfusion 面积图数据点
class SyncfusionAreaChartData {
  /// X 轴值（可为 String/num/DateTime）
  final dynamic x;

  /// Y 轴值
  final double y;

  /// 可选颜色（优先级低于系列颜色）
  final Color? color;

  const SyncfusionAreaChartData({
    required this.x,
    required this.y,
    this.color,
  });
}

/// 面积图系列数据
class SyncfusionAreaSeriesData {
  final String name;
  final List<SyncfusionAreaChartData> data;
  final Color color;
  final double opacity; // 填充不透明度
  final bool showMarkers;

  const SyncfusionAreaSeriesData({
    required this.name,
    required this.data,
    required this.color,
    this.opacity = 0.5,
    this.showMarkers = false,
  });
}

/// 自定义 Syncfusion 面积图组件（与业务无关）
///
/// - 统一卡片布局、全屏切换
/// - 支持分类/数值/时间轴
/// - 可切换普通 Area 与 SplineArea（平滑）
class CustomSyncfusionAreaChart extends StatefulWidget {
  // 数据
  final List<SyncfusionAreaSeriesData> series;
  final String title;

  // 显示选项
  final bool showLegend;
  final sf.LegendPosition legendPosition;
  final bool showDataLabels;
  final Color? dataLabelColor; // 固定数据标签颜色（若提供，优先使用）
  final bool enableTooltip;
  final String? tooltipFormat; // 'series.name: point.y' / 'point.x: point.y'
  final bool showGridLines;

  // 样式
  final Color? backgroundColor;
  final TextStyle? titleStyle;
  final EdgeInsetsGeometry? margin;
  final double? height;
  final double? width;

  // 轴设置
  final String? primaryXAxisTitle;
  final String? primaryYAxisTitle;
  final bool isNumericXAxis;
  final bool isDateTimeXAxis;

  // 系列样式
  final bool enableSmoothCurves; // 使用 SplineArea
  final sf.DataMarkerType markerType;
  final double markerSize;

  // 动画/交互
  final bool enableAnimation;
  final Duration animationDuration;
  final bool scrollable; // 数据多时允许缩放/平移

  // 布局
  final bool showPadding;

  const CustomSyncfusionAreaChart({
    super.key,
    required this.series,
    required this.title,
    this.showLegend = true,
    this.legendPosition = sf.LegendPosition.bottom,
    this.showDataLabels = false,
  this.dataLabelColor,
    this.enableTooltip = true,
    this.tooltipFormat,
    this.showGridLines = true,
    this.backgroundColor,
    this.titleStyle,
    this.margin,
    this.height = 400,
    this.width,
    this.primaryXAxisTitle,
    this.primaryYAxisTitle,
    this.isNumericXAxis = false,
    this.isDateTimeXAxis = false,
    this.enableSmoothCurves = false,
    this.markerType = sf.DataMarkerType.circle,
    this.markerSize = 5,
    this.enableAnimation = true,
    this.animationDuration = const Duration(milliseconds: 1200),
    this.scrollable = false,
    this.showPadding = true,
  });

  /// 单系列便捷构造
  factory CustomSyncfusionAreaChart.single({
    Key? key,
    required List<SyncfusionAreaChartData> data,
    required String title,
    Color color = Colors.blue,
    double opacity = 0.5,
    bool showMarkers = false,
    // 共享配置
    bool showLegend = false,
    sf.LegendPosition legendPosition = sf.LegendPosition.bottom,
    bool showDataLabels = false,
  Color? dataLabelColor,
    bool enableTooltip = true,
    String? tooltipFormat,
    bool showGridLines = true,
    Color? backgroundColor,
    TextStyle? titleStyle,
    EdgeInsetsGeometry? margin,
    double? height = 300,
    double? width,
    String? primaryXAxisTitle,
    String? primaryYAxisTitle,
    bool isNumericXAxis = false,
    bool isDateTimeXAxis = false,
    bool enableSmoothCurves = false,
    sf.DataMarkerType markerType = sf.DataMarkerType.circle,
    double markerSize = 5,
    bool enableAnimation = true,
    Duration animationDuration = const Duration(milliseconds: 1200),
    bool scrollable = false,
    bool showPadding = true,
  }) {
    return CustomSyncfusionAreaChart(
      key: key,
      series: [
        SyncfusionAreaSeriesData(
          name: title,
          data: data,
          color: color,
          opacity: opacity,
          showMarkers: showMarkers,
        ),
      ],
      title: title,
      showLegend: showLegend,
      legendPosition: legendPosition,
      showDataLabels: showDataLabels,
  dataLabelColor: dataLabelColor,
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
      isNumericXAxis: isNumericXAxis,
      isDateTimeXAxis: isDateTimeXAxis,
      enableSmoothCurves: enableSmoothCurves,
      markerType: markerType,
      markerSize: markerSize,
      enableAnimation: enableAnimation,
      animationDuration: animationDuration,
      scrollable: scrollable,
      showPadding: showPadding,
    );
  }

  @override
  State<CustomSyncfusionAreaChart> createState() => _CustomSyncfusionAreaChartState();
}

class _CustomSyncfusionAreaChartState extends State<CustomSyncfusionAreaChart>
    with ChartCardMixin<CustomSyncfusionAreaChart> {
  int _renderNonce = 0; // 用于强制重建图表，避免内部状态遗留

  // ──────────────────────────────────────────────
  // ChartCardMixin abstract interface
  // ──────────────────────────────────────────────

  @override
  String? get chartTitle => widget.title;

  @override
  IconData get chartEmptyIcon => Icons.area_chart;

  @override
  bool chartNoData() {
    if (widget.series.isEmpty) return true;
    // 所有系列无数据或所有点y值为0/<=0
    return widget.series
        .every((s) => s.data.isEmpty || s.data.every((p) => p.y.abs() <= 0));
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
  String? get chartTooltipFormat => widget.tooltipFormat ?? 'point.x: point.y';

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
  // Fullscreen (override to add _renderNonce++)
  // ──────────────────────────────────────────────

  @override
  void enterFullscreen() async {
    try {
      if (!mounted) return;
      HapticService.instance.lightFeedback();
      await FullscreenChartOverlay.show(
        context: context,
        title: chartTitle ?? '',
        chartBuilder: (ctx) => buildFullscreenSfChart(),
        orientationMode: FullscreenOrientationMode.rotateContent,
        enableLandscape: chartFullscreenLandscape,
        hideStatusBar: true,
        onEnter: () {
          if (!mounted) return;
          setState(() => chartIsCardView = false);
        },
        onExit: () {
          if (!mounted) return;
          setState(() {
            chartIsCardView = true;
            _renderNonce++; // 强制重建，清理全屏遗留
          });
        },
      );
    } catch (e) {
      LogService.instance.error('CustomSyncfusionAreaChart', 'Failed to enter fullscreen', error: e);
    }
  }

  // ──────────────────────────────────────────────
  // Chart-specific Syncfusion builders
  // ──────────────────────────────────────────────

  @override
  Widget buildSfChart() {
    return sf.SfCartesianChart(
      key: ValueKey('area_card_${widget.title}_$_renderNonce'),
      backgroundColor: Colors.transparent,
      legend: buildLegend(),
      tooltipBehavior: buildTooltipBehavior(),
      enableAxisAnimation: widget.enableAnimation,
      primaryXAxis: _buildPrimaryXAxis(),
      primaryYAxis: _buildPrimaryYAxis(),
      zoomPanBehavior: _buildZoomPanBehavior(),
      onMarkerRender: _handleMarkerRender,
      onDataLabelRender: _handleDataLabelRender,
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
    final chart = sf.SfCartesianChart(
      key: ValueKey('area_full_${widget.title}'),
      backgroundColor: Colors.transparent,
      legend: buildFullscreenLegend(),
      tooltipBehavior: buildTooltipBehavior(),
      enableAxisAnimation: widget.enableAnimation,
      primaryXAxis: _buildPrimaryXAxis(),
      primaryYAxis: _buildFullscreenPrimaryYAxis(),
      margin: const EdgeInsets.fromLTRB(40, 20, 40, 20),
      zoomPanBehavior: _buildZoomPanBehavior(),
      onMarkerRender: _handleMarkerRender,
      onDataLabelRender: _handleDataLabelRender,
      series: _buildSeries(),
    );
    // 确保在全屏下拥有明确的布局约束，避免 Legend/PlotArea 布局错误
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: chart,
        );
      },
    );
  }

  // ──────────────────────────────────────────────
  // Marker & DataLabel callbacks
  // ──────────────────────────────────────────────

  // 根据数据点颜色自定义 Marker 颜色（假定单系列或使用第一个系列）
  void _handleMarkerRender(sf.MarkerRenderArgs args) {
  final int? pIdx = args.pointIndex;
  if (pIdx == null) return;
    if (widget.series.isEmpty) return;
    final series = widget.series.first;
  if (pIdx < 0 || pIdx >= series.data.length) return;
  final c = series.data[pIdx].color;
    if (c != null) {
      args.color = c;
      args.borderColor = c;
    }
  }

  // 根据数据点颜色自定义数据标签颜色（假定单系列或使用第一个系列）
  void _handleDataLabelRender(sf.DataLabelRenderArgs args) {
    // 若提供了固定的数据标签颜色，则优先使用并不再按点覆写
    if (widget.dataLabelColor != null) {
      final ts = args.textStyle;
      args.textStyle = TextStyle(
        color: widget.dataLabelColor,
        fontSize: ts.fontSize,
        fontWeight: ts.fontWeight,
        fontStyle: ts.fontStyle,
        fontFamily: ts.fontFamily,
      );
      return;
    }
    // 否则按每个数据点的颜色设置（仅当该点指定了颜色）
    final int pIdx = args.pointIndex;
    if (widget.series.isEmpty) return;
    final series = widget.series.first;
    if (pIdx < 0 || pIdx >= series.data.length) return;
    final c = series.data[pIdx].color;
    if (c != null) {
      final ts = args.textStyle;
      args.textStyle = TextStyle(
        color: c,
        fontSize: ts.fontSize,
        fontWeight: ts.fontWeight,
        fontStyle: ts.fontStyle,
        fontFamily: ts.fontFamily,
      );
    }
  }

  // ──────────────────────────────────────────────
  // Axis builders
  // ──────────────────────────────────────────────

  sf.ChartAxis _buildPrimaryXAxis() {
    if (widget.isNumericXAxis) {
      return sf.NumericAxis(
    title: chartIsCardView
      ? const sf.AxisTitle(text: '')
      : (widget.primaryXAxisTitle != null
        ? sf.AxisTitle(text: widget.primaryXAxisTitle!)
        : const sf.AxisTitle(text: '')),
        majorGridLines: widget.showGridLines
            ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
            : const sf.MajorGridLines(width: 0),
        labelStyle: const TextStyle(fontSize: 11),
      );
    } else if (widget.isDateTimeXAxis) {
      return sf.DateTimeAxis(
    title: chartIsCardView
      ? const sf.AxisTitle(text: '')
      : (widget.primaryXAxisTitle != null
        ? sf.AxisTitle(text: widget.primaryXAxisTitle!)
        : const sf.AxisTitle(text: '')),
        majorGridLines: widget.showGridLines
            ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
            : const sf.MajorGridLines(width: 0),
        labelStyle: const TextStyle(fontSize: 11),
      );
    } else {
      return sf.CategoryAxis(
    title: chartIsCardView
      ? const sf.AxisTitle(text: '')
      : (widget.primaryXAxisTitle != null
        ? sf.AxisTitle(text: widget.primaryXAxisTitle!)
        : const sf.AxisTitle(text: '')),
        majorGridLines: widget.showGridLines
            ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
            : const sf.MajorGridLines(width: 0),
        labelStyle: const TextStyle(fontSize: 11),
      );
    }
  }

  sf.NumericAxis _buildPrimaryYAxis() {
    return sf.NumericAxis(
    title: chartIsCardView
      ? const sf.AxisTitle(text: '')
      : (widget.primaryYAxisTitle != null
        ? sf.AxisTitle(text: widget.primaryYAxisTitle!)
        : const sf.AxisTitle(text: '')),
      majorGridLines: widget.showGridLines
          ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
          : const sf.MajorGridLines(width: 0),
      labelStyle: const TextStyle(fontSize: 11),
    );
  }

  sf.NumericAxis _buildFullscreenPrimaryYAxis() {
    return sf.NumericAxis(
      title: widget.primaryYAxisTitle != null
          ? sf.AxisTitle(
              text: widget.primaryYAxisTitle!,
              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            )
          : const sf.AxisTitle(text: ''),
      majorGridLines: widget.showGridLines
          ? const sf.MajorGridLines(width: 0.5, color: Colors.grey)
          : const sf.MajorGridLines(width: 0),
      labelStyle: const TextStyle(fontSize: 11),
      labelAlignment: sf.LabelAlignment.center,
    );
  }

  // ──────────────────────────────────────────────
  // Zoom / Pan
  // ──────────────────────────────────────────────

  sf.ZoomPanBehavior? _buildZoomPanBehavior() {
    if (!widget.scrollable) return null;
    int total = widget.series.fold(0, (sum, s) => sum + s.data.length);
    if (total <= 10) return null;
    return sf.ZoomPanBehavior(
      enablePinching: true,
      enablePanning: true,
      enableDoubleTapZooming: true,
      zoomMode: sf.ZoomMode.x,
    );
  }

  // ──────────────────────────────────────────────
  // Series builders
  // ──────────────────────────────────────────────

  List<sf.CartesianSeries> _buildSeries() {
    return widget.series.map((s) {
      return widget.enableSmoothCurves
          ? _buildSplineAreaSeries(s)
          : _buildAreaSeries(s);
    }).toList();
  }

  sf.AreaSeries<SyncfusionAreaChartData, dynamic> _buildAreaSeries(
      SyncfusionAreaSeriesData s) {
    return sf.AreaSeries<SyncfusionAreaChartData, dynamic>(
      name: s.name,
      dataSource: s.data,
      xValueMapper: (SyncfusionAreaChartData d, _) => d.x,
      yValueMapper: (SyncfusionAreaChartData d, _) => d.y,
  color: s.color.withValues(alpha: s.opacity),
  gradient: _buildZoneGradient(s),
      borderColor: s.color,
      borderWidth: 2,
      dataLabelSettings: _buildDataLabelSettings(),
      markerSettings: _buildMarkerSettings(s),
      animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
    );
  }

  sf.SplineAreaSeries<SyncfusionAreaChartData, dynamic> _buildSplineAreaSeries(
      SyncfusionAreaSeriesData s) {
    return sf.SplineAreaSeries<SyncfusionAreaChartData, dynamic>(
      name: s.name,
      dataSource: s.data,
      xValueMapper: (SyncfusionAreaChartData d, _) => d.x,
      yValueMapper: (SyncfusionAreaChartData d, _) => d.y,
      color: s.color.withValues(alpha: s.opacity),
      gradient: _buildZoneGradient(s),
      borderColor: s.color,
      borderWidth: 2,
      dataLabelSettings: _buildDataLabelSettings(),
      markerSettings: _buildMarkerSettings(s),
      animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
    );
  }

  /// 构建分段着色渐变：按数据点顺序在 X 方向分段填充颜色
  LinearGradient _buildZoneGradient(SyncfusionAreaSeriesData s) {
    final count = s.data.length;
    if (count == 0) {
      return const LinearGradient(colors: [Colors.transparent]);
    }
    final List<Color> pointColors = [
      for (final d in s.data) (d.color ?? s.color).withValues(alpha: s.opacity)
    ];
    final List<Color> colors = <Color>[];
    final List<double> stops = <double>[];
    const double epsilon = 1e-6;
    for (int i = 0; i < count; i++) {
      final double start = i / count;
      final double end = (i + 1) / count;
      final c = pointColors[i];
      final double s1 = (i == 0) ? 0.0 : (start + epsilon).clamp(0.0, 1.0);
      final double e1 = (i == count - 1) ? 1.0 : (end - epsilon).clamp(0.0, 1.0);
      colors.addAll([c, c]);
      stops.addAll([s1, e1]);
    }
    if (colors.isEmpty) {
      return LinearGradient(colors: [s.color.withValues(alpha: s.opacity)]);
    }
    return LinearGradient(
      colors: colors,
      stops: stops,
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    );
  }

  sf.DataLabelSettings _buildDataLabelSettings() {
    return widget.showDataLabels
        ? sf.DataLabelSettings(
            isVisible: true,
            textStyle: TextStyle(fontSize: 10, color: widget.dataLabelColor),
            labelAlignment: sf.ChartDataLabelAlignment.auto,
          )
        : const sf.DataLabelSettings(isVisible: false);
  }

  sf.MarkerSettings _buildMarkerSettings(SyncfusionAreaSeriesData s) {
    return s.showMarkers
        ? sf.MarkerSettings(
            isVisible: true,
            shape: widget.markerType,
            width: widget.markerSize,
            height: widget.markerSize,
            color: s.color,
            borderColor: s.color,
          )
        : const sf.MarkerSettings(isVisible: false);
  }
}

// 便捷构造扩展
extension SyncfusionAreaChartDataExtension on SyncfusionAreaChartData {
  static List<SyncfusionAreaChartData> fromMap(Map<dynamic, double> dataMap) {
    return dataMap.entries
        .map((e) => SyncfusionAreaChartData(x: e.key, y: e.value))
        .toList();
  }

  static List<SyncfusionAreaChartData> fromLists(
    List<dynamic> xValues,
    List<double> yValues,
  ) {
    assert(xValues.length == yValues.length);
    return List.generate(xValues.length,
        (i) => SyncfusionAreaChartData(x: xValues[i], y: yValues[i]));
  }

  static List<SyncfusionAreaChartData> fromTimeSeries(
    List<DateTime> xValues,
    List<double> yValues,
  ) {
    assert(xValues.length == yValues.length);
    return List.generate(xValues.length,
        (i) => SyncfusionAreaChartData(x: xValues[i], y: yValues[i]));
  }
}
