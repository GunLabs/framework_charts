import 'package:flutter/material.dart';
import 'base_chart_mixin.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as sf;

/// Syncfusion柱状图数据模型
/// 用于定义柱状图中每个数据点的信息
class SyncfusionBarChartData {
  /// 标签文本，显示在X轴上
  final String label;

  /// 数值，决定柱子的高度
  final double value;

  /// 柱子的颜色
  final Color color;

  const SyncfusionBarChartData({
    required this.label,
    required this.value,
    required this.color,
  });
}

/// 自定义Syncfusion柱状图组件
///
/// 这是一个封装了Syncfusion图表库的柱状图组件，提供了统一的卡片样式布局
/// 和全屏显示功能。支持垂直和水平两种方向的柱状图。
///
/// 主要特性：
/// - 内置卡片样式布局（遵循StatisticsCard设计）
/// - 支持全屏模式（自动横屏显示，强制使用垂直柱状图）
/// - 垂直/水平柱状图切换
/// - 智能数据排序（全屏时自动优化数据显示顺序）
/// - 丰富的自定义选项
/// - 响应式手势处理
///
/// 全屏模式特性：
/// - 强制使用垂直柱状图以适配横屏显示
/// - 当原始图表为水平时，自动按数值排序数据
/// - 优化的轴标题和图例布局
///
/// 使用示例：
/// ```dart
/// CustomSyncfusionBarChart(
///   title: "销售数据",
///   data: [
///     SyncfusionBarChartData(label: "Jan", value: 100, color: Colors.blue),
///     SyncfusionBarChartData(label: "Feb", value: 150, color: Colors.green),
///   ],
///   primaryYAxisTitle: "销售额",
/// )
/// ```
class CustomSyncfusionBarChart extends StatefulWidget {
  // ====================
  // 数据和基本配置
  // ====================

  /// 图表数据列表，每个数据点包含标签、数值和颜色
  final List<SyncfusionBarChartData> data;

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

  /// 是否显示网格线
  final bool showGridLines;

  /// 全屏模式下的图例位置。
  /// 当为null时，沿用showLegend的设置；当不为null时，表示仅在全屏显示图例并使用该位置。
  final sf.LegendPosition? fullscreenLegendPosition;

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
  // 图表配置
  // ====================

  /// 是否为垂直柱状图，false为水平柱状图
  final bool isVertical;

  /// 柱子宽度（0.0-1.0）
  final double barWidth;

  /// 柱子间距（0.0-1.0）
  final double spacing;

  /// X轴标题
  final String? primaryXAxisTitle;

  /// Y轴标题
  final String? primaryYAxisTitle;

  // ====================
  // 动画和交互配置
  // ====================

  /// 是否启用动画
  final bool enableAnimation;

  /// 动画持续时间
  final Duration animationDuration;

  /// 是否支持滚动和缩放（数据量大时启用）
  final bool scrollable;

  /// 是否使用 Overlay 版本全屏（避免父树重建）
  final bool useOverlayFullscreen;

  // ====================
  // 布局配置
  // ====================

  /// 是否在图表周围添加内边距
  final bool showPadding;

  /// 为 false 时不包 Card。
  final bool showCard;

  /// 点中柱时回传柱下标。为空则不给系列挂点击。
  final void Function(int pointIndex)? onPointTap;

  /// 轴标签。为空时沿用 11 号，不写颜色。
  final TextStyle? axisLabelStyle;

  /// 图例文字。为空时沿用 12 号，不写颜色。
  final TextStyle? legendTextStyle;

  /// 与 [selectedBorderColor] 同时非空时，该下标的柱画 2px 边。
  final int? selectedPointIndex;

  /// 选中柱的描边色。
  final Color? selectedBorderColor;

  const CustomSyncfusionBarChart({
    super.key,
    // 必填参数
    required this.data,
    required this.title,
    // 显示选项
    this.showLegend = false,
    this.legendPosition = sf.LegendPosition.bottom,
    this.showDataLabels = true,
    this.enableTooltip = true,
    this.showGridLines = true,
    this.fullscreenLegendPosition,
    // 样式配置
    this.backgroundColor,
    this.titleStyle,
    this.margin,
    this.height = 400,
    this.width,
    // 图表配置
    this.isVertical = true,
    this.barWidth = 0.8,
    this.spacing = 0.1,
    this.primaryXAxisTitle,
    this.primaryYAxisTitle,
    // 动画和交互
    this.enableAnimation = true,
    this.animationDuration = const Duration(milliseconds: 1500),
    this.scrollable = false,
    this.useOverlayFullscreen = true,
    // 布局配置
    this.showPadding = true,
    this.showCard = true,
    this.onPointTap,
    this.axisLabelStyle,
    this.legendTextStyle,
    this.selectedPointIndex,
    this.selectedBorderColor,
  });

