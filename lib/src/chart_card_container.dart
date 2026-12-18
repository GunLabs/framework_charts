import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

/// 图表容器内部间距常量（原 framework `FxSpacing`，已内化为 chart 私有，保持 8px 基线）。
class _ChartSpacing {
  _ChartSpacing._();
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
}

/// 统一的图表容器组件
///
/// 为所有图表组件提供统一的阴影效果和卡片样式。
/// 这确保了所有图表在视觉上的一致性。
/// 同时支持统计页面通用Card组件功能。
class ChartCardContainer extends StatelessWidget {
  /// 子组件
  final Widget child;

  /// Card标题（可选）
  final String? title;

  /// 是否显示内边距
  final bool showPadding;

  /// 自定义内边距
  final EdgeInsetsGeometry? padding;

  /// 外边距
  final EdgeInsetsGeometry? margin;

  /// 背景颜色，默认使用主题卡片颜色
  final Color? backgroundColor;

  /// 阴影高度，默认为2
  final double elevation;

  /// 边框圆角半径，默认为12
  final double borderRadius;

  /// 容器宽度
  final double? width;

  /// 容器高度
  final double? height;

  /// 为 false 时不包 Card，只保留尺寸容器。
  final bool showCard;

  const ChartCardContainer({
    super.key,
    required this.child,
    this.title,
    this.showPadding = false,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.elevation = 2,
    this.borderRadius = 12,
    this.width,
    this.height,
    this.showCard = true,
  });

  /// 创建带标题的图表Card
  factory ChartCardContainer.chart({
    Key? key,
    required String title,
    required Widget chart,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? backgroundColor,
    double elevation = 2,
    double borderRadius = 12,
  }) {
    return ChartCardContainer(
      key: key,
      title: title,
      showPadding: true,
      padding: padding ?? const EdgeInsets.all(_ChartSpacing.lg),
      margin: margin,
      backgroundColor: backgroundColor,
      elevation: elevation,
      borderRadius: borderRadius,
      child: chart,
    );
  }

