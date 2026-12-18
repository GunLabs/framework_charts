import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as sf;
import 'chart_card_container.dart';
import 'fullscreen_chart_overlay.dart';
import 'package:framework/framework_core.dart';

/// Mixin providing shared chart card UI: card container, title bar,
/// fullscreen button, legend, tooltip, and empty state.
///
/// Concrete chart States implement the abstract members below; the mixin
/// supplies the identical build logic that was previously duplicated across
/// every chart widget.
mixin ChartCardMixin<T extends StatefulWidget> on State<T> {
  // ──────────────────────────────────────────────
  // State
  // ──────────────────────────────────────────────
  bool _chartIsCardView = true;

  /// Whether the chart is currently in card (non-fullscreen) mode.
  bool get chartIsCardView => _chartIsCardView;

  /// Allows subclasses to directly toggle card-view state (e.g. dual-bar chart
  /// which temporarily flips the flag inside its fullscreen builder).
  set chartIsCardView(bool value) => _chartIsCardView = value;

  // ──────────────────────────────────────────────
  // Abstract interface – must be implemented
  // ──────────────────────────────────────────────

  /// Chart title (return null to hide the title bar).
  String? get chartTitle;

  /// Whether the chart has no displayable data.
  bool chartNoData();

  /// Icon shown in the empty state.
  IconData get chartEmptyIcon;

  /// Build the chart-specific Syncfusion widget for card mode.
  Widget buildSfChart();

  /// Build the chart-specific Syncfusion widget for fullscreen mode.
  Widget buildFullscreenSfChart();

  // ──────────────────────────────────────────────
  // Overridable getters with sensible defaults
  // ──────────────────────────────────────────────

  TextStyle? get chartTitleStyle => null;
  bool get chartShowLegend => true;
  sf.LegendPosition get chartLegendPosition => sf.LegendPosition.bottom;
  sf.LegendPosition? get chartFullscreenLegendPosition => null;
  bool get chartEnableTooltip => true;
  Color? get chartBackgroundColor => null;
  EdgeInsetsGeometry? get chartMargin => null;
  double? get chartHeight => 400;
  double? get chartWidth => null;
  bool get chartShowPadding => true;
  bool get chartEnableAnimation => true;

  /// 为 false 时卡片视图不包 Card。
  bool get chartShowCard => true;

  /// 为 true 时不显示全屏按钮，标题和图形的左右内边距为 0。
  bool get chartFlushHorizontal => false;

  bool get chartShowFullscreen => !chartFlushHorizontal;

  /// Content padding when [chartShowPadding] is true (pie uses 20).
  double get chartContentPadding => 16.0;

  /// Whether fullscreen uses landscape orientation.
  bool get chartFullscreenLandscape => true;

  // ──── Legend customization ────
  TextStyle get legendTextStyle => const TextStyle(fontSize: 12);
  double get legendItemPadding => 8.0;
  String? legendWidth(sf.LegendPosition position) => null;
  bool get legendToggleSeriesVisibility => false;

  TextStyle get fullscreenLegendTextStyle =>
      const TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
  double get fullscreenLegendItemPadding => 12.0;

  // ──── Tooltip customization ────
  /// Tooltip format string. Set to null and override [chartTooltipHeader]
  /// for header-based tooltips.
  String? get chartTooltipFormat => 'point.x: point.y';
  String? get chartTooltipHeader;

  // ──────────────────────────────────────────────
  // Shared build methods
  // ──────────────────────────────────────────────

  /// Builds the complete card view: container → title bar → chart area.
  Widget buildCardView() {
    return ChartCardContainer(
      margin: chartMargin,
      backgroundColor: chartBackgroundColor,
      height: chartHeight,
      width: chartWidth,
      showCard: chartShowCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildTitleBar(),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                chartFlushHorizontal || !chartShowPadding
                    ? 0
                    : chartContentPadding,
                chartShowPadding ? chartContentPadding : 0,
                chartFlushHorizontal || !chartShowPadding
                    ? 0
                    : chartContentPadding,
                chartShowPadding ? chartContentPadding : 0,
              ),
              child: buildChartArea(),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the title bar with title text and fullscreen button.
  Widget buildTitleBar() {
    final title = chartTitle;
    if (title == null || title.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: chartFlushHorizontal
          ? const EdgeInsets.fromLTRB(0, 16, 0, 8)
          : const EdgeInsets.fromLTRB(20, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: chartTitleStyle ??
                  Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (chartShowFullscreen) ...[
            const SizedBox(width: 8),
            buildFullscreenButton(),
          ],
        ],
      ),
    );
  }

  /// Builds the fullscreen toggle button.
  Widget buildFullscreenButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: enterFullscreen,
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Icon(
            Icons.fullscreen,
            size: 20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  /// Renders empty state or delegates to [buildSfChart].
  Widget buildChartArea() {
    if (chartNoData()) return buildEmptyState();
    return buildSfChart();
  }

  // ──── Legend ────

  /// Builds the legend for card mode.
  sf.Legend buildLegend() {
    if (chartNoData() || !chartShowLegend) {
      return const sf.Legend(isVisible: false);
    }
    return sf.Legend(
      isVisible: true,
      position: chartLegendPosition,
      overflowMode: sf.LegendItemOverflowMode.wrap,
      textStyle: legendTextStyle,
      itemPadding: legendItemPadding,
      isResponsive: true,
      alignment: sf.ChartAlignment.center,
      width: legendWidth(chartLegendPosition),
      toggleSeriesVisibility: legendToggleSeriesVisibility,
    );
  }

  /// Builds the legend for fullscreen mode.
  sf.Legend buildFullscreenLegend() {
    if (chartNoData()) return const sf.Legend(isVisible: false);

    final fsPos = chartFullscreenLegendPosition;
    if (fsPos != null) {
      return sf.Legend(
        isVisible: true,
        position: fsPos,
        overflowMode: sf.LegendItemOverflowMode.wrap,
        textStyle: fullscreenLegendTextStyle,
        itemPadding: fullscreenLegendItemPadding,
        isResponsive: true,
        alignment: sf.ChartAlignment.center,
        toggleSeriesVisibility: legendToggleSeriesVisibility,
      );
    }

    if (!chartShowLegend) return const sf.Legend(isVisible: false);

    return sf.Legend(
      isVisible: true,
      position: sf.LegendPosition.right,
      overflowMode: sf.LegendItemOverflowMode.wrap,
      textStyle: fullscreenLegendTextStyle,
      itemPadding: fullscreenLegendItemPadding,
      isResponsive: true,
      alignment: sf.ChartAlignment.center,
      toggleSeriesVisibility: legendToggleSeriesVisibility,
    );
  }

  // ──── Tooltip ────

  /// Builds the tooltip behavior for the chart.
  sf.TooltipBehavior? buildTooltipBehavior() {
    if (chartNoData() || !chartEnableTooltip) return null;
    return sf.TooltipBehavior(
      enable: true,
      format: chartTooltipFormat,
      header: chartTooltipHeader,
      textStyle: const TextStyle(fontSize: 12),
    );
  }

  // ──── Fullscreen ────

  /// Opens the fullscreen overlay.
  void enterFullscreen() async {
    try {
      if (!mounted) return;
      HapticService.instance.lightFeedback();
      await FullscreenChartOverlay.show(
        context: context,
        title: chartTitle ?? '',
        chartBuilder: (ctx) => _buildFullscreenChartWrapper(),
        orientationMode: FullscreenOrientationMode.rotateContent,
        enableLandscape: chartFullscreenLandscape,
        hideStatusBar: true,
        onEnter: () {
          if (!mounted) return;
          setState(() => _chartIsCardView = false);
        },
        onExit: () {
          if (!mounted) return;
          setState(() => _chartIsCardView = true);
        },
      );
    } catch (e) {
      LogService.instance.error('BaseChartMixin', 'Failed to enter fullscreen', error: e);
    }
  }

  Widget _buildFullscreenChartWrapper() {
    if (chartNoData()) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: buildEmptyState(),
      );
    }
    return buildFullscreenSfChart();
  }

  // ──── Empty state ────

  /// Builds the empty data placeholder.
  Widget buildEmptyState() {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            chartEmptyIcon,
            size: 40,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 8),
          Text(
            'Framework.Chart.NoData'.tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
