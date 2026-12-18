import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the app's real fonts so widget tests measure text like a phone.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f').readAsBytesSync())));
    }
    await l.load();
  }

  await load('NotoSans', ['NotoSans-Variable.ttf']);
  await load('IBMPlexMono', ['IBMPlexMono-Regular.ttf', 'IBMPlexMono-SemiBold.ttf']);
  await load('NotoSansBengali', ['NotoSansBengali-Variable.ttf']);
  // Icons in golden images (font ships with the Flutter SDK).
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (root != null && icons.existsSync()) {
    await (FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync()))))
        .load();
  }
  await testMain();
}
