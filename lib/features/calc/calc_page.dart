import 'package:material_ui/material_ui.dart';

import 'calc_defs.dart';

/// Generic input form plus live results, driven by a [CalcDef].
class CalcPage extends StatefulWidget {
  const CalcPage({super.key});

  @override
  State<CalcPage> createState() => _CalcPageState();
}

class _CalcPageState extends State<CalcPage> {
  late final Map<String, TextEditingController> _c = {
    for (final f in calcDef.fields)
      f.key: TextEditingController(text: _fmt(f.def)),
  };

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, double> _values() => {
        for (final f in calcDef.fields)
          f.key: double.tryParse(_c[f.key]!.text.trim().replaceAll(',', '.')) ??
              0,
      };

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final rows = calcDef.compute(_values());
    return Scaffold(
      appBar: AppBar(title: Text(ar ? calcDef.titleAr : calcDef.titleEn)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(ar ? calcDef.noteAr : calcDef.noteEn,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          const SizedBox(height: 4),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final r in rows)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(ar ? r.ar : r.en,
                                style: r.bold
                                    ? const TextStyle(
                                        fontWeight: FontWeight.bold)
                                    : null),
                          ),
                          Text(r.value,
                              textDirection: TextDirection.ltr,
                              style: r.bold
                                  ? const TextStyle(
                                      fontWeight: FontWeight.bold)
                                  : null),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final f in calcDef.fields)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextField(
                key: Key('calc_${f.key}'),
                controller: _c[f.key],
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: ar ? f.ar : f.en,
                  suffixText: f.suffix,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          const SizedBox(height: 12),
          Text(ar ? calcDef.sourceAr : calcDef.sourceEn,
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
