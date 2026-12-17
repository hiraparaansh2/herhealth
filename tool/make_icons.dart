// Prepares the launcher-icon pictures from the official HerHealth logo.
//
// Run from the herhealth folder (only needed when the logo changes):
//     dart run tool/make_icons.dart
//     dart run flutter_launcher_icons
//
// The logo file (assets/icon/herhealth_logo_original.png) is a purple rounded tile
// on a light page. Nothing is redrawn: this script only CUTS the tile out and
// resizes it. It writes:
//
//   assets/icon/app_icon.png             the tile, corners transparent (old Android, web)
//   assets/icon/app_icon_foreground.png  adaptive icon, front layer: the tile, smaller,
//                                        so the whole drawing stays inside the "safe
//                                        zone" that every phone shows (round, square...)
//   assets/icon/app_icon_background.png  adaptive icon, back layer: the tile's own
//                                        purple gradient, continued to the edges
//   assets/images/logo.png               smaller copy for the splash screens in the app
//   android/.../drawable-xxhdpi/launch_logo.png   logo for the Android start screen
import 'dart:io';
import 'dart:math';

import 'package:image/image.dart' as img;

void main() {
  final img.Image page =
      img.decodeImage(File('assets/icon/herhealth_logo_original.png').readAsBytesSync())!.convert(numChannels: 4);

  // 1. Find the tile: walk from each side of the middle row / column until a dark pixel.
  bool dark(int x, int y) {
    final p = page.getPixel(x, y);
    return (p.r + p.g + p.b) / 3 < 120;
  }

  final int midX = page.width ~/ 2, midY = page.height ~/ 2;
  int left = 0, right = page.width - 1, top = 0, bottom = page.height - 1;
  while (!dark(left, midY)) {
    left++;
  }
  while (!dark(right, midY)) {
    right--;
  }
  while (!dark(midX, top)) {
    top++;
  }
  while (!dark(midX, bottom)) {
    bottom--;
  }
  final int size = min(right - left, bottom - top) + 1;
  stdout.writeln('Tile found at ($left, $top), $size x $size pixels');
  final img.Image tile = img.copyCrop(page, x: left, y: top, width: size, height: size);

  // 2. The tile with transparent rounded corners (so no light page shows around it)
  final img.Image big = img.copyResize(tile, width: 1024, height: 1024, interpolation: img.Interpolation.cubic);
  final img.Image icon = roundedCopy(big, inset: 6, radius: 186, feather: 2);
  save('assets/icon/app_icon.png', icon);
  save('assets/images/logo.png', img.copyResize(icon, width: 384, height: 384, interpolation: img.Interpolation.average));
  save('android/app/src/main/res/drawable-xxhdpi/launch_logo.png',
      img.copyResize(icon, width: 360, height: 360, interpolation: img.Interpolation.average));

  // 3. Adaptive icon. Android cuts its own shape out of a 108 x 108 picture and only
  //    the middle 66 x 66 is always visible. The tile is drawn at 72 % so the whole
  //    drawing (lotus, face, plus sign, heart) is inside that middle part.
  const int canvas = 1024;
  const double scale = 0.72;
  final int drawn = (canvas * scale).round();
  final int offset = (canvas - drawn) ~/ 2;

  // Back layer: the tile's own colours near its four corners, continued over the canvas
  List<double> colourAt(double fx, double fy) {
    double r = 0, g = 0, b = 0;
    int n = 0;
    for (int y = (fy * size).round() - 8; y < (fy * size).round() + 8; y++) {
      for (int x = (fx * size).round() - 8; x < (fx * size).round() + 8; x++) {
        final p = tile.getPixel(x, y);
        r += p.r;
        g += p.g;
        b += p.b;
        n++;
      }
    }
    return [r / n, g / n, b / n];
  }

  const double a = 0.10, z = 0.90; // where the corner colours are measured (inside the tile)
  final c00 = colourAt(a, a), c10 = colourAt(z, a), c01 = colourAt(a, z), c11 = colourAt(z, z);
  final img.Image background = img.Image(width: canvas, height: canvas, numChannels: 4);
  for (int y = 0; y < canvas; y++) {
    for (int x = 0; x < canvas; x++) {
      // position of this pixel measured in tile coordinates, then between the corners
      final double u = (((x - offset) / drawn) - a) / (z - a);
      final double v = (((y - offset) / drawn) - a) / (z - a);
      final rgb = [
        for (int i = 0; i < 3; i++)
          (c00[i] * (1 - u) * (1 - v) + c10[i] * u * (1 - v) + c01[i] * (1 - u) * v + c11[i] * u * v)
              .round()
              .clamp(0, 255),
      ];
      background.setPixelRgba(x, y, rgb[0], rgb[1], rgb[2], 255);
    }
  }
  save('assets/icon/app_icon_background.png', background);

  // Front layer: the tile, with soft edges so it melts into the back layer
  final img.Image small = roundedCopy(
    img.copyResize(tile, width: drawn, height: drawn, interpolation: img.Interpolation.average),
    inset: (drawn * 0.012).round(),
    radius: (drawn * 0.20).round(),
    feather: drawn * 0.07,
  );
  final img.Image foreground = img.Image(width: canvas, height: canvas, numChannels: 4);
  for (int y = 0; y < drawn; y++) {
    for (int x = 0; x < drawn; x++) {
      final p = small.getPixel(x, y);
      foreground.setPixelRgba(x + offset, y + offset, p.r, p.g, p.b, p.a);
    }
  }
  save('assets/icon/app_icon_foreground.png', foreground);

  // 4. A preview of what a round and a "squircle" phone will show (not used by the app)
  if (Platform.environment['ICON_PREVIEW'] != null) {
    final img.Image flat = img.Image(width: canvas, height: canvas, numChannels: 4);
    for (int y = 0; y < canvas; y++) {
      for (int x = 0; x < canvas; x++) {
        final b = background.getPixel(x, y), f = foreground.getPixel(x, y);
        final double k = f.a / 255;
        final bool inCircle = sqrt(pow(x - canvas / 2, 2) + pow(y - canvas / 2, 2)) < canvas * 72 / 108 / 2;
        final double shade = inCircle ? 1 : 0.45; // outside the round mask is shown darker
        flat.setPixelRgba(x, y, ((f.r * k + b.r * (1 - k)) * shade).round(), ((f.g * k + b.g * (1 - k)) * shade).round(),
            ((f.b * k + b.b * (1 - k)) * shade).round(), 255);
      }
    }
    save(Platform.environment['ICON_PREVIEW']!, img.copyResize(flat, width: 512, height: 512));
  }
}

/// Copy of [source] where everything outside a rounded square is transparent.
/// [feather] = how many pixels the edge takes to fade out.
img.Image roundedCopy(img.Image source, {required int inset, required int radius, required double feather}) {
  final img.Image out = img.Image(width: source.width, height: source.height, numChannels: 4);
  final double half = source.width / 2 - inset;
  for (int y = 0; y < source.height; y++) {
    for (int x = 0; x < source.width; x++) {
      // distance from this pixel to the edge of the rounded square (negative = inside)
      final double qx = (x + 0.5 - source.width / 2).abs() - (half - radius);
      final double qy = (y + 0.5 - source.height / 2).abs() - (half - radius);
      final double outside = sqrt(pow(max(qx, 0), 2) + pow(max(qy, 0), 2));
      final double distance = outside + min(max(qx, qy), 0) - radius;
      final double alpha = (-distance / feather).clamp(0.0, 1.0);
      final p = source.getPixel(x, y);
      out.setPixelRgba(x, y, p.r, p.g, p.b, (alpha * 255).round());
    }
  }
  return out;
}

void save(String path, img.Image image) {
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(image));
  stdout.writeln('wrote $path (${image.width} x ${image.height})');
}
