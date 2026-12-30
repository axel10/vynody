import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart' show Dio, ResponseBody, ResponseType;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:vynody/player/update/app_update_service.dart';
import 'package:vynody/player/update/windows_release.dart';
import 'package:vynody/player/update/windows_update_handoff.dart';
import 'package:vynody/utils/app_log.dart';
import 'package:vynody/utils/network_client.dart';

const _archiveName = 'update.zip';
const _installerName = 'setup.exe';
const _jobPrefix = 'vynody-update-';

class WindowsUpdateService {
  WindowsUpdateService({
    Dio? dio,
    File? helper,
    Future<Directory> Function()? cache,
  }) : _dio = dio ?? NetworkClient.instance.dio,
       _helper =
           helper ??
           File(
             p.join(p.dirname(Platform.resolvedExecutable), updaterFileName),
           ),
       _cache = cache ?? getApplicationCacheDirectory;

  final Dio _dio;
  final File _helper;
  final Future<Directory> Function() _cache;
  Future<bool>? _cleaning;
  static const _timeout = Duration(seconds: 20);

  Future<WindowsRelease> describe(
    AppUpdateInfo update,
    CancelToken cancel,
  ) async {
    final response = await _dio.getUri<String>(
      WindowsRelease.apiUri(update),
      cancelToken: cancel,
      options: Options(
        followRedirects: false,
        responseType: ResponseType.plain,
        connectTimeout: _timeout,
        receiveTimeout: _timeout,
      ),
    );
    WindowsInstallKind? kind;
    if (await _helper.exists()) {
      final probe = await Process.run(_helper.path, [
        '--detect',
      ]).timeout(_timeout);
      if (probe.exitCode == 0) {
        kind = WindowsInstallKind.values
            .asNameMap()[probe.stdout.toString().trim()];
      }
    }
    return WindowsRelease.parse(response.data!, update, kind);
  }

  // Only the official release endpoint and GitHub's asset CDN may serve bytes.
  Future<ResponseBody> _open(Uri uri, CancelToken cancel) async {
    for (var i = 0; i < 4; ++i) {
      final response = await _dio.getUri<ResponseBody>(
        uri,
        cancelToken: cancel,
        options: Options(
          headers: const {'Accept': 'application/octet-stream'},
          responseType: ResponseType.stream,
          followRedirects: false,
          validateStatus: (code) =>
              const {200, 301, 302, 303, 307, 308}.contains(code),
          connectTimeout: _timeout,
          receiveTimeout: _timeout,
        ),
      );
      final body = response.data!;
      if (response.statusCode == 200) return body;
      await body.stream.drain<void>();
      final location = response.headers.value(HttpHeaders.locationHeader);
      if (location == null) break;
      uri = uri.resolve(location);
      if (uri.scheme != 'https' ||
          uri.port != 443 ||
          uri.userInfo.isNotEmpty ||
          !const {
            'release-assets.githubusercontent.com',
            'objects.githubusercontent.com',
          }.contains(uri.host)) {
        break;
      }
    }
    throw const FormatException('Unexpected release redirect');
  }

  Future<Directory> download(
    WindowsUpdateAsset asset,
    CancelToken cancel,
    void Function(double) progress,
  ) async {
    await _cleaning;
    final cache = await _cache();
    await cache.create(recursive: true);
    final job = await cache.createTemp(_jobPrefix);
    try {
      final name = asset.kind == WindowsInstallKind.setup
          ? _installerName
          : _archiveName;
      final file = File(p.join(job.path, name));
      final response = await _open(asset.url, cancel);
      var received = 0;
      final sink = await file.open(mode: FileMode.write);
      try {
        await for (final chunk in response.stream.timeout(_timeout)) {
          if (cancel.isCancelled) throw cancel.cancelError!;
          received += chunk.length;
          if (received > asset.size) {
            throw const FormatException('Oversized update');
          }
          await sink.writeFrom(chunk);
          progress(received / asset.size);
        }
      } finally {
        await sink.close();
      }
      if (received != asset.size || await _hash(file) != asset.sha256) {
        throw const FormatException('Update integrity check failed');
      }
      if (cancel.isCancelled) throw cancel.cancelError!;
      return job;
    } catch (_) {
      await discard(job);
      rethrow;
    }
  }

  static Future<String> _hash(File file) => Isolate.run(
    () async => (await sha256.bind(file.openRead()).single).toString(),
  );

  Future<void> handOff(
    Directory job,
    WindowsUpdateAsset asset, {
    required bool restart,
  }) => startWindowsUpdater(
    helper: _helper,
    job: job,
    kind: asset.kind.name,
    digest: asset.sha256,
    restart: restart,
  );

  // The temporary helper is locked until the child exits. Only remove our
  // known files, leaving anything else in the cache untouched.
  static Future<void> discard(Directory job) async {
    try {
      if (!p.basename(job.path).startsWith(_jobPrefix)) return;
      for (final name in [
        updaterFileName,
        _archiveName,
        _installerName,
        pendingFileName,
      ]) {
        final file = File(p.join(job.path, name));
        if (await file.exists()) await file.delete();
      }
      if (await job.exists()) await job.delete();
    } on FileSystemException catch (error) {
      AppLog.log('[update] Could not remove temporary update: $error');
    }
  }

  /// An unacknowledged installation means the helper failed after app exit.
  Future<bool> cleanUpPreviousJobs() => _cleaning ??= _cleanUp();

  Future<bool> _cleanUp() async {
    var failed = false;
    try {
      final cache = await _cache();
      if (!await cache.exists()) return false;
      await for (final entry in cache.list(followLinks: false)) {
        if (entry is Directory &&
            p.basename(entry.path).startsWith(_jobPrefix)) {
          if (await File(p.join(entry.path, pendingFileName)).exists()) {
            failed = true;
          }
          await discard(entry);
        }
      }
    } catch (error) {
      AppLog.log('[update] Cache cleanup failed: $error');
    }
    return failed;
  }
}
