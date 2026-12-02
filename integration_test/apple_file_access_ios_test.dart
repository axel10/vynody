import 'dart:io';

import 'package:audio_core/audio_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('iOS real device AppleFileAccess channel & sandbox behavior', (
    tester,
  ) async {
    expect(Platform.isIOS, isTrue);

    // 1. Verify AppleOpenedFiles channel is registered on audio_core.apple_file_access
    final pending = await AppleOpenedFiles.attach();
    expect(pending, isA<List<String>>());

    // 2. Verify app sandbox Documents directory behavior
    final docDir = await getApplicationDocumentsDirectory();
    final sandboxFile = File(p.join(docDir.path, '_ios_access_probe.txt'));
    await sandboxFile.writeAsString('probe');
    addTearDown(() async {
      if (await sandboxFile.exists()) {
        await sandboxFile.delete();
      }
    });

    final hasSandboxPersistent = await AppleFileAccess.hasPersistent(
      docDir.path,
    );
    expect(
      hasSandboxPersistent,
      isTrue,
      reason: 'Sandbox Documents should always be reported as accessible',
    );

    final sandboxLease = await AppleFileAccess.hold(
      path: docDir.path,
      holder: AppleFileAccessHolder.scanner,
    );
    expect(sandboxLease.granted, isTrue);

    final content = await AppleFileAccess.withRead(
      sandboxFile.path,
      () => sandboxFile.readAsString(),
    );
    expect(content, 'probe');

    await sandboxLease.release();

    // 3. Verify unauthorized external container path behavior
    const unauthorizedPath =
        '/var/mobile/Containers/Data/Application/00000000-0000-0000-0000-000000000000/Documents/nonexistent.mp3';
    expect(await AppleFileAccess.hasPersistent(unauthorizedPath), isFalse);
    expect(await AppleFileAccess.registerPersistent(unauthorizedPath), isFalse);
    expect(await AppleFileAccess.resolveBookmarkPath(unauthorizedPath), isNull);

    final deniedLease = await AppleFileAccess.hold(
      path: unauthorizedPath,
      holder: AppleFileAccessHolder.scanner,
    );
    expect(
      deniedLease.granted,
      isFalse,
      reason: 'Unauthorized external path must report granted=false on real iOS',
    );
    await deniedLease.release();
  });
}
