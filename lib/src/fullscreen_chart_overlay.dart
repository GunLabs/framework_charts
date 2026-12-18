import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:framework/framework_core.dart';

/// 全屏图表（Overlay 版本）
/// 通过 OverlayEntry 覆盖当前页面，避免父树因路由/MediaQuery 变化导致的重建。
/// 支持两种“横屏体验”模式：
/// - system：使用 SystemChrome 强制横屏（可能引发全局重建）
/// - rotateContent（默认）：仅旋转内容，避免系统方向变更（无全局重建）
class FullscreenChartOverlay {
  static OverlayEntry? _entry;

  /// 当前是否已经展示
  static bool get isShowing => _entry != null;

  /// 横屏体验模式

  static Future<void> show({
    required BuildContext context,
    required String title,
    required Widget Function(BuildContext ctx) chartBuilder,
    Color? backgroundColor,
    FullscreenOrientationMode orientationMode = FullscreenOrientationMode.rotateContent,
    bool enableLandscape = true,
    bool hideStatusBar = false,
    EdgeInsetsGeometry? padding,
    VoidCallback? onEnter,
    VoidCallback? onExit,
    List<Widget> actions = const [],
  }) async {
    if (_entry != null) return;

    final resolvedBg = backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;

    final content = _FullscreenOverlayContent(
      title: title,
      chartBuilder: chartBuilder,
      backgroundColor: resolvedBg,
      orientationMode: orientationMode,
      enableLandscape: enableLandscape,
      hideStatusBar: hideStatusBar,
      padding: padding,
      onEnter: onEnter,
      onExit: onExit,
      actions: actions,
    );

    _entry = OverlayEntry(builder: (_) => content);
    Overlay.of(context, rootOverlay: true).insert(_entry!);
  }

  /// 关闭全屏
  static void hide() {
    _entry?.remove();
    _entry = null;
  }
}

enum FullscreenOrientationMode {
  /// 通过 SystemChrome 切换系统方向（横屏体验最接近原生，但可能触发全局重建）
  system,
  /// 仅旋转内容（避免系统方向变化，推荐）
  rotateContent,
}

class _FullscreenOverlayContent extends StatefulWidget {
  final String title;
  final Widget Function(BuildContext) chartBuilder;
  final Color backgroundColor;
  final FullscreenOrientationMode orientationMode;
  final bool enableLandscape;
  final bool hideStatusBar;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onEnter;
  final VoidCallback? onExit;
  final List<Widget> actions;

  const _FullscreenOverlayContent({
    required this.title,
    required this.chartBuilder,
    required this.backgroundColor,
    required this.orientationMode,
    required this.enableLandscape,
    required this.hideStatusBar,
    this.padding,
    this.onEnter,
    this.onExit,
    this.actions = const [],
  });

  @override
  State<_FullscreenOverlayContent> createState() => _FullscreenOverlayContentState();
}

