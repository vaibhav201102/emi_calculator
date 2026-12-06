// Regenerates every web icon from AppLogoPainter.
//
//   flutter test tool/generate_icons.dart
//
// Runs under `flutter test` only because that's where dart:ui is available
// headless. It lives in tool/, so the normal `flutter test` (test/) skips it.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:emi_calculator/src/widgets/app_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _render(String path, int px, AppLogoPainter painter) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = Size.square(px.toDouble());
  painter.paint(canvas, size);
  final image = await recorder.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
  // ignore: avoid_print
  print('wrote $path (${px}px)');
}

void main() {
  test('generate icons', () async {
    const rounded = AppLogoPainter();
    // Maskable: full bleed, glyph inside the 80% safe-zone circle.
    const maskable = AppLogoPainter(fullBleed: true, glyphScale: 0.8);
    // iOS rounds the corners itself, so give it a full square.
    const apple = AppLogoPainter(fullBleed: true, glyphScale: 0.9);

    await _render('web/favicon.png', 64, rounded);
    await _render('web/icons/Icon-192.png', 192, rounded);
    await _render('web/icons/Icon-512.png', 512, rounded);
    await _render('web/icons/Icon-maskable-192.png', 192, maskable);
    await _render('web/icons/Icon-maskable-512.png', 512, maskable);
    await _render('web/icons/apple-touch-icon.png', 180, apple);
    await _render('assets/readme/logo.png', 256, rounded);
  });
}
