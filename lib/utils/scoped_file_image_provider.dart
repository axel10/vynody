import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:scoped_file_access/scoped_file_access.dart';

/// Loads image bytes through [ScopedFileAccess.readBytes] so external sandboxed
/// files and Android SAF `content://` URIs render without raw `dart:io` bypasses.
@immutable
class ScopedFileImageProvider extends ImageProvider<ScopedFileImageProvider> {
  const ScopedFileImageProvider(this.path, {this.scale = 1.0});

  final String path;
  final double scale;

  @override
  Future<ScopedFileImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<ScopedFileImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    ScopedFileImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(key, decode),
      scale: key.scale,
      debugLabel: key.path,
      informationCollector: () => <DiagnosticsNode>[
        DiagnosticsProperty<ImageProvider>('Image provider', this),
        DiagnosticsProperty<String>('Path', key.path),
      ],
    );
  }

  Future<ui.Codec> _loadAsync(
    ScopedFileImageProvider key,
    ImageDecoderCallback decode,
  ) async {
    final bytes = await ScopedFileAccess.readBytes(key.path);
    if (bytes.isEmpty) {
      throw StateError('Unable to load image bytes from ${key.path}');
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) return false;
    return other is ScopedFileImageProvider &&
        other.path == path &&
        other.scale == scale;
  }

  @override
  int get hashCode => Object.hash(path, scale);

  @override
  String toString() =>
      '${objectRuntimeType(this, 'ScopedFileImageProvider')}("$path", scale: $scale)';
}