  /// 创建概览统计数字Card
  factory ChartCardContainer.overview({
    Key? key,
    required String title,
    required String value,
    required Color color,
    VoidCallback? onTap,
    EdgeInsetsGeometry? margin,
    double elevation = 2,
    double borderRadius = 12,
  }) {
    return ChartCardContainer(
      key: key,
      showPadding: true,
      padding: const EdgeInsets.symmetric(vertical: _ChartSpacing.md),
      margin: margin,
      elevation: elevation,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 让数值区域自适应固定高度卡片，避免大数字导致溢出
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: _AnimatedNumberCard(
                  value: value,
                  textStyle: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Builder(
              builder: (context) => Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 创建自定义内容的Card
  factory ChartCardContainer.custom({
    Key? key,
    required String title,
    required Widget child,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? backgroundColor,
    double elevation = 2,
    double borderRadius = 12,
  }) {
    return ChartCardContainer(
      key: key,
      title: title,
      showPadding: true,
      padding: padding ?? const EdgeInsets.all(_ChartSpacing.lg),
      margin: margin,
      backgroundColor: backgroundColor,
      elevation: elevation,
      borderRadius: borderRadius,
      child: child,
    );
  }

  /// 创建统计数据Card
  factory ChartCardContainer.statistics({
    Key? key,
    required String title,
    required Widget content,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? backgroundColor,
    double elevation = 2,
    double borderRadius = 12,
  }) {
    return ChartCardContainer(
      key: key,
      title: title,
      showPadding: true,
      padding: padding ?? const EdgeInsets.all(_ChartSpacing.lg),
      margin: margin,
      backgroundColor: backgroundColor,
      elevation: elevation,
      borderRadius: borderRadius,
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = child;

    if (title != null && showPadding) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题
          Padding(
            padding: const EdgeInsets.fromLTRB(_ChartSpacing.xl, _ChartSpacing.lg, _ChartSpacing.lg, _ChartSpacing.sm),
            child: Text(
              title!,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
          // 内容
          Flexible(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(_ChartSpacing.xl, 0, _ChartSpacing.xl, _ChartSpacing.lg),
              child: child,
            ),
          ),
        ],
      );
    } else if (showPadding) {
      content = Padding(
        padding: padding ?? const EdgeInsets.all(_ChartSpacing.lg),
        child: child,
      );
    }

    final Widget plate = showCard
        ? Card(
            elevation: elevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            color: backgroundColor,
            child: content,
          )
        : content;
    return Container(
      width: width,
      height: height,
      margin: margin,
      child: plate,
    );
  }
}

/// 统计概览行组件
class StatisticsOverviewRow extends StatelessWidget {
  final List<StatisticsOverviewItem> items;
  final EdgeInsetsGeometry? margin;

  /// 逐项颜色兜底调色板（item.color 为 null 时按索引取色），默认 4 色
  final List<Color> palette;

  const StatisticsOverviewRow({
    super.key,
    required this.items,
    this.margin,
    this.palette = const [
      Color(0xFF3B82F6), // 蓝
      Color(0xFF10B981), // 绿
      Color(0xFFF59E0B), // 橙
      Color(0xFFEF4444), // 红
    ],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: Row(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final color = item.color ?? palette[index % palette.length];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: index > 0 ? 4 : 0,
                right: index < items.length - 1 ? 4 : 0,
              ),
              child: ChartCardContainer.overview(
                title: item.title,
                value: item.value,
                color: color,
                onTap: item.onTap,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// 分割线工具
Color _separatorColor(BuildContext context) =>
    CupertinoColors.separator.resolveFrom(context);
double _onePhysicalPixel(BuildContext context) =>
    1.0 / MediaQuery.devicePixelRatioOf(context);

/// 统计概览分组组件：将2~4个统计项显示在同一个Card中，使用分割线分隔
class StatisticsOverviewGroup extends StatelessWidget {
  final List<StatisticsOverviewItem> items;
  final EdgeInsetsGeometry? margin;

  /// 可显示的最少与最多项数（超出将截断，不足则按实际显示）
  final int minItems;
  final int maxItems;

  /// 逐项颜色兜底调色板（item.color 为 null 时按索引取色），默认 4 色
  final List<Color> palette;

  /// Tooltip 背景色（含箭头），默认 Colors.black87
  final Color tooltipBackground;

  /// Tooltip 标题文字颜色，默认 Colors.white
  final Color tooltipTitleColor;

  /// Tooltip 副标题/数值文字颜色，默认 Colors.white70
  final Color tooltipValueColor;

  /// Tooltip 阴影色，默认 Colors.black.withValues(alpha: 0.2)
  final Color? tooltipShadowColor;

  const StatisticsOverviewGroup({
    super.key,
    required this.items,
    this.margin,
    this.minItems = 2,
    this.maxItems = 4,
    this.palette = const [
      Color(0xFF3B82F6), // 蓝
      Color(0xFF10B981), // 绿
      Color(0xFFF59E0B), // 橙
      Color(0xFFEF4444), // 红
    ],
    this.tooltipBackground = Colors.black87,
    this.tooltipTitleColor = Colors.white,
    this.tooltipValueColor = Colors.white70,
    this.tooltipShadowColor,
  });

  @override
  Widget build(BuildContext context) {
    final display = items.take(maxItems).toList();
    final normalized = List<StatisticsOverviewItem>.generate(
      display.length,
      (i) => StatisticsOverviewItem(
        title: display[i].title,
        value: display[i].value,
  subtitle: display[i].subtitle,
  color: display[i].color ?? palette[i % palette.length],
        onTap: display[i].onTap,
      ),
    );

    return ChartCardContainer(
      showPadding: true,
      padding: const EdgeInsets.symmetric(vertical: _ChartSpacing.md, horizontal: _ChartSpacing.lg),
      margin: margin,
  // 统一使用单行Row布局，支持2~4项，避免多行布局带来的高度不确定与溢出
  child: _buildSingleRow(context, normalized),
    );
  }

  Widget _buildSingleRow(BuildContext context, List<StatisticsOverviewItem> list) {
    // 使用 IntrinsicHeight 让 Row 在无穷高约束下也能获得有限高度，
    // 避免 crossAxis 方向拉伸导致的无限高度传递。
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (int i = 0; i < list.length; i++) ...[
            Expanded(
              child: _OverviewMiniTile(
                item: list[i],
                tooltipBackground: tooltipBackground,
                tooltipTitleColor: tooltipTitleColor,
                tooltipValueColor: tooltipValueColor,
                tooltipShadowColor: tooltipShadowColor,
              ),
            ),
            if (i < list.length - 1) _buildVerticalDivider(context),
          ]
        ],
      ),
    );
  }

  // 2x2 网格已移除，统一使用单行Row布局

  Widget _buildVerticalDivider(BuildContext context) {
    // 使用 VerticalDivider 搭配 SizedBox.expand 高度占满父布局的内在高度，
    // 结合 IntrinsicHeight 避免在无穷高环境下抛出异常。
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: _ChartSpacing.md),
      child: SizedBox(
        height: double.infinity,
        child: VerticalDivider(
          width: 0, // 不额外占据宽度，仅使用 thickness
          thickness: _onePhysicalPixel(context),
          color: _separatorColor(context),
        ),
      ),
    );
  }

  // 水平分割线在单行布局中不再需要
}

/// 概览项的迷你块（不再单独用Card，而是在同一个Card内拼接）
class _OverviewMiniTile extends StatelessWidget {
  final StatisticsOverviewItem item;
  final LayerLink _layerLink = LayerLink();

  /// Tooltip 背景色（含箭头）
  final Color tooltipBackground;

  /// Tooltip 标题文字颜色
  final Color tooltipTitleColor;

  /// Tooltip 副标题/数值文字颜色
  final Color tooltipValueColor;

  /// Tooltip 阴影色
  final Color? tooltipShadowColor;

  _OverviewMiniTile({
    required this.item,
    this.tooltipBackground = Colors.black87,
    this.tooltipTitleColor = Colors.white,
    this.tooltipValueColor = Colors.white70,
    this.tooltipShadowColor,
  });

  void _showOverviewTooltip(BuildContext context, Color color) {
    final overlay = Overlay.of(context, rootOverlay: true);
    OverlayEntry? entry;
    entry = OverlayEntry(builder: (ctx) {
      return _OverviewTooltipOverlay(
        layerLink: _layerLink,
        targetBox: context.findRenderObject() as RenderBox,
        item: item,
        onClose: () => entry?.remove(),
        tooltipBackground: tooltipBackground,
        tooltipTitleColor: tooltipTitleColor,
        tooltipValueColor: tooltipValueColor,
        tooltipShadowColor: tooltipShadowColor,
      );
    });
    overlay.insert(entry);
  }

  @override
  Widget build(BuildContext context) {
  final Color color = item.color ?? Theme.of(context).colorScheme.primary;
    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
      onTap: () {
        _showOverviewTooltip(context, color);
      },
      onLongPress: item.onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: _AnimatedNumberCard(
                  value: item.value,
                  textStyle: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 1),
            Text(
              item.title,
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        ),
      ),
    ),
    );
  }
}

