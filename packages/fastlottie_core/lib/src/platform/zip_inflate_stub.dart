import 'dart:typed_data';

import 'package:archive/archive.dart';

// Web uses the existing bounded archive decoder.
Uint8List? tryInflateZipEntry(ZipFile file) => null;
