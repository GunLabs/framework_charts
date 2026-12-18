import 'package:flutter/material.dart';
import 'package:framework/framework_core.dart';
import 'base_chart_mixin.dart';
import 'fullscreen_chart_overlay.dart';
import 'fullscreen_chart_view.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as sf;
import 'package:intl/intl.dart';

/// 双系列柱状图数据模型
/// 用于定义双系列柱状图中每个类别的两个数值
class SyncfusionDualBarChartData {
  /// 类别标签，显示在X轴上
  final String category;

  /// 第一个系列的数值
  final double primaryValue;

  /// 第二个系列的数值
  final double secondaryValue;

  /// 第一个系列的颜色（可选，会使用默认主题色）
  final Color? primaryColor;

  /// 第二个系列的颜色（可选，会使用默认主题色）
  final Color? secondaryColor;

  const SyncfusionDualBarChartData({
    required this.category,
    required this.primaryValue,
    required this.secondaryValue,
    this.primaryColor,
    this.secondaryColor,
  });
}

/// 自定义Syncfusion双系列柱状图组件
///
/// 这是一个专门用于显示两个相关数据系列的柱状图组件，
/// 每个类别显示两个并排的柱子，适合对比分析。
///
/// 主要特性：
/// - 内置卡片样式布局（遵循StatisticsCard设计）
/// - 支持全屏模式（自动横屏显示）
/// - 并排显示两个系列的柱状图
/// - 丰富的自定义选项和动画效果
/// - 响应式设计
///
/// 使用场景：
/// - 平均值 vs 总值对比
/// - 实际值 vs 预期值对比
/// - 任何需要双指标并排对比的数据可视化
///
/// 使用示例：
/// ```dart
/// CustomSyncfusionDualBarChart(
///   title: "平均耗时 vs 总耗时分析",
///   data: [
///     SyncfusionDualBarChartData(
///       category: "周一",
///       primaryValue: 2.5,
///       secondaryValue: 48.0
///     ),
///   ],
///   primarySeriesName: "平均耗时",
///   secondarySeriesName: "总耗时",
/// )
/// ```
class CustomSyncfusionDualBarChart extends StatefulWidget {
  // ====================
  // 数据和基本配置
  // ====================

  /// 双系列图表数据列表，每个数据点包含类别和两个数值
  final List<SyncfusionDualBarChartData> data;

  /// 图表标题，显示在卡片顶部，必填参数
  final String title;

  /// 第一个系列的名称（图例显示）
  final String primarySeriesName;

  /// 第二个系列的名称（图例显示）
  final String secondarySeriesName;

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
  final double columnWidth;

  /// 系列之间的间距（0.0-1.0）
  final double columnSpacing;

  /// X轴标题
  final String? primaryXAxisTitle;

  /// Y轴标题
  final String? primaryYAxisTitle;

  /// 第二个Y轴标题（用于双Y轴情况）
  final String? secondaryYAxisTitle;

  /// 是否使用双Y轴（当两个系列数值范围差异很大时使用）
  final bool useDualYAxis;

  /// Y轴最大值，如果为null则自动计算
  final double? yAxisMaximum;

  /// 第二个Y轴最大值（仅在useDualYAxis为true时有效）
  final double? secondaryYAxisMaximum;

  /// 第一个系列的默认颜色
  final Color? primarySeriesColor;

  /// 第二个系列的默认颜色
  final Color? secondarySeriesColor;

  // ====================
  // 动画和交互配置
  // ====================

  /// 是否启用动画
  final bool enableAnimation;

  /// 动画持续时间（毫秒）
  final int animationDuration;

  /// 是否可以滚动（用于数据量大的情况）
  final bool scrollable;

  /// 是否启用双击放大
  final bool enableZoomingAndPanning;

  /// 是否使用 Overlay 版本的全屏展示（避免父树重建）。
  /// 默认为 false，保持现有路由式全屏行为。
  final bool useOverlayFullscreen;

