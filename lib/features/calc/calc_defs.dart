import 'calc_types.dart';

const calcDef = CalcDef(
  titleEn: 'Azure subnet calculator',
  titleAr: 'حاسبة الشبكات الفرعية في Azure',
  noteEn:
      'Enter an IPv4 address and a CIDR prefix. The results apply Azure\'s rule: five addresses in every subnet are reserved (the first four and the last), so usable hosts are the total minus five. The numbers start as an example, so change them to your own network.',
  noteAr:
      'أدخل عنوان IPv4 وبادئة CIDR. تطبق النتائج قاعدة Azure: خمسة عناوين محجوزة في كل شبكة فرعية (الأربعة الأولى والأخير)، لذا فإن المضيفين القابلين للاستخدام هم الإجمالي ناقص خمسة. تبدأ الأرقام كمثال فغيّرها لشبكتك.',
  sourceEn:
      'Azure reserves the first four addresses and the last address in each subnet: Azure Virtual Network FAQ (learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-faq, read Nov 30, 2026). The arithmetic is plain binary math computed in the app. Independent app, not affiliated with or endorsed by Microsoft.',
  sourceAr:
      'يحجز Azure العناوين الأربعة الأولى والعنوان الأخير في كل شبكة فرعية: الأسئلة الشائعة عن الشبكة الافتراضية في Azure (learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-faq، قُرئت بتاريخ 30 نوفمبر 2026). الحساب رياضيات ثنائية بسيطة داخل التطبيق. تطبيق مستقل وغير تابع لمايكروسوفت ولا تعتمده.',
  fields: [
    CalcField('o1', 'First octet', 'الجزء الأول', 10),
    CalcField('o2', 'Second octet', 'الجزء الثاني', 0),
    CalcField('o3', 'Third octet', 'الجزء الثالث', 0),
    CalcField('o4', 'Fourth octet', 'الجزء الرابع', 0),
    CalcField('prefix', 'CIDR prefix (0-32)', 'بادئة CIDR (0-32)', 24, '/'),
  ],
  compute: _compute,
);

String _ip(int v) =>
    '${(v >> 24) & 255}.${(v >> 16) & 255}.${(v >> 8) & 255}.${v & 255}';

List<CalcRow> _compute(Map<String, double> v) {
  int oct(String k) => v[k]!.round().clamp(0, 255);
  final prefix = v['prefix']!.round().clamp(0, 32);
  final ip = (oct('o1') << 24) | (oct('o2') << 16) | (oct('o3') << 8) | oct('o4');
  final mask = prefix == 0 ? 0 : (0xFFFFFFFF << (32 - prefix)) & 0xFFFFFFFF;
  final network = ip & mask;
  final broadcast = network | (~mask & 0xFFFFFFFF);
  final total = 1 << (32 - prefix);
  final usable = total - 5 < 0 ? 0 : total - 5;
  return [
    CalcRow('Network address', 'عنوان الشبكة', _ip(network)),
    CalcRow('Broadcast address', 'عنوان البث', _ip(broadcast)),
    CalcRow('Subnet mask', 'قناع الشبكة', _ip(mask)),
    CalcRow('Default gateway (Azure reserves .1)', 'البوابة الافتراضية (يحجز Azure العنوان .1)',
        _ip(network + 1)),
    CalcRow('Total addresses', 'إجمالي العناوين', '$total'),
    CalcRow('Usable hosts in Azure (total - 5)', 'المضيفون القابلون للاستخدام في Azure (الإجمالي - 5)',
        '$usable', true),
  ];
}
