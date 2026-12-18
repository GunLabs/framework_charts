import 'package:flutter/material.dart';

/// Syncfusion堆叠柱状图数据系列模型
/// 用于定义堆叠柱状图中每个系列的信息
///
/// 注：堆叠柱状图 widget（`CustomSyncfusionStackedColumnChart`）已无消费者，
/// 于 2026-06-27 删除；仅本数据模型仍被 app 侧使用，故保留。
class SyncfusionStackedColumnSeriesData {
  /// 系列名称，显示在图例中
  final String name;

  /// 系列数据列表
  final List<Map<String, dynamic>> data;

  /// 系列颜色
  final Color color;

  /// X轴值映射器字段名
  final String xValueField;

  /// Y轴值映射器字段名
  final String yValueField;

  const SyncfusionStackedColumnSeriesData({
    required this.name,
    required this.data,
    required this.color,
    this.xValueField = 'x',
    this.yValueField = 'y',
  });
}