  /// 是否允许全屏时横屏显示（仅对全屏有效）
  final bool enableLandscape;

  /// 全屏模式下的图例位置（可选；未设置时保持右侧）
  final sf.LegendPosition? fullscreenLegendPosition;

  /// 图表加载失败提示文案（透传至 FullscreenChartView，由 app 注入）
  final String loadFailureText;

  /// 返回重试提示文案（透传至 FullscreenChartView，由 app 注入）
  final String retryHintText;

  const CustomSyncfusionDualBarChart({
    super.key,
    required this.data,
    required this.title,
    required this.primarySeriesName,
    required this.secondarySeriesName,
    this.showLegend = true,
    this.legendPosition = sf.LegendPosition.top,
    this.showDataLabels = false,
    this.enableTooltip = true,
    this.showGridLines = true,
    this.backgroundColor,
    this.titleStyle,
    this.margin,
    this.height,
    this.width,
    this.isVertical = true,
    this.columnWidth = 0.8,
    this.columnSpacing = 0.2,
    this.primaryXAxisTitle,
    this.primaryYAxisTitle,
    this.secondaryYAxisTitle,
    this.useDualYAxis = false,
    this.yAxisMaximum,
    this.secondaryYAxisMaximum,
    this.primarySeriesColor,
    this.secondarySeriesColor,
    this.enableAnimation = true,
    this.animationDuration = 1500,
    this.scrollable = false,
    this.enableZoomingAndPanning = false,
  this.useOverlayFullscreen = false,
    this.enableLandscape = true,
    this.fullscreenLegendPosition,
    required this.loadFailureText,
    required this.retryHintText,
  });

  @override
  State<CustomSyncfusionDualBarChart> createState() => _CustomSyncfusionDualBarChartState();
}

