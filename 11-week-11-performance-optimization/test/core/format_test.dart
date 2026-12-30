import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/core/format.dart';

void main() {
  test('formatDateTime memakai zona lokal', () {
    final utc = DateTime.utc(2026, 10, 9, 4);
    expect(formatDateTime(utc), utc.toLocal().toString());
  });
}
