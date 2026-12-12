import 'package:flutter_test/flutter_test.dart';
import 'package:lingoshelf/utils/app_version.dart';

void main() {
  test('short release names preserve build IDs and prerelease suffixes', () {
    expect(displayAppVersion('1.1.0+6360'), '1.1+6360');
    expect(displayAppVersion('1.1.0'), '1.1');
    expect(displayAppVersion('1.1.1+6361'), '1.1.1+6361');
    expect(displayAppVersion('1.2.0-rc.1+6370'), '1.2.0-rc.1+6370');
  });
}