class _CustomSyncfusionDualBarChartState extends State<CustomSyncfusionDualBarChart>
    with ChartCardMixin<CustomSyncfusionDualBarChart> {
  late sf.TooltipBehavior _tooltipBehavior;

  @override
  void initState() {
    super.initState();
    _initializeBehaviors();
  }

  void _initializeBehaviors() {
    _tooltipBehavior = sf.TooltipBehavior(
      enable: widget.enableTooltip,
      format: widget.useDualYAxis ?
        'point.x : point.y' : // 双Y轴时的格式
        'point.x : point.y', // 单Y轴时的格式
      canShowMarker: false,
      header: '',
      opacity: 0.8,
    );
  }

  // ──────────────────────────────────────────────
  // ChartCardMixin abstract / override members
  // ──────────────────────────────────────────────

  @override
  String? get chartTitle => widget.title;

  @override
  IconData get chartEmptyIcon => Icons.stacked_bar_chart;

  @override
  bool chartNoData() {
    if (widget.data.isEmpty) return true;
    // 两条序列在所有分类上都为0时视为空
    return widget.data.every(
      (e) => e.primaryValue.abs() <= 0 && e.secondaryValue.abs() <= 0,
    );
  }

  @override
  TextStyle? get chartTitleStyle =>
      widget.titleStyle ??
      Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          );

  @override
  bool get chartShowLegend => widget.showLegend;

  @override
  sf.LegendPosition get chartLegendPosition => widget.legendPosition;

  @override
  sf.LegendPosition? get chartFullscreenLegendPosition => widget.fullscreenLegendPosition;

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
  bool get chartShowPadding => true;

  @override
  bool get chartEnableAnimation => widget.enableAnimation;

  @override
  bool get chartFullscreenLandscape => widget.enableLandscape;

  @override
  String? get chartTooltipFormat => null;

  @override
  String? get chartTooltipHeader => '';

  // ──── Custom overrides ────

  @override
  Widget buildFullscreenButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: enterFullscreen,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Icons.fullscreen,
            size: 20,
            color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }

  @override
  sf.TooltipBehavior? buildTooltipBehavior() {
    return chartNoData() ? null : _tooltipBehavior;
  }

  @override
  sf.Legend buildLegend() {
    if (chartNoData()) return const sf.Legend(isVisible: false);
    if (!widget.showLegend) return const sf.Legend(isVisible: false);
    final theme = Theme.of(context);
    return sf.Legend(
      isVisible: true,
      position: widget.legendPosition,
      textStyle: theme.textTheme.bodyMedium,
      itemPadding: 8,
      iconHeight: 12,
      iconWidth: 12,
    );
  }

  @override
  void enterFullscreen() async {
    try {
      if (widget.useOverlayFullscreen) {
        // 使用 Overlay 叠层展示全屏，默认仅旋转内容以避免系统方向变更导致父树重建
        FullscreenChartOverlay.show(
          context: context,
          title: widget.title,
          chartBuilder: (ctx) => _buildFullscreenChart(),
          orientationMode: FullscreenOrientationMode.rotateContent,
          enableLandscape: widget.enableLandscape,
          hideStatusBar: true,
        );
      } else {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => FullscreenChartView(
              title: widget.title,
              chartBuilder: (context) => _buildFullscreenChart(),
              loadFailureText: widget.loadFailureText,
              retryHintText: widget.retryHintText,
            ),
            fullscreenDialog: true,
          ),
        );
      }
    } catch (e) {
      LogService.instance.error('CustomSyncfusionDualBarChart', 'Error entering fullscreen', error: e);
    }
  }

  // ──────────────────────────────────────────────
  // Build
  // ──────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return buildCardView();
  }

  @override
  Widget buildSfChart() {
    final theme = Theme.of(context);

    // 计算默认颜色
    final Color primaryColor = widget.primarySeriesColor ??
      theme.primaryColor.withValues(alpha: 0.8);
    final Color secondaryColor = widget.secondarySeriesColor ??
      theme.colorScheme.secondary.withValues(alpha: 0.8);

    // 在全屏模式下强制使用垂直柱状图，否则根据 isVertical 参数决定
    bool useVerticalChart = !chartIsCardView || widget.isVertical;

    // 根据图表方向决定是否需要处理手势冲突
    if (!useVerticalChart) {
      // 水平条形图：使用GestureDetector拦截拖拽手势，防止与外层滚动冲突
      return GestureDetector(
        onPanStart: (_) {}, // 拦截拖拽开始事件，防止与外层滚动冲突
        onPanUpdate: (_) {}, // 拦截拖拽更新事件
        onPanEnd: (_) {}, // 拦截拖拽结束事件
        child: _buildSfChartWidget(theme, primaryColor, secondaryColor),
      );
    }

    // 垂直柱状图：正常处理触摸事件
    return _buildSfChartWidget(theme, primaryColor, secondaryColor);
  }

  /// 构建Syncfusion图表
  Widget _buildSfChartWidget(ThemeData theme, Color primaryColor, Color secondaryColor) {
  return sf.SfCartesianChart(
      plotAreaBorderWidth: 0,
      backgroundColor: Colors.transparent,
    legend: buildLegend(),

    tooltipBehavior: buildTooltipBehavior(),
      zoomPanBehavior: _buildZoomPanBehavior(), // 使用动态的缩放平移行为

      primaryXAxis: _buildPrimaryXAxis(theme),
      primaryYAxis: _buildPrimaryYAxis(theme),
      axes: widget.useDualYAxis ? [_buildSecondaryYAxis(theme)] : [],

      series: _buildSeries(primaryColor, secondaryColor),
    );
  }

  @override
  Widget buildFullscreenSfChart() {
    // This is not used because enterFullscreen is fully overridden.
    // The fullscreen chart is built by _buildFullscreenChart() instead.
    return _buildFullscreenChart();
  }

  // ====================
  // Chart-specific methods
  // ====================

  /// 构建缩放和平移行为
  /// 根据图表方向和数据量动态配置手势处理
  sf.ZoomPanBehavior? _buildZoomPanBehavior() {
    if (!widget.scrollable) {
      return null;
    }

    // 在全屏模式下强制使用垂直柱状图，否则根据 isVertical 参数决定
    bool useVerticalChart = !chartIsCardView || widget.isVertical;

    if (useVerticalChart) {
      // 垂直柱状图：允许水平缩放和平移
      return sf.ZoomPanBehavior(
        enablePinching: widget.enableZoomingAndPanning,
        enablePanning: widget.enableZoomingAndPanning,
        enableDoubleTapZooming: widget.enableZoomingAndPanning,
        zoomMode: sf.ZoomMode.x, // 只允许X轴方向缩放
      );
    } else {
      // 水平条形图：禁用所有手势，避免与外层滚动冲突
      return sf.ZoomPanBehavior(
        enablePinching: false,
        enablePanning: false,
        enableDoubleTapZooming: false,
      );
    }
  }

  sf.CategoryAxis _buildPrimaryXAxis(ThemeData theme) {
    return sf.CategoryAxis(
      title: !chartIsCardView && widget.primaryXAxisTitle != null
          ? sf.AxisTitle(
              text: widget.primaryXAxisTitle!,
              textStyle: theme.textTheme.bodySmall,
            )
          : const sf.AxisTitle(text: ''),
      labelStyle: theme.textTheme.bodySmall,
      axisLine: sf.AxisLine(
        color: theme.dividerColor,
        width: 1,
      ),
      majorTickLines: sf.MajorTickLines(
        color: theme.dividerColor,
        size: 4,
      ),
        majorGridLines: sf.MajorGridLines(
        width: widget.showGridLines ? 1 : 0,
        color: theme.dividerColor.withValues(alpha: 0.3),
      ),
      // 修复标签旋转逻辑：在全屏模式下强制使用垂直柱状图，可能需要旋转标签
      // 在全屏模式或卡片视图的垂直柱状图且数据量大时才旋转标签
      labelRotation: ((!chartIsCardView || (widget.isVertical && chartIsCardView)) && widget.data.length > 6) ? -45 : 0,
      // 确保所有标签都可见
      maximumLabels: widget.data.length,
      labelIntersectAction: sf.AxisLabelIntersectAction.none,
    );
  }

  sf.NumericAxis _buildPrimaryYAxis(ThemeData theme) {
    return sf.NumericAxis(
      title: !chartIsCardView && widget.primaryYAxisTitle != null
          ? sf.AxisTitle(
              text: widget.primaryYAxisTitle!,
              textStyle: theme.textTheme.bodySmall,
            )
          : const sf.AxisTitle(text: ''),
      labelStyle: theme.textTheme.bodySmall,
      axisLine: sf.AxisLine(
        color: theme.dividerColor,
        width: 1,
      ),
      majorTickLines: sf.MajorTickLines(
        color: theme.dividerColor,
        size: 4,
      ),
        majorGridLines: sf.MajorGridLines(
        width: widget.showGridLines ? 1 : 0,
        color: theme.dividerColor.withValues(alpha: 0.3),
      ),
      maximum: widget.yAxisMaximum,
      numberFormat: NumberFormat.decimalPattern(),
    );
  }

  sf.NumericAxis _buildSecondaryYAxis(ThemeData theme) {
    return sf.NumericAxis(
      name: 'secondaryYAxis',
      opposedPosition: true,
      title: !chartIsCardView && widget.secondaryYAxisTitle != null
        ? sf.AxisTitle(
            text: widget.secondaryYAxisTitle!,
            textStyle: theme.textTheme.bodySmall,
          )
        : const sf.AxisTitle(text: ''),
      labelStyle: theme.textTheme.bodySmall,
      axisLine: sf.AxisLine(
        color: theme.dividerColor,
        width: 1,
      ),
      majorTickLines: sf.MajorTickLines(
        color: theme.dividerColor,
        size: 4,
      ),
      majorGridLines: const sf.MajorGridLines(width: 0), // 不显示第二个Y轴的网格线
      maximum: widget.secondaryYAxisMaximum,
      numberFormat: NumberFormat.decimalPattern(),
    );
  }

  List<sf.CartesianSeries> _buildSeries(Color primaryColor, Color secondaryColor) {
    // 在全屏模式下强制使用垂直柱状图，否则根据 isVertical 参数决定
    bool useVerticalChart = !chartIsCardView || widget.isVertical;

    // 获取正确排序的数据
    List<SyncfusionDualBarChartData> chartData = _getSortedData(useVerticalChart);

    if (useVerticalChart) {
      // 垂直柱状图
      return [
        // 第一个系列 - 垂直柱状图
        sf.ColumnSeries<SyncfusionDualBarChartData, String>(
          name: widget.primarySeriesName,
          dataSource: chartData,
          xValueMapper: (data, _) => data.category,
          yValueMapper: (data, _) => data.primaryValue,
          color: primaryColor,
          dataLabelSettings: sf.DataLabelSettings(
            isVisible: widget.showDataLabels,
            textStyle: const TextStyle(fontSize: 10),
            labelAlignment: sf.ChartDataLabelAlignment.auto,
          ),
          width: widget.columnWidth,
          spacing: widget.columnSpacing,
          enableTooltip: widget.enableTooltip,
          animationDuration: widget.enableAnimation ? widget.animationDuration.toDouble() : 0,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),

        // 第二个系列 - 垂直柱状图
        sf.ColumnSeries<SyncfusionDualBarChartData, String>(
          name: widget.secondarySeriesName,
          dataSource: chartData,
          xValueMapper: (data, _) => data.category,
          yValueMapper: (data, _) => data.secondaryValue,
          color: secondaryColor,
          yAxisName: widget.useDualYAxis ? 'secondaryYAxis' : null,
          dataLabelSettings: sf.DataLabelSettings(
            isVisible: widget.showDataLabels,
            textStyle: const TextStyle(fontSize: 10),
            labelAlignment: sf.ChartDataLabelAlignment.auto,
          ),
          width: widget.columnWidth,
          spacing: widget.columnSpacing,
          enableTooltip: widget.enableTooltip,
          animationDuration: widget.enableAnimation ? widget.animationDuration.toDouble() : 0,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
      ];
    } else {
      // 水平条形图
      return [
        // 第一个系列 - 水平条形图
        sf.BarSeries<SyncfusionDualBarChartData, String>(
          name: widget.primarySeriesName,
          dataSource: chartData,
          xValueMapper: (data, _) => data.category,
          yValueMapper: (data, _) => data.primaryValue,
          color: primaryColor,
          dataLabelSettings: sf.DataLabelSettings(
            isVisible: widget.showDataLabels,
            textStyle: const TextStyle(fontSize: 10),
            labelAlignment: sf.ChartDataLabelAlignment.auto,
          ),
          width: widget.columnWidth,
          spacing: widget.columnSpacing,
          enableTooltip: widget.enableTooltip,
          animationDuration: widget.enableAnimation ? widget.animationDuration.toDouble() : 0,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),

        // 第二个系列 - 水平条形图
        sf.BarSeries<SyncfusionDualBarChartData, String>(
          name: widget.secondarySeriesName,
          dataSource: chartData,
          xValueMapper: (data, _) => data.category,
          yValueMapper: (data, _) => data.secondaryValue,
          color: secondaryColor,
          yAxisName: widget.useDualYAxis ? 'secondaryYAxis' : null,
          dataLabelSettings: sf.DataLabelSettings(
            isVisible: widget.showDataLabels,
            textStyle: const TextStyle(fontSize: 10),
            labelAlignment: sf.ChartDataLabelAlignment.auto,
          ),
          width: widget.columnWidth,
          spacing: widget.columnSpacing,
          enableTooltip: widget.enableTooltip,
          animationDuration: widget.enableAnimation ? widget.animationDuration.toDouble() : 0,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
      ];
    }
  }

  /// 根据图表类型获取正确排序的数据
  /// 处理全屏模式下图表类型切换时的数据排序问题
  List<SyncfusionDualBarChartData> _getSortedData(bool useVerticalChart) {
    // 如果实际使用的图表类型与用户设置的isVertical不一致，需要重新排序
    // 这通常发生在全屏模式下：用户设置isVertical=false，但全屏模式强制使用垂直图表
    if (useVerticalChart != widget.isVertical) {
      // 图表类型发生了变化，需要反转数据顺序
      // 因为垂直图表和水平图表的数据排列逻辑是相反的
      return widget.data.reversed.toList();
    }

    // 图表类型没有变化，直接返回原始数据
    return widget.data;
  }

  // ====================
  // 全屏模式处理
  // ====================

  /// 构建全屏模式的图表
  ///
  /// 为全屏模式优化的图表配置，包括更大的边距、
  /// 加粗的轴标题等。在全屏模式下，图例位置固定为右侧。
  Widget _buildFullscreenChart() {
    final theme = Theme.of(context);

    // 空数据：全屏显示统一空态
    if (chartNoData()) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: buildEmptyState(),
      );
    }

    // 计算默认颜色
    final Color primaryColor = widget.primarySeriesColor ??
        theme.primaryColor.withValues(alpha: 0.8);
    final Color secondaryColor = widget.secondarySeriesColor ??
        theme.colorScheme.secondary.withValues(alpha: 0.8);

    // 临时设置为全屏模式
    chartIsCardView = false;

    final chart = sf.SfCartesianChart(
      plotAreaBorderWidth: 0,
      backgroundColor: Colors.transparent,
      margin: const EdgeInsets.all(16),

      legend: widget.showLegend
        ? sf.Legend(
            isVisible: true,
            // 全屏模式下图例位置：可通过 fullscreenLegendPosition 覆盖，默认右侧
            position: widget.fullscreenLegendPosition ?? sf.LegendPosition.right,
            textStyle: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            itemPadding: 12,
            iconHeight: 16,
            iconWidth: 16,
          )
        : const sf.Legend(isVisible: false),

  tooltipBehavior: chartNoData() ? null : _tooltipBehavior,
      zoomPanBehavior: _buildZoomPanBehavior(), // 使用动态的缩放平移行为

      primaryXAxis: _buildPrimaryXAxis(theme),
      primaryYAxis: _buildFullscreenPrimaryYAxis(theme),
      axes: widget.useDualYAxis ? [_buildSecondaryYAxis(theme)] : [],

      series: _buildSeries(primaryColor, secondaryColor),
    );

    // 重新设置为卡片模式
    chartIsCardView = true;

    return chart;
  }

  /// 构建全屏模式的Y轴
  ///
  /// 在全屏模式下使用更大更粗的轴标题，确保横屏时清晰可见
  sf.NumericAxis _buildFullscreenPrimaryYAxis(ThemeData theme) {
    return sf.NumericAxis(
      title: widget.primaryYAxisTitle != null
          ? sf.AxisTitle(
              text: widget.primaryYAxisTitle!,
              textStyle: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            )
          : const sf.AxisTitle(text: ''),
      labelStyle: theme.textTheme.bodyMedium,
      axisLine: sf.AxisLine(
        color: theme.dividerColor,
        width: 2,
      ),
      majorTickLines: sf.MajorTickLines(
        color: theme.dividerColor,
        size: 6,
      ),
      majorGridLines: sf.MajorGridLines(
        width: widget.showGridLines ? 1 : 0,
        color: theme.dividerColor.withValues(alpha: 0.3),
      ),
      maximum: widget.yAxisMaximum,
      numberFormat: NumberFormat.decimalPattern(),
    );
  }
}
