// Regenerates every web, Android and iOS icon from AppLogoPainter.
//
//   flutter test tool/generate_icons.dart
//
// Runs under `flutter test` only because that's where dart:ui is available
// headless. It lives in tool/, so the normal `flutter test` (test/) skips it.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:emi_calculator/src/widgets/app_logo.dart';
import 'package:material_ui/material_ui.dart';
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

/// App Store Connect rejects app icons with an alpha channel, and
/// dart:ui always encodes RGBA. On macOS, flatten through JPEG (quality
/// 100) with `sips`; elsewhere print a reminder.
Future<void> _stripAlpha(String path) async {
  if (!Platform.isMacOS) {
    // ignore: avoid_print
    print('note: strip alpha from $path before App Store upload');
    return;
  }
  final tmp = '${Directory.systemTemp.path}/emi_icon_flatten.jpg';
  for (final args in [
    ['-s', 'format', 'jpeg', '-s', 'formatOptions', '100', path, '--out', tmp],
    ['-s', 'format', 'png', tmp, '--out', path],
  ]) {
    final r = await Process.run('sips', args);
    if (r.exitCode != 0) throw StateError('sips failed: ${r.stderr}');
  }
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

    // Android legacy launcher icons (API < 26): rounded square, 48dp.
    const densities = {
      'mdpi': 1.0,
      'hdpi': 1.5,
      'xhdpi': 2.0,
      'xxhdpi': 3.0,
      'xxxhdpi': 4.0,
    };
    const res = 'android/app/src/main/res';
    // Adaptive icon foreground (API 26+): 108dp canvas, glyph sized for the
    // 72dp visible area; gradient background is a drawable XML.
    const foreground = AppLogoPainter(background: false, glyphScale: 0.68);
    for (final e in densities.entries) {
      await _render(
        '$res/mipmap-${e.key}/ic_launcher.png',
        (48 * e.value).round(),
        rounded,
      );
      await _render(
        '$res/mipmap-${e.key}/ic_launcher_foreground.png',
        (108 * e.value).round(),
        foreground,
      );
    }

    // iOS: one PNG per entry already listed in AppIcon.appiconset, sized
    // from its name (Icon-App-83.5x83.5@2x.png → 167px). iOS applies its own
    // corner mask, so these are full-bleed.
    final iosDir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
    final name = RegExp(r'Icon-App-([\d.]+)x[\d.]+@(\d)x\.png$');
    for (final f in iosDir.listSync().whereType<File>()) {
      final m = name.firstMatch(f.path);
      if (m == null) continue;
      final px = (double.parse(m[1]!) * int.parse(m[2]!)).round();
      await _render(f.path, px, apple);
      await _stripAlpha(f.path);
    }
  });
}
