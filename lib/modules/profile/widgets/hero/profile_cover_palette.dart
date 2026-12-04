import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart';
import 'package:material_color_utilities/material_color_utilities.dart';

/// Picks a UI accent colour out of a profile cover image.
///
/// The image is sampled at a low resolution, quantized with Material's Celebi
/// quantizer and ranked with the Material score algorithm, so washed-out
/// backgrounds lose against the colours that actually give the picture its
/// identity. The result is re-toned so white text and icons stay readable on
/// top of it.
abstract final class ProfileCoverPalette {
  /// Returns `null` when the cover is missing, unreachable or unreadable.
  static Future<Color?> fromUrl(String url) async {
    if (url.trim().isEmpty) return null;

    ui.Image? image;
    try {
      image = await _load(CachedNetworkImageProvider(url));
      if (image == null) return null;
      final source = await _dominantColor(image);
      return source == null ? null : _asSurfaceTone(source);
    } catch (_) {
      // A dead / offline cover must never break the header.
      return null;
    } finally {
      image?.dispose();
    }
  }

  /// Resolves [provider] once and returns a clone of the decoded frame so the
  /// image cache stays free to dispose its own handle.
  static Future<ui.Image?> _load(ImageProvider provider) {
    final completer = Completer<ui.Image?>();
    final stream = provider.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;

    listener = ImageStreamListener(
      (info, _) {
        final image = info.image.clone();
        info.dispose();
        if (!completer.isCompleted) {
          completer.complete(image);
        } else {
          image.dispose();
        }
        stream.removeListener(listener);
      },
      onError: (_, __) {
        if (!completer.isCompleted) completer.complete(null);
        stream.removeListener(listener);
      },
    );

    stream.addListener(listener);

    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        stream.removeListener(listener);
        return null;
      },
    );
  }

  static Future<Color?> _dominantColor(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return null;

    final samples = _sample(data, image.width, image.height);
    if (samples.isEmpty) return null;

    final quantized = await QuantizerCelebi().quantize(samples, 24);
    final ranked = Score.score(
      quantized.colorToCount,
      fallbackColorARGB: _average(samples),
    );
    return ranked.isEmpty ? null : Color(ranked.first);
  }

  /// Reads the RGBA buffer with a stride so even huge covers stay cheap.
  ///
  /// Near-black and near-white pixels are skipped: they carry no hue and would
  /// otherwise dominate flat covers (dark gaming art, white studio shots…).
  static List<int> _sample(ByteData data, int width, int height) {
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final total = width * height;
    if (total <= 0) return const [];

    // ~4k samples are enough for a stable palette.
    final step = math.max(1, total ~/ 4096);
    final all = <int>[];
    final coloured = <int>[];

    for (var i = 0; i < total; i += step) {
      final offset = i * 4;
      if (bytes[offset + 3] < 200) continue;

      final r = bytes[offset];
      final g = bytes[offset + 1];
      final b = bytes[offset + 2];
      final argb = 0xFF000000 | (r << 16) | (g << 8) | b;
      all.add(argb);

      final maxChannel = math.max(r, math.max(g, b));
      final minChannel = math.min(r, math.min(g, b));
      if (maxChannel >= 24 && minChannel <= 236) coloured.add(argb);
    }

    return coloured.isNotEmpty ? coloured : all;
  }

  static int _average(List<int> pixels) {
    var r = 0;
    var g = 0;
    var b = 0;
    for (final argb in pixels) {
      r += (argb >> 16) & 0xFF;
      g += (argb >> 8) & 0xFF;
      b += argb & 0xFF;
    }
    final count = pixels.length;
    return 0xFF000000 |
        ((r ~/ count) << 16) |
        ((g ~/ count) << 8) |
        (b ~/ count);
  }

  /// Keeps the cover's hue but forces it into a dark, saturated tone so the
  /// white identity text, XP bar and counters stay readable on top of it.
  static Color _asSurfaceTone(Color source) {
    final hct = Hct.fromInt(source.toARGB32());
    final tone = hct.tone.clamp(26.0, 44.0).toDouble();
    final chroma = hct.chroma.clamp(14.0, 90.0).toDouble();
    return Color(Hct.from(hct.hue, chroma, tone).toInt());
  }
}
