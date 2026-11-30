import 'package:flutter_test/flutter_test.dart';
import 'package:az104prep/features/calc/calc_defs.dart';

void main() {
  test('worked example matches hand calculation', () {
    final v = {for (final f in calcDef.fields) f.key: f.def};
    final rows = calcDef.compute(v);
    String val(String en) => rows.firstWhere((r) => r.en == en).value;
    expect(val('Network address'), '10.0.0.0');
    expect(val('Broadcast address'), '10.0.0.255');
    expect(val('Subnet mask'), '255.255.255.0');
    expect(val('Default gateway (Azure reserves .1)'), '10.0.0.1');
    expect(val('Total addresses'), '256');
    expect(val('Usable hosts in Azure (total - 5)'), '251');
  });

  test('usable hosts subtract the five Azure-reserved addresses', () {
    final v = {for (final f in calcDef.fields) f.key: f.def};
    v['prefix'] = 29;
    final rows = calcDef.compute(v);
    expect(rows.firstWhere((r) => r.en == 'Total addresses').value, '8');
    expect(
        rows.firstWhere((r) => r.en == 'Usable hosts in Azure (total - 5)').value,
        '3');
    expect(rows.firstWhere((r) => r.en == 'Network address').value, '10.0.0.0');
  });

  test('octets and prefix are clamped to valid ranges', () {
    final v = {for (final f in calcDef.fields) f.key: f.def};
    v['o1'] = 999;
    v['prefix'] = 99;
    final rows = calcDef.compute(v);
    expect(rows.firstWhere((r) => r.en == 'Total addresses').value, '1');
  });
}
