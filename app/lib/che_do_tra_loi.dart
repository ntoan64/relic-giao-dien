import 'package:flutter/material.dart' hide Text, InputDecoration;
import 'ngon_ngu.dart';

const cheDoSan = {
  'nhanh': {'ten': 'Nhanh', 'ten_en': 'Fast', 'cau': 'Trả lời ngay, hợp câu ngắn', 'cau_en': 'Answers right away, for short questions', 'can_cao': false},
  'binh_thuong': {'ten': 'Bình thường', 'ten_en': 'Standard', 'cau': 'Hợp hầu hết câu hỏi', 'cau_en': 'Right for most questions', 'can_cao': true},
  'suy_nghi': {'ten': 'Suy nghĩ kỹ', 'ten_en': 'Think deeper', 'cau': 'Chậm hơn, để viết, phân tích, so sánh', 'cau_en': 'Slower, for writing, analysis, comparisons', 'can_cao': true},
};

class CheDo {
  String chon = 'binh_thuong';
  Map ds = cheDoSan;
  bool cao = true, manh = true, khoaRieng = false;
  Map suDung = const {};

  bool get _en => ngonNgu.value == 'en';
  Map _m(String m) => ds[m] is Map ? ds[m] as Map : cheDoSan[m]!;
  String ten(String m) => '${_m(m)[_en ? 'ten_en' : 'ten'] ?? cheDoSan[m]![_en ? 'ten_en' : 'ten']}';
  String cau(String m) => '${_m(m)[_en ? 'cau_en' : 'cau'] ?? cheDoSan[m]![_en ? 'cau_en' : 'cau']}';

  ({int con, int toiDa})? luot(String m) {
    final l = suDung[m == 'suy_nghi' ? 'suy_nghi' : m == 'binh_thuong' ? 'ai' : ''];
    if (l is! Map || l['toi_da'] is! num) return null;
    final toiDa = (l['toi_da'] as num).toInt();
    return (con: (toiDa - ((l['da'] as num?)?.toInt() ?? 0)).clamp(0, toiDa), toiDa: toiDa);
  }

  bool get hetSuyNghi => luot('suy_nghi')?.con == 0;
  bool duocChon(String m) => (_m(m)['can_cao'] != true || cao) && !(m == 'suy_nghi' && hetSuyNghi);
  String get dung => !cao ? 'nhanh' : chon == 'suy_nghi' && hetSuyNghi ? 'binh_thuong' : chon;
  String get header => dung.replaceAll('_', '-');

  void napDuLieu(Map d) {
    final c = d['che_do_tra_loi'];
    if (c is Map) {
      if (c['ds'] is Map) ds = c['ds'] as Map;
      if (cheDoSan.containsKey(c['luu'])) chon = '${c['luu']}';
    }
    manh = d['co_model_manh'] != false;
    if (d['su_dung'] is Map) suDung = d['su_dung'] as Map;
  }

  String get dong {
    if (!cao) return nn('${ten('binh_thuong')} và ${ten('suy_nghi')} có ở gói Pro.', '${ten('binh_thuong')} and ${ten('suy_nghi')} come with Pro.');
    if (chon == 'suy_nghi' && hetSuyNghi) {
      final t = luot('suy_nghi')!.toiDa;
      return nn('Đã dùng hết $t lần ${ten('suy_nghi')} tuần này, có lại 15h Chủ nhật. Đang dùng ${ten('binh_thuong')}.',
          "You've used all $t ${ten('suy_nghi')} turns this week; they come back Sunday 3 PM. Using ${ten('binh_thuong')}.");
    }
    if (dung != 'nhanh' && !manh) {
      return nn('${ten(dung)} đang tạm nghỉ. Câu này Relic trả lời bằng Nhanh${dung == 'suy_nghi' ? ', không trừ lượt Suy nghĩ kỹ' : ''}.',
          '${ten(dung)} is resting right now. Relic answers this one with Fast${dung == 'suy_nghi' ? ' and uses no Think deeper turn' : ''}.');
    }
    final l = luot(dung);
    return [ten(dung), cau(dung), if (l != null) nn('còn ${l.con}/${l.toiDa} tuần này', '${l.con}/${l.toiDa} left this week')].join(' · ');
  }
}

class ChonCheDo extends StatelessWidget {
  const ChonCheDo({super.key, required this.cd, required this.doi});
  final CheDo cd;
  final ValueChanged<String> doi;
  @override
  Widget build(BuildContext context) => SegmentedButton<String>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact, tapTargetSize: MaterialTapTargetSize.padded),
        segments: [for (final m in cheDoSan.keys) ButtonSegment(value: m, enabled: cd.duocChon(m), label: Semantics(inMutuallyExclusiveGroup: true, checked: m == cd.dung, child: Text(cd.ten(m), style: const TextStyle(fontSize: 13))))],
        selected: {cd.dung},
        onSelectionChanged: (s) => doi(s.first),
      );
}
