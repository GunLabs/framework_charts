import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:framework/framework_core.dart';

import 'fullscreen_chart_app_bar.dart';

/// 通用的全屏图表视图组件
/// 可以接受任何Widget作为图表内容进行全屏显示
class FullscreenChartView extends StatefulWidget {
  /// 图表标题
  final String title;

  /// 图表内容构建器
  final Widget Function(BuildContext context) chartBuilder;

  /// 背景色，默认为黑色
  final Color? backgroundColor;

  /// 是否在进入全屏时自动切换到横屏模式
  final bool enableLandscape;

  /// 是否隐藏状态栏
  final bool hideStatusBar;

  /// 自定义padding，如果为null则自动计算刘海屏适配
  final EdgeInsetsGeometry? padding;

  /// 全屏进入回调
  final VoidCallback? onEnterFullscreen;

  /// 全屏退出回调
  final VoidCallback? onExitFullscreen;

  /// 图表加载失败提示文案（由 app 注入，避免包内硬编码）
  final String loadFailureText;

  /// 返回重试提示文案（由 app 注入，避免包内硬编码）
  final String retryHintText;

  const FullscreenChartView({
    super.key,
    required this.title,
    required this.chartBuilder,
    this.backgroundColor,
    this.enableLandscape = true,
    this.hideStatusBar = true,
    this.padding,
    this.onEnterFullscreen,
    this.onExitFullscreen,
    required this.loadFailureText,
    required this.retryHintText,
  });

  /// 静态方法：推送到全屏视图
  static Future<void> push(
    BuildContext context, {
    required String title,
    required Widget Function(BuildContext context) chartBuilder,
    Color? backgroundColor,
    bool enableLandscape = true,
    bool hideStatusBar = true,
    EdgeInsetsGeometry? padding,
    VoidCallback? onEnterFullscreen,
    VoidCallback? onExitFullscreen,
    required String loadFailureText,
    required String retryHintText,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FullscreenChartView(
          title: title,
          chartBuilder: chartBuilder,
          backgroundColor: backgroundColor,
          enableLandscape: enableLandscape,
          hideStatusBar: hideStatusBar,
          padding: padding,
          onEnterFullscreen: onEnterFullscreen,
          onExitFullscreen: onExitFullscreen,
          loadFailureText: loadFailureText,
          retryHintText: retryHintText,
        ),
        settings: const RouteSettings(name: '/fullscreen_chart'),
      ),
    );
  }

  @override
  State<FullscreenChartView> createState() => _FullscreenChartViewState();
}

class _FullscreenChartViewState extends State<FullscreenChartView> {
  bool _isDisposing = false;

  @override
  void initState() {
    super.initState();
    if (widget.enableLandscape) {
      _enterFullscreenMode();
    } else {
      widget.onEnterFullscreen?.call();
    }
  }

  Future<void> _enterFullscreenMode() async {
    try {
      // 在进入全屏时动态启用屏幕旋转支持
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);

      // 然后强制切换到横屏模式以获得更好的图表显示效果
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);

      // 隐藏状态栏以获得更沉浸的体验
      if (widget.hideStatusBar) {
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      }

      widget.onEnterFullscreen?.call();
    } catch (e) {
      LogService.instance.error('FullscreenChartView', 'Failed to set fullscreen mode', error: e);
    }
  }

  Future<void> _exitFullscreenMode() async {
    // 如果组件正在销毁，直接返回，避免操作已销毁的组件
    if (_isDisposing || !mounted) {
      LogService.instance.debug('FullscreenChartView',
          'Skip exit fullscreen - disposing: $_isDisposing, mounted: $mounted');
      return;
    }

    try {
      // 设置销毁标志
      _isDisposing = true;

      // 恢复所有支持的方向，让系统决定当前最合适的方向
      // 不强制指定竖屏，避免 view controller 不支持的错误
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);

      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      // 再次检查组件状态
      if (_isDisposing && !mounted) return;

      // 显示状态栏
      if (widget.hideStatusBar) {
        await SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.manual,
          overlays: SystemUiOverlay.values,
        );
      }

      // 最后检查组件状态后调用回调
      if (!_isDisposing && mounted) {
        widget.onExitFullscreen?.call();
      }
    } catch (e) {
      LogService.instance.error('FullscreenChartView', 'Failed to exit fullscreen mode', error: e);
      // 即使出错，也要尝试调用回调，确保业务逻辑正常
      if (!_isDisposing && mounted) {
        widget.onExitFullscreen?.call();
      }
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _isDisposing = true;
    // 不在 dispose 中调用异步方法，避免生命周期冲突
    super.dispose();
  }

  EdgeInsetsGeometry _getContentPadding(BuildContext context) {
    if (widget.padding != null) {
      return widget.padding!;
    }

    // 自动计算刘海屏适配padding
    if (widget.enableLandscape) {
      // 横屏模式：只需要考虑左右两侧的刘海屏
      return EdgeInsets.only(
          left: MediaQuery.of(context).padding.top + kToolbarHeight / 2);
    } else {
      // 竖屏模式：使用标准padding
      return const EdgeInsets.all(16);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 阻止默认的弹出行为，我们手动控制
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop && !_isDisposing && mounted) {
          // 先执行退出全屏逻辑
          if (widget.enableLandscape) {
            await _exitFullscreenMode();
          } else {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: widget.backgroundColor,
        appBar: FullscreenChartAppBar(
          titleText: widget.title,
          backgroundColor: widget.backgroundColor,
          leading: IconButton(
            icon: Icon(
              Icons.close,
              color:
                  widget.backgroundColor == Colors.black ? Colors.white : null,
            ),
            onPressed: () async {
              HapticService.instance.lightFeedback();
              if (!_isDisposing && mounted) {
                if (widget.enableLandscape) {
                  await _exitFullscreenMode();
                } else {
                  Navigator.of(context).pop();
                }
              }
            },
          ),
          actions: [
            IconButton(
              icon: Icon(
                Icons.fullscreen_exit,
                color: widget.backgroundColor == Colors.black
                    ? Colors.white
                    : null,
              ),
              onPressed: () async {
                HapticService.instance.lightFeedback();
                if (!_isDisposing && mounted) {
                  if (widget.enableLandscape) {
                    await _exitFullscreenMode();
                  } else {
                    Navigator.of(context).pop();
                  }
                }
              },
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: Padding(
          padding: _getContentPadding(context),
          child: Center(
            child: _isDisposing
                ? const SizedBox.shrink()
                : _buildChartSafely(context),
          ),
        ),
      ),
    );
  }

  /// 安全地构建图表，带有错误边界保护
  Widget _buildChartSafely(BuildContext context) {
    // 首先检查组件是否正在销毁或已经 unmounted
    if (_isDisposing || !mounted) {
      LogService.instance.debug('FullscreenChartView',
          'Skipping chart build - disposing: $_isDisposing, mounted: $mounted');
      return const SizedBox.shrink();
    }

    try {
      return widget.chartBuilder(context);
    } catch (e) {
      LogService.instance.error('FullscreenChartView', 'Error building chart', error: e);

      // 如果是生命周期相关的错误，直接返回空组件
      if (e.toString().contains('unmounted') ||
          e.toString().contains('defunct')) {
        return const SizedBox.shrink();
      }

      // 其他错误返回友好的错误提示
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              widget.loadFailureText,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              widget.retryHintText,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }
  }
}