/// 负责计算并展示锚定在 _OverviewMiniTile 上的气泡式 Tooltip
class _OverviewTooltipOverlay extends StatefulWidget {
  final LayerLink layerLink;
  final RenderBox targetBox;
  final StatisticsOverviewItem item;
  final VoidCallback onClose;

  /// 气泡背景色（含箭头），默认 Colors.black87
  final Color tooltipBackground;

  /// 标题文字颜色，默认 Colors.white
  final Color tooltipTitleColor;

  /// 副标题与数值文字颜色，默认 Colors.white70
  final Color tooltipValueColor;

  /// 气泡阴影色，默认 Colors.black.withValues(alpha: 0.2)
  final Color? tooltipShadowColor;

  const _OverviewTooltipOverlay({
    required this.layerLink,
    required this.targetBox,
    required this.item,
    required this.onClose,
    this.tooltipBackground = Colors.black87,
    this.tooltipTitleColor = Colors.white,
    this.tooltipValueColor = Colors.white70,
    this.tooltipShadowColor,
  });

  @override
  State<_OverviewTooltipOverlay> createState() => _OverviewTooltipOverlayState();
}

class _OverviewTooltipOverlayState extends State<_OverviewTooltipOverlay> with SingleTickerProviderStateMixin {
  // 动画控制
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  bool _dismissed = false;

