import 'dart:js_interop';
import 'dart:typed_data';

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> phan, _KieuBlob kieu);
}

extension type _KieuBlob._(JSObject _) implements JSObject {
  external factory _KieuBlob({String type});
}

@JS('URL.createObjectURL')
external String _taoUrl(_Blob b);

@JS('URL.revokeObjectURL')
external void _boUrl(String u);

Uri uriTuByte(Uint8List byte, String kieu) => Uri.parse(_taoUrl(_Blob(<JSAny>[byte.toJS].toJS, _KieuBlob(type: kieu))));
void boUriAm(Uri u) { if (u.scheme == 'blob') _boUrl(u.toString()); }