  @override
  State<CustomSyncfusionBarChart> createState() =>
      _CustomSyncfusionBarChartState();
}

class _CustomSyncfusionBarChartState extends State<CustomSyncfusionBarChart>
    with ChartCardMixin<CustomSyncfusionBarChart> {
  // ──────────────────────────────────────────────
  // ChartCardMixin abstract interface
  // ──────────────────────────────────────────────

  @override
  String? get chartTitle => widget.title;

  @override
  IconData get chartEmptyIcon => Icons.bar_chart_outlined;

  @override
  bool chartNoData() {
    if (widget.data.isEmpty) return true;
    return widget.data.every((e) => e.value.abs() <= 0);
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
  sf.LegendPosition? get chartFullscreenLegendPosition =>
      widget.fullscreenLegendPosition;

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
  bool get chartEnableAnimation => widget.enableAnimation;

  @override
  String? get chartTooltipFormat => null;

  @override
  String? get chartTooltipHeader => '';

  @override
  TextStyle get legendTextStyle =>
      widget.legendTextStyle ?? const TextStyle(fontSize: 12);

  TextStyle get _axisLabelStyle =>
      widget.axisLabelStyle ?? const TextStyle(fontSize: 11);

  final List<_SelectableBarRenderer> _barRenderers = [];

  bool get _selectionEnabled =>
      widget.selectedPointIndex != null && widget.selectedBorderColor != null;

  @override
  void initState() {
    super.initState();
    if (_selectionEnabled) _scheduleBorderRefresh();
  }

  @override
  void didUpdateWidget(covariant CustomSyncfusionBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedPointIndex != widget.selectedPointIndex ||
        oldWidget.selectedBorderColor != widget.selectedBorderColor) {
      _scheduleBorderRefresh();
    }
  }

  void _scheduleBorderRefresh() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _barRenderers.removeWhere(
        (_SelectableBarRenderer renderer) => !renderer.attached,
      );
      for (final _SelectableBarRenderer renderer in _barRenderers) {
        renderer.refreshSelection();
      }
    });
  }

  sf.ColumnSeriesRenderer<SyncfusionBarChartData, String> _columnRenderer(
    sf.ChartSeries<SyncfusionBarChartData, String> _,
  ) {
    return _SelectedColumnRenderer(() => widget, _barRenderers);
  }

  sf.BarSeriesRenderer<SyncfusionBarChartData, String> _barRenderer(
    sf.ChartSeries<SyncfusionBarChartData, String> _,
  ) {
    return _SelectedBarRenderer(() => widget, _barRenderers);
  }

  /// 空回调不挂点击。图例模式下一柱一系列，下标用数据里的原位置。
  sf.ChartPointInteractionCallback? _tapAt(int pointIndex) {
    final void Function(int pointIndex)? tap = widget.onPointTap;
    if (tap == null || pointIndex < 0) return null;
    return (sf.ChartPointDetails details) {
      tap(pointIndex);
    };
  }

  sf.ChartPointInteractionCallback? _tapIn(List<SyncfusionBarChartData> data) {
    final void Function(int pointIndex)? tap = widget.onPointTap;
    if (tap == null) return null;
    return (sf.ChartPointDetails details) {
      final int? visual = details.pointIndex;
      if (visual == null || visual < 0 || visual >= data.length) return;
      final int original = widget.data.indexOf(data[visual]);
      if (original < 0) return;
      tap(original);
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

  /// 构建Syncfusion图表
  ///
  /// 水平柱状图使用GestureDetector只阻止拖拽手势，但允许点击显示Tooltip。
  @override
  Widget buildSfChart() {
    if (!widget.isVertical) {
      // 水平柱状图：只阻止拖拽手势，但允许点击手势（用于Tooltip）
      return GestureDetector(
        onPanStart: (_) {}, // 拦截拖拽开始事件，防止与外层滚动冲突
        onPanUpdate: (_) {}, // 拦截拖拽更新事件
        onPanEnd: (_) {}, // 拦截拖拽结束事件
        child: _buildSfChartWidget(),
      );
    }

    // 垂直柱状图：正常处理触摸事件
    return _buildSfChartWidget();
  }

  /// 构建Syncfusion柱状图widget
  Widget _buildSfChartWidget() {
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
    );
  }

  /// 构建全屏模式的图表
  @override
  Widget buildFullscreenSfChart() {
    final bool perPointLegend =
        widget.fullscreenLegendPosition != null || widget.showLegend;
    return sf.SfCartesianChart(
      backgroundColor: Colors.transparent,
      legend: buildFullscreenLegend(),
      tooltipBehavior: buildTooltipBehavior(),
      enableAxisAnimation: widget.enableAnimation,
      // 关闭并排布局，让单点系列在其分类槽位使用完整宽度
      enableSideBySideSeriesPlacement: perPointLegend ? false : true,

      // X轴配置（与普通模式相同）
      primaryXAxis: _buildPrimaryXAxis(),

      // Y轴配置（全屏模式优化）
      primaryYAxis: _buildFullscreenPrimaryYAxis(),

      // 全屏模式的边距设置，为图例和Y轴标题预留更多空间
      margin: const EdgeInsets.fromLTRB(40, 20, 40, 20),

      zoomPanBehavior: _buildZoomPanBehavior(),
      series: _buildFullscreenSeries(),
    );
  }

  // ====================
  // 轴构建方法
  // ====================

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
      labelRotation: widget.isVertical && widget.data.length > 8 ? -45 : 0,
      labelStyle: _axisLabelStyle,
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
      labelStyle: _axisLabelStyle,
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
                fontWeight: FontWeight.bold,
              ),
            )
          : const sf.AxisTitle(text: ''),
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
    if (!widget.scrollable || widget.data.length <= 10) {
      return null;
    }

    if (widget.isVertical) {
      return sf.ZoomPanBehavior(
        enablePinching: true,
        enablePanning: true,
        enableDoubleTapZooming: true,
        zoomMode: sf.ZoomMode.x,
      );
    } else {
      return sf.ZoomPanBehavior(
        enablePinching: false,
        enablePanning: false,
        enableDoubleTapZooming: false,
      );
    }
  }

  // ====================
  // 数据系列构建方法
  // ====================

  /// 构建数据系列
  List<sf.CartesianSeries> _buildSeries() {
    if (widget.showLegend) {
      return widget.data.map((dataPoint) {
        return widget.isVertical
            ? _buildColumnSeriesForLegend(dataPoint)
            : _buildBarSeriesForLegend(dataPoint);
      }).toList();
    } else {
      return [widget.isVertical ? _buildColumnSeries() : _buildBarSeries()];
    }
  }

  /// 构建垂直柱状图系列（用于不显示图例的情况）
  sf.ColumnSeries<SyncfusionBarChartData, String> _buildColumnSeries() {
    return sf.ColumnSeries<SyncfusionBarChartData, String>(
      dataSource: widget.data,
      xValueMapper: (SyncfusionBarChartData data, _) => data.label,
      yValueMapper: (SyncfusionBarChartData data, _) => data.value,
      pointColorMapper: (SyncfusionBarChartData data, _) => data.color,
      dataLabelSettings: _buildDataLabelSettings(),
      width: widget.barWidth,
      spacing: widget.spacing,
      animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      onPointTap: _tapIn(widget.data),
      onCreateRenderer: _columnRenderer,
    );
  }

  /// 构建水平条形图系列（用于不显示图例的情况）
  sf.BarSeries<SyncfusionBarChartData, String> _buildBarSeries() {
    return sf.BarSeries<SyncfusionBarChartData, String>(
      dataSource: widget.data,
      xValueMapper: (SyncfusionBarChartData data, _) => data.label,
      yValueMapper: (SyncfusionBarChartData data, _) => data.value,
      pointColorMapper: (SyncfusionBarChartData data, _) => data.color,
      dataLabelSettings: _buildDataLabelSettings(),
      width: widget.barWidth,
      spacing: widget.spacing,
      animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      onPointTap: _tapIn(widget.data),
      onCreateRenderer: _barRenderer,
    );
  }

  /// 构建单个数据点的垂直柱状图系列（用于显示图例）
  sf.ColumnSeries<SyncfusionBarChartData, String> _buildColumnSeriesForLegend(
    SyncfusionBarChartData dataPoint,
  ) {
    return sf.ColumnSeries<SyncfusionBarChartData, String>(
      name: dataPoint.label,
      dataSource: [dataPoint],
      xValueMapper: (SyncfusionBarChartData data, _) => data.label,
      yValueMapper: (SyncfusionBarChartData data, _) => data.value,
      color: dataPoint.color,
      dataLabelSettings: _buildDataLabelSettings(),
      width: widget.barWidth,
      spacing: widget.spacing,
      animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      onPointTap: _tapAt(widget.data.indexOf(dataPoint)),
      onCreateRenderer: _columnRenderer,
    );
  }

  /// 构建单个数据点的水平条形图系列（用于显示图例）
  sf.BarSeries<SyncfusionBarChartData, String> _buildBarSeriesForLegend(
    SyncfusionBarChartData dataPoint,
  ) {
    return sf.BarSeries<SyncfusionBarChartData, String>(
      name: dataPoint.label,
      dataSource: [dataPoint],
      xValueMapper: (SyncfusionBarChartData data, _) => data.label,
      yValueMapper: (SyncfusionBarChartData data, _) => data.value,
      color: dataPoint.color,
      dataLabelSettings: _buildDataLabelSettings(),
      width: widget.barWidth,
      spacing: widget.spacing,
      animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      onPointTap: _tapAt(widget.data.indexOf(dataPoint)),
      onCreateRenderer: _barRenderer,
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

  // ====================
  // 全屏模式系列构建
  // ====================

  /// 构建全屏模式的数据系列
  List<sf.CartesianSeries> _buildFullscreenSeries() {
    final sortedData = _getSortedData();

    if (widget.fullscreenLegendPosition != null || widget.showLegend) {
      return sortedData.map((dataPoint) {
        return _buildColumnSeriesForLegend(dataPoint);
      }).toList();
    } else {
      return [_buildFullscreenColumnSeries(sortedData)];
    }
  }

  /// 获取排序后的数据
  List<SyncfusionBarChartData> _getSortedData() {
    const useVerticalChart = true;

    if (useVerticalChart != widget.isVertical) {
      return widget.data.reversed.toList();
    }

    return widget.data;
  }

  /// 构建全屏模式的垂直柱状图系列（单一系列）
  sf.ColumnSeries<SyncfusionBarChartData, String> _buildFullscreenColumnSeries(
    List<SyncfusionBarChartData> data,
  ) {
    return sf.ColumnSeries<SyncfusionBarChartData, String>(
      dataSource: data,
      xValueMapper: (SyncfusionBarChartData data, _) => data.label,
      yValueMapper: (SyncfusionBarChartData data, _) => data.value,
      pointColorMapper: (SyncfusionBarChartData data, _) => data.color,
      dataLabelSettings: _buildDataLabelSettings(),
      width: widget.barWidth,
      spacing: widget.spacing,
      animationDuration: widget.animationDuration.inMilliseconds.toDouble(),
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      onPointTap: _tapIn(data),
      onCreateRenderer: _columnRenderer,
    );
  }
}

/// 系列级描边会画到每一根柱上，所以只在选中的那一段补 2px 边。
abstract class _SelectableBarRenderer {
  bool get attached;
  void refreshSelection();
}

void _paintSelectedBarBorder(
  sf.ChartSegment segment,
  CustomSyncfusionBarChart chart,
  List<SyncfusionBarChartData>? source,
) {
  final Color? color = chart.selectedBorderColor;
  final int? selected = chart.selectedPointIndex;
  if (color == null || selected == null || source == null) return;
  if (selected < 0 || selected >= chart.data.length) return;
  final int visual = source.indexOf(chart.data[selected]);
  if (visual < 0 || segment.currentSegmentIndex != visual) return;
  segment.strokePaint
    ..color = color
    ..strokeWidth = 2;
}

class _SelectedColumnRenderer
    extends sf.ColumnSeriesRenderer<SyncfusionBarChartData, String>
    implements _SelectableBarRenderer {
  _SelectedColumnRenderer(this._chart, List<_SelectableBarRenderer> registry) {
    registry.add(this);
  }

  final CustomSyncfusionBarChart Function() _chart;

  @override
  void refreshSelection() {
    if (!attached) return;
    markNeedsSegmentsPaint();
  }

  @override
  void customizeSegment(sf.ChartSegment segment) {
    super.customizeSegment(segment);
    _paintSelectedBarBorder(segment, _chart(), dataSource);
  }
}

class _SelectedBarRenderer
    extends sf.BarSeriesRenderer<SyncfusionBarChartData, String>
    implements _SelectableBarRenderer {
  _SelectedBarRenderer(this._chart, List<_SelectableBarRenderer> registry) {
    registry.add(this);
  }

  final CustomSyncfusionBarChart Function() _chart;

  @override
  void refreshSelection() {
    if (!attached) return;
    markNeedsSegmentsPaint();
  }

  @override
  void customizeSegment(sf.ChartSegment segment) {
    super.customizeSegment(segment);
    _paintSelectedBarBorder(segment, _chart(), dataSource);
  }
}