class _FullscreenOverlayContentState extends State<_FullscreenOverlayContent>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  bool _exiting = false;
  late final AnimationController _controller;
  bool _animationStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
      reverseDuration: const Duration(milliseconds: 250),
    );
    _enter();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _enter() async {
    try {
      if (widget.enableLandscape && widget.orientationMode == FullscreenOrientationMode.system) {
        // 放开方向，再强制横屏
        await SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        await SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      }
      if (widget.hideStatusBar) {
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      }
      // 触发入场动画
      if (mounted) {
        widget.onEnter?.call();
        if (widget.orientationMode == FullscreenOrientationMode.rotateContent || !widget.enableLandscape) {
          _controller.forward(from: 0.0);
          _animationStarted = true;
        }
        setState(() {});
      }
    } catch (e) {
      LogService.instance.error('FullscreenChartOverlay', 'enter failed', error: e);
    }
  }

  // 在 system 模式下等待窗口度量变化（方向切换）后再启动入场动画
  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (!mounted) return;
    if (!(widget.enableLandscape && widget.orientationMode == FullscreenOrientationMode.system)) return;

    try {
      // 获取当前物理尺寸判断方向
      final view = WidgetsBinding.instance.platformDispatcher.views.isNotEmpty
          ? WidgetsBinding.instance.platformDispatcher.views.first
          : null;
      final size = view?.physicalSize;
      if (size == null) return;
      final bool isLandscape = size.width > size.height;
      if (isLandscape && !_animationStarted) {
        // 稍作延时，确保一次完整布局帧已提交，再启动动画
        Future.delayed(const Duration(milliseconds: 40), () {
          if (!mounted || _animationStarted) return;
          _controller.forward(from: 0.0);
          _animationStarted = true;
        });
      }
    } catch (_) {
      // 忽略异常，保持稳健
    }
  }

  Future<void> _exit() async {
    if (_exiting) return;
    _exiting = true;
    try {
      // 先播放退出动画
      if (mounted && _controller.status != AnimationStatus.dismissed) {
        await _controller.reverse();
      }
      if (widget.enableLandscape && widget.orientationMode == FullscreenOrientationMode.system) {
        // 恢复方向（保留竖屏为主）
        await SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        await SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
      }
      if (widget.hideStatusBar) {
        await SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.manual,
          overlays: SystemUiOverlay.values,
        );
      }
    } catch (e) {
      LogService.instance.error('FullscreenChartOverlay', 'exit failed', error: e);
    } finally {
      try {
        widget.onExit?.call();
      } finally {
        if (mounted) {
          FullscreenChartOverlay.hide();
        }
      }
    }
  }

  EdgeInsetsGeometry _contentPadding(BuildContext context) {
    if (widget.padding != null) return widget.padding!;
    // 在 rotateContent 模式下，旋转整个 Scaffold，避免特殊 padding；在 system 横屏下沿用适配
    final rotateWhole = widget.enableLandscape && widget.orientationMode == FullscreenOrientationMode.rotateContent;
    if (rotateWhole) {
      // 旋转内容时，统一给图表内容留出少量边距即可
      return const EdgeInsets.symmetric(horizontal: 16);
    } else if (widget.enableLandscape) {
      // system 横屏：参考旧实现
      return EdgeInsets.only(left: MediaQuery.of(context).padding.top + kToolbarHeight / 2);
    } else {
      return const EdgeInsets.all(16);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 采用 Material 包裹，按模式分别构建：
    // - rotateContent：仅旋转内容（含 AppBar），避免系统方向变更
    // - system：正常方向，交由系统横屏
    final appBarFg = widget.backgroundColor == Colors.black ? Colors.white : null;

    final rotateWhole = widget.enableLandscape && widget.orientationMode == FullscreenOrientationMode.rotateContent;

  if (rotateWhole) {
      // 仅旋转内容模式：横向布局，右侧为“纵向”的 AppBar（通过 RotatedBox 实现视觉横向）
      final appbar = SizedBox(
        height: kToolbarHeight,
        child: Row(
          children: [
            IconButton(icon: Icon(Icons.close, color: appBarFg), onPressed: _exit),
            Expanded(
              child: Center(
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 16, color: appBarFg),
                ),
              ),
            ),
            IconButton(icon: Icon(Icons.fullscreen_exit, color: appBarFg), onPressed: _exit),
            SizedBox(width: MediaQuery.of(context).padding.top + 16),
          ],
        ),
      );

      final content = Material(
        color: widget.backgroundColor,
        child: Column(
          children: [
            // 顶部留出安全区（竖屏 top，对应横向左边的留白）
            SizedBox(height: MediaQuery.of(context).padding.top),
            Expanded(
              child: Row(
                children: [
                  // 图表内容（旋转 90 度）
                  Expanded(
                    child: Padding(
                      padding: _contentPadding(context),
                      child: RotatedBox(
                        quarterTurns: 1,
                        child: Builder(builder: widget.chartBuilder),
                      ),
                    ),
                  ),
                  // AppBar（同样旋转 90 度）
                  RotatedBox(quarterTurns: 1, child: appbar),
                ],
              ),
            ),
          ],
        ),
      );
      return _buildModalAnimation(
      controller: _controller,
      child: content,
    );
  } else { // system 模式：标准 Scaffold + AppBar，不旋转内容
    final body = Padding(
      padding: _contentPadding(context),
      child: Center(child: Builder(builder: widget.chartBuilder)),
    );

    final content = Material(
      color: widget.backgroundColor,
      child: SafeArea(
        left: false,
        right: false,
        top: false,
        bottom: false,
        child: Scaffold(
          backgroundColor: widget.backgroundColor,
          appBar: AppBar(
            backgroundColor: widget.backgroundColor,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(icon: Icon(Icons.close, color: appBarFg), onPressed: _exit),
            title: Text(widget.title, textAlign: TextAlign.center, style: TextStyle(color: appBarFg)),
            actions: [
              ...widget.actions,
              IconButton(icon: Icon(Icons.fullscreen_exit, color: appBarFg), onPressed: _exit),
              const SizedBox(width: 16),
            ],
          ),
          body: body,
        ),
      ),
    );
    return _buildModalAnimation(
      controller: _controller,
      child: content,
    );
  }

  }
  Widget _buildModalAnimation({
    required AnimationController controller,
    required Widget child,
  }) {
    final fade = CurvedAnimation(parent: controller, curve: Curves.easeOut);
    final scale = Tween<double>(begin: 0.92, end: 1.0)
        .animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic));
    return AnimatedBuilder(
      animation: controller,
      builder: (_, c) => FadeTransition(
        opacity: fade,
        child: ScaleTransition(scale: scale, child: c),
      ),
      child: child,
    );
  }
}
