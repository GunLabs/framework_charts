/// Syncfusion雷达图数据模型
///
/// 注：雷达图 widget（`CustomSyncfusionRadarChart`）已无消费者，于 2026-06-27 删除；
/// 仅本数据模型仍被 app 侧使用，故保留。
class SyncfusionRadarChartData {
  /// 维度名称
  final String dimension;

  /// 数值
  final double value;

  /// 最大值（用于计算比例）
  final double maxValue;

  const SyncfusionRadarChartData({
    required this.dimension,
    required this.value,
    this.maxValue = 100,
  });

  /// 获取标准化的值（0-1之间）
  double get normalizedValue => value / maxValue;
}
