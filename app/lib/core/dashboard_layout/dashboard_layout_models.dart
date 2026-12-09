/// Dashboard customization. Mirrors the backend's `DashboardWidgetSize`
/// enum and `LayoutEntry` response shape exactly.
library;

const dashboardWidgetSizes = ['SMALL', 'MEDIUM', 'LARGE', 'FULL_WIDTH'];

class DashboardLayoutItem {
  const DashboardLayoutItem({
    required this.widgetId,
    required this.positionOrder,
    required this.column,
    required this.size,
    required this.isVisible,
  });

  final String widgetId;
  final int positionOrder;
  final int column;

  /// SMALL | MEDIUM | LARGE | FULL_WIDTH
  final String size;
  final bool isVisible;

  DashboardLayoutItem copyWith({int? positionOrder, int? column, String? size, bool? isVisible}) => DashboardLayoutItem(
    widgetId: widgetId,
    positionOrder: positionOrder ?? this.positionOrder,
    column: column ?? this.column,
    size: size ?? this.size,
    isVisible: isVisible ?? this.isVisible,
  );

  factory DashboardLayoutItem.fromJson(Map<String, dynamic> json) => DashboardLayoutItem(
    widgetId: json['widgetId'] as String,
    positionOrder: json['positionOrder'] as int,
    column: json['column'] as int,
    size: json['size'] as String,
    isVisible: json['isVisible'] as bool,
  );

  Map<String, dynamic> toJson() => {'widgetId': widgetId, 'positionOrder': positionOrder, 'column': column, 'size': size, 'isVisible': isVisible};
}
