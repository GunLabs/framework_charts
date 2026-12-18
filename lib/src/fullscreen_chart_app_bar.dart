import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// framework_charts 全屏图表视图专用的极简 AppBar。
///
/// 源码级复制自 framework CustomAppBar（删除前）的 build 形态，仅保留
/// [FullscreenChartView] 实际使用的构造参数，视觉与行为零变化：
/// - SizedBox 包裹，高度 = AppBar 默认高度 + MediaQuery 顶部安全区
/// - macOS 下 leading 左侧 70px 红绿灯偏移
/// - elevation 0、centerTitle true、titleMedium(fontSize: 16) 标题样式
class FullscreenChartAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const FullscreenChartAppBar({
    super.key,
    required this.titleText,
    this.backgroundColor,
    this.leading,
    this.actions,
  });

  final String titleText;
  final Color? backgroundColor;
  final Widget? leading;
  final List<Widget>? actions;

  @override
  Size get preferredSize => AppBar().preferredSize;

  @override
  Widget build(BuildContext context) {
    final bool isMacOS =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
    final double macOsPadding = isMacOS ? 70.0 : 0.0;

    return SizedBox(
      height:
          AppBar().preferredSize.height + MediaQuery.of(context).padding.top,
      child: AppBar(
        backgroundColor: backgroundColor,
        leading: Padding(
          padding: EdgeInsets.only(left: macOsPadding),
          child: leading,
        ),
        leadingWidth: 56.0 + macOsPadding,
        elevation: 0,
        automaticallyImplyLeading: true,
        actions: actions,
        titleSpacing: NavigationToolbar.kMiddleSpacing,
        centerTitle: true,
        title: Text(
          titleText,
          style:
              Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 16),
        ),
      ),
    );
  }
}
