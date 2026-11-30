class CalcField {
  const CalcField(this.key, this.en, this.ar, this.def, [this.suffix]);
  final String key;
  final String en;
  final String ar;
  final double def;
  final String? suffix;
}

class CalcRow {
  const CalcRow(this.en, this.ar, this.value, [this.bold = false]);
  final String en;
  final String ar;
  final String value;
  final bool bold;
}

class CalcDef {
  const CalcDef({
    required this.titleEn,
    required this.titleAr,
    required this.noteEn,
    required this.noteAr,
    required this.sourceEn,
    required this.sourceAr,
    required this.fields,
    required this.compute,
  });
  final String titleEn;
  final String titleAr;
  final String noteEn;
  final String noteAr;
  final String sourceEn;
  final String sourceAr;
  final List<CalcField> fields;
  final List<CalcRow> Function(Map<String, double> v) compute;
}

String money(double v) => '${v < 0 ? '-' : ''}\$${v.abs().toStringAsFixed(2)}';
String pct(double v) => '${v.toStringAsFixed(1)}%';