  static const double _kMinWidth = 160;
  static const double _kMinHeight = 44;
  static const double _kMaxWidthCap = 300;
  static const double _kScreenPadding = 16; // 屏幕边距留白
  static const Size _kArrowSize = Size(12, 6);
  static const double _kGap = 8; // 气泡与目标之间的间隙

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 140),
      reverseDuration: const Duration(milliseconds: 120),
      vsync: this,
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut, reverseCurve: Curves.easeIn);
    _scale = Tween<double>(begin: 0.96, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn));
    // 直接启动入场动画（已同步计算位置，避免抖动）
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Size _measureText(String text, TextStyle style, double maxWidth) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: null,
    );
    painter.layout(minWidth: 0, maxWidth: maxWidth);
    return painter.size;
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final maxWidth = math.min(screenSize.width - _kScreenPadding * 2, _kMaxWidthCap);
    final targetSize = widget.targetBox.size;
    final targetGlobal = widget.targetBox.localToGlobal(Offset.zero);

    // 同步估算文本尺寸，避免首次渲染抖动
    const padding = EdgeInsets.all(_ChartSpacing.md);
    const spacing = 4.0;
    final titleStyle = TextStyle(color: widget.tooltipTitleColor, fontSize: 12, fontWeight: FontWeight.w500);
    final valueStyle = TextStyle(color: widget.tooltipValueColor, fontSize: 11);
    final subStyle = TextStyle(color: widget.tooltipValueColor, fontSize: 11);

    // 先假定宽度不超过 maxWidth 来测量高度，再综合决定最终宽度
    Size titleSize = _measureText(widget.item.title, titleStyle, maxWidth - padding.horizontal);
    Size valueSize = _measureText(widget.item.value, valueStyle, maxWidth - padding.horizontal);
    Size? subSize = widget.item.subtitle != null
        ? _measureText(widget.item.subtitle!, subStyle, maxWidth - padding.horizontal)
        : null;

    double naturalWidth = math.max(titleSize.width, math.max(valueSize.width, subSize?.width ?? 0)) + padding.horizontal;
    double bubbleWidth = naturalWidth.clamp(_kMinWidth, maxWidth);

    // 再按最终宽度复测高度，得到更准确的高度
    titleSize = _measureText(widget.item.title, titleStyle, bubbleWidth - padding.horizontal);
    valueSize = _measureText(widget.item.value, valueStyle, bubbleWidth - padding.horizontal);
    subSize = widget.item.subtitle != null
        ? _measureText(widget.item.subtitle!, subStyle, bubbleWidth - padding.horizontal)
        : null;

  // Title → Subtitle(可选) → Value 的总高度
  double bubbleHeight = padding.vertical +
    titleSize.height +
    (subSize != null ? spacing + subSize.height : 0) +
    spacing +
    valueSize.height;
    bubbleHeight = math.max(_kMinHeight, bubbleHeight);

    // 计算水平偏移（以目标局部坐标为参考），并考虑屏幕边界
    double offsetX = targetSize.width / 2 - bubbleWidth / 2; // 首选居中
    final bubbleLeftGlobal = targetGlobal.dx + offsetX;
    const leftBound = _kScreenPadding;
    final rightBound = screenSize.width - _kScreenPadding - bubbleWidth;
    if (bubbleLeftGlobal < leftBound) {
      offsetX += (leftBound - bubbleLeftGlobal);
    } else if (bubbleLeftGlobal > rightBound) {
      offsetX -= (bubbleLeftGlobal - rightBound);
    }

    // 箭头在气泡内的水平定位（按锚点居中与边界微调后的位置计算）
    final bubbleLeftAfter = targetGlobal.dx + offsetX;
    final arrowCenterGlobal = targetGlobal.dx + targetSize.width / 2;
    final arrowFraction = ((arrowCenterGlobal - bubbleLeftAfter) / bubbleWidth).clamp(0.0, 1.0);
    final arrowAlignX = arrowFraction * 2 - 1; // -1 ~ 1

    // 上下可用空间
    final spaceAbove = targetGlobal.dy - _kScreenPadding - _kArrowSize.height - _kGap;
    final spaceBelow = screenSize.height - (targetGlobal.dy + targetSize.height) - _kScreenPadding - _kArrowSize.height - _kGap;

    bool preferAbove;
    if (spaceAbove >= bubbleHeight) {
      preferAbove = true;
    } else if (spaceBelow >= bubbleHeight) {
      preferAbove = false;
    } else {
      preferAbove = spaceAbove >= spaceBelow;
    }
    final availableHeight = math.max(_kMinHeight, preferAbove ? spaceAbove : spaceBelow);

    final shadowColor = widget.tooltipShadowColor ?? Colors.black.withValues(alpha: 0.2);

    // 构建气泡内容
    final bubbleBody = Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: widget.tooltipBackground,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: _kMinWidth,
            minHeight: _kMinHeight,
            maxWidth: maxWidth,
            maxHeight: availableHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.all(_ChartSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  widget.item.title,
                  style: TextStyle(
                    color: widget.tooltipTitleColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  softWrap: true,
                  textAlign: TextAlign.center,
                ),
                if (widget.item.subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.item.subtitle!,
                    style: TextStyle(
                      color: widget.tooltipValueColor,
                      fontSize: 11,
                    ),
                    softWrap: true,
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  widget.item.value,
                  style: TextStyle(
                    color: widget.tooltipValueColor,
                    fontSize: 11,
                  ),
                  softWrap: true,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // 纵向偏移（以目标左上角为原点）
    final columnHeight = (bubbleHeight.clamp(_kMinHeight, availableHeight)) + _kArrowSize.height;
    final offsetY = preferAbove
        ? -(columnHeight + _kGap)
        : (targetSize.height + _kGap);

    return Stack(
      children: [
        // 背景点击区域（淡入/淡出）
        Positioned.fill(
          child: FadeTransition(
            opacity: _fade,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () async {
                if (_dismissed) return;
                _dismissed = true;
                await _controller.reverse();
                if (mounted) widget.onClose();
              },
            ),
          ),
        ),
        // 气泡
        CompositedTransformFollower(
          link: widget.layerLink,
          showWhenUnlinked: false,
          offset: Offset(offsetX, offsetY),
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (!preferAbove)
                    SizedBox(
                      width: bubbleWidth,
                      child: Align(
                        alignment: Alignment(arrowAlignX, 0),
                        child: CustomPaint(
                          size: _kArrowSize,
                          painter: _TooltipArrowPainter(color: widget.tooltipBackground, pointUp: true),
                        ),
                      ),
                    ),
                  bubbleBody,
                  if (preferAbove)
                    SizedBox(
                      width: bubbleWidth,
                      child: Align(
                        alignment: Alignment(arrowAlignX, 0),
                        child: CustomPaint(
                          size: _kArrowSize,
                          painter: _TooltipArrowPainter(color: widget.tooltipBackground, pointUp: false),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 统计概览数据项
class StatisticsOverviewItem {
  final String title;
  final String value;
  final String? subtitle;
  final Color? color;
  final VoidCallback? onTap;

  const StatisticsOverviewItem({
    required this.title,
    required this.value,
    this.subtitle,
    this.color,
    this.onTap,
  });
}

/// 带翻转动画的数字卡片组件
class _AnimatedNumberCard extends StatefulWidget {
  final String value;
  final TextStyle textStyle;

  const _AnimatedNumberCard({
    required this.value,
    required this.textStyle,
  });

  @override
  State<_AnimatedNumberCard> createState() => _AnimatedNumberCardState();
}

class _AnimatedNumberCardState extends State<_AnimatedNumberCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flipAnimation;
  String? _previousValue;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _flipAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(_AnimatedNumberCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.value != widget.value) {
      // 数值发生变化，触发翻转动画
      _previousValue = oldWidget.value;
      _controller.reset();
      _controller.forward().then((_) {
        setState(() {
          _previousValue = null;
        });
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flipAnimation,
      builder: (context, child) {
        final isFirstHalf = _flipAnimation.value < 0.5;

        if (_previousValue == null) {
          // 没有动画时，直接显示当前值
          return Text(
            widget.value,
            style: widget.textStyle,
          );
        }

        return AnimatedBuilder(
          animation: _flipAnimation,
          builder: (context, child) {
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // 3D透视效果
                ..rotateX(isFirstHalf
                    ? _flipAnimation.value * 1.5708 // π/2 弧度 = 90度
                    : (1.0 - _flipAnimation.value) * 1.5708),
              child: isFirstHalf
                  ? _buildNumberText(_previousValue!)
                  : _buildNumberText(widget.value),
            );
          },
        );
      },
    );
  }

  Widget _buildNumberText(String value) {
    return Container(
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        // 可选：添加轻微的背景色以增强翻转效果
        color: widget.textStyle.color?.withValues(alpha: 0.05),
      ),
      child: Text(
        value,
        style: widget.textStyle,
      ),
    );
  }
}

/// 简单的 tooltip 箭头画笔（与热力图一致的样式）
class _TooltipArrowPainter extends CustomPainter {
  final Color color;
  final bool pointUp; // true 向上，false 向下

  _TooltipArrowPainter({required this.color, this.pointUp = true});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path();
    if (pointUp) {
      // 上尖三角形
      path.moveTo(0, size.height);
      path.lineTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
    } else {
      // 下尖三角形
      path.moveTo(0, 0);
      path.lineTo(size.width / 2, size.height);
      path.lineTo(size.width, 0);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TooltipArrowPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.pointUp != pointUp;
  }
}
