import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'api.dart';
import 'ban_ghi.dart' show banGhiDangMo;
import 'giao_dien.dart' show nangCao;
import 'ho_so.dart' show mucHoSo;
import 'thong_bao.dart';
import 'widget_relic.dart';

const khoaDonCho = 'relic_don_cho';
const hanBuocDon = Duration(seconds: 3);
const _kho = FlutterSecureStorage();

Future<void> xoaTepTam(Directory thuMuc) async {
  try {
    await for (final f in thuMuc.list()) {
      if (f is File && f.uri.pathSegments.last.startsWith('relic-lenh-cho.')) await f.delete().catchError((_) => f);
    }
  } catch (_) {}
}

final Map<String, Future<void> Function()> buocDon = {
  'thong_bao': ThongBao.huyHet,
  'ghi_live': dungGhiLive,
  'widget': () => capNhatWidget(const {}),
  'khoa': () => ApiRelic.i.xoaKhoaTaiKhoan(con: () => !ApiRelic.i.daVao),
  'tep_tam': () async { if (!kIsWeb) await xoaTepTam(await getTemporaryDirectory()); },
};

final _dangChay = <Future<void>>{};

Future<void> choDonXong({Duration toiDa = const Duration(seconds: 10)}) async {
  if (_dangChay.isEmpty) return;
  try { await Future.wait(_dangChay.toList()).timeout(toiDa); } catch (_) {}
}

Future<void> _chay(Iterable<String> ten) async {
  final hong = <String>[];
  for (final t in ten) {
    final f = buocDon[t];
    if (f == null) continue;
    try {
      final viec = f();
      _dangChay.add(viec);
      viec.whenComplete(() {
        _dangChay.remove(viec);
        if (ApiRelic.i.daVao) lamMoiAction.value++;
      }).ignore();
      await viec.timeout(hanBuocDon);
    } catch (e) {
      debugPrint('Dọn máy: bước $t chưa xong ($e)');
      hong.add(t);
    }
  }
  try {
    hong.isEmpty ? await _kho.delete(key: khoaDonCho).timeout(hanBuocDon) : await _kho.write(key: khoaDonCho, value: hong.join(',')).timeout(hanBuocDon);
  } catch (_) {}
}

Future<void> donMayKhiDangXuat() async {
  ApiRelic.i.tenBanGhi.clear();
  nangCao.value = false;
  mucHoSo.value = null;
  banGhiDangMo.value = null;
  await _chay(buocDon.keys);
}

Future<void> donPhanConLai() async {
  String? cho;
  try { cho = await _kho.read(key: khoaDonCho).timeout(hanBuocDon); } catch (_) {}
  if (cho == null || cho.isEmpty) return;
  await _chay(cho.split(','));
}
