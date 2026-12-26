import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktoast/oktoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/dialogs/add_edit_remote_server_dialog.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/remote_server_riverpod.dart';

class _RecordingRemoteServersNotifier extends RemoteServersNotifier {
  _RecordingRemoteServersNotifier({
    this.initialServers = const [],
    this.passwords = const {},
  });

  final List<RemoteServer> initialServers;
  final Map<String, String> passwords;

  final List<({RemoteServer server, String password})> added = [];
  final List<({RemoteServer server, String? newPassword})> updated = [];
  final List<({RemoteServer server, String password})> tested = [];

  ConnectionTestResult nextTestResult =
      const ConnectionTestResult.success(message: 'Connected OK');
  RemoteServerType? nextMismatchOnSave;

  @override
  Future<List<RemoteServer>> build() async => List.of(initialServers);

  @override
  Future<void> addServer(RemoteServer server, String password) async {
    added.add((server: server, password: password));
    final current = state.asData?.value ?? [];
    state = AsyncData([...current, server]);
  }

  @override
  Future<void> updateServer(RemoteServer server, {String? newPassword}) async {
    updated.add((server: server, newPassword: newPassword));
    final current = state.asData?.value ?? [];
    state = AsyncData(
      current.map((s) => s.id == server.id ? server : s).toList(),
    );
  }

  @override
  Future<String?> getPassword(String serverId) async => passwords[serverId];

  @override
  Future<ConnectionTestResult> testConnection(
    RemoteServer server,
    String password,
  ) async {
    tested.add((server: server, password: password));
    return nextTestResult;
  }

  @override
  Future<RemoteServerType?> detectMismatchedServerType(
    RemoteServer server,
  ) async {
    return nextMismatchOnSave;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<bool?> openDialog(
    WidgetTester tester, {
    required _RecordingRemoteServersNotifier notifier,
    RemoteServer? editingServer,
  }) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    bool? poppedResult;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isProUnlockedProvider.overrideWithValue(true),
          remoteServersProvider.overrideWith(() => notifier),
        ],
        child: OKToast(
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    poppedResult = await AddEditRemoteServerDialog.show(
                      context,
                      server: editingServer,
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return poppedResult;
  }

  Finder fieldByLabel(String label) => find.ancestor(
        of: find.text(label),
        matching: find.byType(TextFormField),
      );

  testWidgets('URL auto-detection switches server type for SMB, Jellyfin, Emby, WebDAV, and Subsonic',
      (tester) async {
    final notifier = _RecordingRemoteServersNotifier();
    await openDialog(tester, notifier: notifier);

    final urlField = fieldByLabel('Server URL');
    expect(urlField, findsOneWidget);

    await tester.enterText(urlField, 'smb://192.168.1.2');
    await tester.pumpAndSettle();
    expect(find.text(RemoteServerType.smb.displayName), findsWidgets);

    await tester.enterText(urlField, 'http://host:8096');
    await tester.pumpAndSettle();
    expect(find.text(RemoteServerType.jellyfin.displayName), findsWidgets);

    await tester.enterText(urlField, 'http://host:8097/emby');
    await tester.pumpAndSettle();
    expect(find.text(RemoteServerType.emby.displayName), findsWidgets);

    await tester.enterText(urlField, 'http://host:5244/dav');
    await tester.pumpAndSettle();
    expect(find.text(RemoteServerType.webdav.displayName), findsWidgets);

    await tester.enterText(urlField, 'http://host:4533');
    await tester.pumpAndSettle();
    expect(find.text(RemoteServerType.subsonic.displayName), findsWidgets);
  });

  testWidgets('submitting empty URL fails validation and does not call addServer', (tester) async {
    final notifier = _RecordingRemoteServersNotifier();
    await openDialog(tester, notifier: notifier);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(notifier.added, isEmpty);
  });

  testWidgets('valid add with empty name auto-generates unique default name and saves',
      (tester) async {
    final existing = RemoteServer(
      id: 'srv_existing',
      name: 'Navidrome',
      type: RemoteServerType.subsonic,
      url: 'https://demo.navidrome.org',
      username: 'demo',
      createdAt: DateTime(2026, 1, 1),
    );
    final notifier = _RecordingRemoteServersNotifier(initialServers: [existing]);
    await openDialog(tester, notifier: notifier);

    await tester.enterText(fieldByLabel('Server URL'), 'http://192.168.1.10:4533');
    await tester.enterText(fieldByLabel('Username'), 'alice');
    await tester.enterText(fieldByLabel('Password / Token'), 'secret');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(notifier.added.length, 1);
    expect(notifier.added.single.server.name, 'Navidrome (2)');
    expect(notifier.added.single.server.url, 'http://192.168.1.10:4533');
    expect(notifier.added.single.password, 'secret');
    expect(find.byType(AddEditRemoteServerDialog), findsNothing);
  });

  testWidgets('test connection shows feedback and auto-fills detectedCustomPath for WebDAV',
      (tester) async {
    final notifier = _RecordingRemoteServersNotifier()
      ..nextTestResult = const ConnectionTestResult.success(
        message: 'WebDAV OK',
        detectedCustomPath: '/dav',
      );
    await openDialog(tester, notifier: notifier);

    await tester.enterText(fieldByLabel('Server URL'), 'http://192.168.50.243:5244/dav');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Test Connection'));
    await tester.pumpAndSettle();

    expect(notifier.tested.length, 1);
    expect(find.textContaining('Connected successfully'), findsOneWidget);
    final customPathField = tester.widget<TextFormField>(fieldByLabel('Custom Path (Optional)'));
    expect(customPathField.controller?.text, '/dav');
  });

  testWidgets('Jellyfin/Emby mismatch blocks save until user switches server type',
      (tester) async {
    final notifier = _RecordingRemoteServersNotifier()
      ..nextMismatchOnSave = RemoteServerType.emby;
    await openDialog(tester, notifier: notifier);

    await tester.enterText(fieldByLabel('Server URL'), 'http://192.168.50.243:8096');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(notifier.added, isEmpty);
    final switchButton = find.widgetWithText(
      OutlinedButton,
      'Switch to ${RemoteServerType.emby.displayName}',
    );
    expect(switchButton, findsOneWidget);

    await tester.tap(switchButton);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(notifier.added.length, 1);
    expect(notifier.added.single.server.type, RemoteServerType.emby);
  });

  testWidgets('edit mode pre-fills fields and password and calls updateServer preserving id',
      (tester) async {
    final server = RemoteServer(
      id: 'srv_edit_1',
      name: 'My Jellyfin',
      type: RemoteServerType.jellyfin,
      url: 'http://192.168.50.243:8096',
      username: 'admin',
      createdAt: DateTime(2026, 1, 1),
    );
    final notifier = _RecordingRemoteServersNotifier(
      initialServers: [server],
      passwords: {'srv_edit_1': 'existing_pw'},
    );
    await openDialog(tester, notifier: notifier, editingServer: server);

    expect(
      tester.widget<TextFormField>(fieldByLabel('Server Name')).controller?.text,
      'My Jellyfin',
    );
    expect(
      tester.widget<TextFormField>(fieldByLabel('Password / Token')).controller?.text,
      'existing_pw',
    );

    await tester.enterText(fieldByLabel('Server Name'), 'Updated Jellyfin');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(notifier.updated.length, 1);
    expect(notifier.updated.single.server.id, 'srv_edit_1');
    expect(notifier.updated.single.server.name, 'Updated Jellyfin');
    expect(notifier.updated.single.newPassword, 'existing_pw');
  });
}
