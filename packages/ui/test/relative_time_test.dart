import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

void main() {
  test('how long ago, at the edge of each step', () {
    String ago(Duration d) => relativeTime(DateTime.now().subtract(d));
    expect(ago(const Duration(seconds: 50)), 'Just now');
    expect(ago(const Duration(minutes: 1)), '1m ago');
    expect(ago(const Duration(minutes: 60)), '1h ago');
    expect(ago(const Duration(hours: 24)), 'Yesterday');
    expect(ago(const Duration(days: 2)), '2d ago');
    expect(ago(const Duration(days: 7)), '1w ago');
    expect(relativeTime(DateTime(2020, 3, 9)), '2020-03-09');
  });
}
