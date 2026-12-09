import 'package:app/core/dashboard_layout/dashboard_widget_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the app registry matches the server catalogue: one notifications panel, key figures included', () {
    final ids = dashboardWidgetDefs.map((w) => w.id).toList();
    expect(ids.toSet().length, ids.length, reason: 'ids must be unique');
    expect(ids, contains('kpi_row'));
    expect(ids, contains('notifications'));
    expect(ids, isNot(contains('staff_notifications')));
    expect(ids, isNot(contains('customer_supplier_notifications')));
    expect(ids.length, 12);
  });
}
