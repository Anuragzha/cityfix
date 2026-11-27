import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('design system exposes bundled font metadata', () {
    expect(CityFixDesignSystemPackage.packageName, 'cityfix_design_system');
    expect(CityFixDesignSystemPackage.fontFamily, 'Inter');
  });
}
