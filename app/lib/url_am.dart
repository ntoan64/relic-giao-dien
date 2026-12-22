import 'dart:typed_data';

Uri uriTuByte(Uint8List byte, String kieu) => Uri.dataFromBytes(byte, mimeType: kieu);
void boUriAm(Uri u) {}
