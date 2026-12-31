import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

Future<void> savePng(ui.Image image, String path) async {
  final pixels = await image.toByteData();
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(
      _encodeOpaquePng(pixels!.buffer.asUint8List(), image.width, image.height),
    );
}

/// A PNG without an alpha channel, so that it cannot cause trouble when it is
/// uploaded to the App Store. Flutter's own encoder always adds one.
Uint8List _encodeOpaquePng(Uint8List rgba, int width, int height) {
  // Every row starts with its filter: 0, stored as is.
  final rows = Uint8List(height * (1 + width * 3));
  var to = 0;
  for (var from = 0; from < rgba.length; from += 4) {
    if (from % (width * 4) == 0) to++;
    if (rgba[from + 3] != 255) throw StateError('The picture is see-through.');
    rows[to++] = rgba[from];
    rows[to++] = rgba[from + 1];
    rows[to++] = rgba[from + 2];
  }

  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8) // Bits per color.
    ..setUint8(9, 2); // Red, green and blue, no alpha.
  final png = BytesBuilder()
    ..add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  for (final (type, data) in [
    ('IHDR', header.buffer.asUint8List()),
    ('IDAT', ZLibEncoder(level: 9).convert(rows)),
    ('IEND', const <int>[]),
  ]) {
    final body = [...ascii.encode(type), ...data];
    png
      ..add(_uint32(data.length))
      ..add(body)
      ..add(_uint32(_crc32(body)));
  }
  return png.takeBytes();
}

Uint8List _uint32(int value) =>
    (ByteData(4)..setUint32(0, value)).buffer.asUint8List();

/// The checksum that ends every part of a PNG.
int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = crc.isOdd ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}
