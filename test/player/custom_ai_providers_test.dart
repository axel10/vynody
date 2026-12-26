import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/ai/custom_ai_protocol.dart';
import 'package:vynody/player/ai/custom_ai_provider_profile.dart';
import 'package:vynody/player/backup/backup_settings_policy.dart';
import 'package:vynody/player/lyrics/lyrics_ai_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CustomAiProviderProfile.displayName', () {
    test('prefers explicit trimmed name', () {
      const profile = CustomAiProviderProfile(
        id: 'p1',
        name: '  My Relay  ',
        baseUrl: 'https://relay.example.com/v1',
        apiKey: 'sk-123',
      );
      expect(profile.displayName(fallback: 'Custom'), 'My Relay');
    });

    test('falls back to domain host with scheme', () {
      const profile = CustomAiProviderProfile(
        id: 'p2',
        name: '   ',
        baseUrl: 'https://api.deepseek.com/v1',
        apiKey: 'sk-123',
      );
      expect(profile.displayName(fallback: 'Custom'), 'api.deepseek.com');
    });

    test('falls back to domain host without scheme', () {
      const profile = CustomAiProviderProfile(
        id: 'p3',
        name: '',
        baseUrl: 'proxy.myhost.org:8443/v1',
        apiKey: 'sk-123',
      );
      expect(profile.displayName(fallback: 'Custom'), 'proxy.myhost.org');
    });

    test('falls back to provided fallback when baseUrl is empty', () {
      const profile = CustomAiProviderProfile(
        id: 'p4',
        name: '',
        baseUrl: '',
        apiKey: 'sk-123',
      );
      expect(profile.displayName(fallback: 'FallbackName'), 'FallbackName');
    });
  });

  group('SettingsService multiple custom providers', () {
    test(
      'adds, updates, deletes custom channels and keeps API keys out of prefs JSON',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final secureStorage = AppSecureStorage(prefs);
        final settings = SettingsService(prefs, secureStorage: secureStorage);

        final first = settings.upsertCustomProvider(
          const CustomAiProviderProfile(
            id: '',
            name: 'Channel A',
            baseUrl: 'https://a.example.com/v1',
            apiKey: 'key-a',
            protocolOverride: CustomAiProtocolOverride.openAiCompatible,
          ),
        );
        final second = settings.upsertCustomProvider(
          const CustomAiProviderProfile(
            id: '',
            name: '',
            baseUrl: 'https://b.example.com/v1',
            apiKey: 'key-b',
            protocolOverride: CustomAiProtocolOverride.googleAiStudio,
          ),
        );

        expect(settings.customProviders.length, 2);
        expect(settings.configuredCustomProviders.length, 2);
        expect(first.id, isNot(equals(second.id)));

        // Metadata JSON in SharedPreferences must NOT contain API keys.
        final rawJson = prefs.getString(SettingsService.customProvidersStorageKey);
        expect(rawJson, isNotNull);
        expect(rawJson, isNot(contains('key-a')));
        expect(rawJson, isNot(contains('key-b')));

        final decoded = jsonDecode(rawJson!) as List;
        expect(decoded.length, 2);
        for (final entry in decoded) {
          expect((entry as Map).containsKey('apiKey'), isFalse);
        }

        // API keys must be stored in AppSecureStorage per channel ID.
        await Future<void>.delayed(Duration.zero);
        expect(
          secureStorage.readSync(
            key: CustomAiProviderProfile.apiKeyStorageKeyFor(first.id),
          ),
          'key-a',
        );
        expect(
          secureStorage.readSync(
            key: CustomAiProviderProfile.apiKeyStorageKeyFor(second.id),
          ),
          'key-b',
        );

        // Assign distinct custom channels to generation and translation slots.
        settings.generationPrimaryModel = LyricsAiModelSelection(
          provider: LyricsAiProvider.custom,
          modelId: 'model-a',
          customProviderId: first.id,
        );
        settings.translationPrimaryModel = LyricsAiModelSelection(
          provider: LyricsAiProvider.custom,
          modelId: 'model-b',
          customProviderId: second.id,
        );

        expect(
          SettingsService.lyricsModelSelectionLabel(
            settings.generationPrimaryModel,
          ),
          startsWith('Channel A · '),
        );
        expect(
          SettingsService.lyricsModelSelectionLabel(
            settings.translationPrimaryModel,
          ),
          startsWith('b.example.com · '),
        );

        expect(
          settings.apiKeyForSelection(settings.generationPrimaryModel),
          'key-a',
        );
        expect(
          settings.apiKeyForSelection(settings.translationPrimaryModel),
          'key-b',
        );

        // Update Channel A.
        settings.upsertCustomProvider(first.copyWith(name: 'Channel A2'));
        expect(settings.customProviderById(first.id)?.name, 'Channel A2');

        // Delete Channel A -> clears generation slot referencing A, keeps translation slot referencing B.
        settings.removeCustomProvider(first.id);
        expect(settings.customProviders.length, 1);
        expect(settings.customProviderById(first.id), isNull);
        expect(settings.generationPrimaryModel.modelId, isEmpty);
        expect(
          settings.translationPrimaryModel,
          LyricsAiModelSelection(
            provider: LyricsAiProvider.custom,
            modelId: 'model-b',
            customProviderId: second.id,
          ),
        );
      },
    );

    test('migrates legacy single custom provider and binds model slots', () async {
      SharedPreferences.setMockInitialValues({
        SettingsService.customProviderBaseUrlStorageKey:
            'https://legacy.example.com/v1',
        SettingsService.customProviderNameStorageKey: 'Legacy Relay',
        SettingsService.customProviderProtocolStorageKey: 'openai',
        'lyrics_generation_primary_provider': 'custom',
        'lyrics_generation_primary_model_id': 'legacy-model',
      });
      final prefs = await SharedPreferences.getInstance();
      final secureStorage = AppSecureStorage(prefs);
      await secureStorage.write(
        key: SettingsService.customProviderApiKeyStorageKey,
        value: 'legacy-key',
      );

      final settings = SettingsService(
        prefs,
        secureStorage: secureStorage,
        secureApiKeys: {
          SettingsService.customProviderApiKeyStorageKey: 'legacy-key',
        },
      );

      expect(settings.customProviders.length, 1);
      final migrated = settings.customProviders.first;
      expect(migrated.id, CustomAiProviderProfile.legacyId);
      expect(migrated.name, 'Legacy Relay');
      expect(migrated.baseUrl, 'https://legacy.example.com/v1');
      expect(migrated.apiKey, 'legacy-key');
      expect(
        migrated.protocolOverride,
        CustomAiProtocolOverride.openAiCompatible,
      );
      expect(
        settings.generationPrimaryModel.customProviderId,
        CustomAiProviderProfile.legacyId,
      );
      expect(
        settings.generationPrimaryModel.modelId,
        'legacy-model',
      );
      expect(
        settings.apiKeyForSelection(settings.generationPrimaryModel),
        'legacy-key',
      );
    });
  });

  group('LyricsAiRuntimeConfig routing', () {
    test('resolves exact custom provider and API key per selection', () {
      const p1 = CustomAiProviderProfile(
        id: 'id-1',
        name: 'One',
        baseUrl: 'https://one.example.com/v1',
        apiKey: 'secret-1',
      );
      const p2 = CustomAiProviderProfile(
        id: 'id-2',
        name: 'Two',
        baseUrl: 'https://two.example.com/v1',
        apiKey: 'secret-2',
      );

      const sel1 = LyricsAiModelSelection(
        provider: LyricsAiProvider.custom,
        modelId: 'm1',
        customProviderId: 'id-1',
      );
      const sel2 = LyricsAiModelSelection(
        provider: LyricsAiProvider.custom,
        modelId: 'm2',
        customProviderId: 'id-2',
      );

      const config = LyricsAiRuntimeConfig(
        generationPrimaryModel: sel1,
        generationFallbackModel: sel2,
        translationPrimaryModel: sel2,
        translationFallbackModel: LyricsAiModelSelection(
          provider: LyricsAiProvider.googleAiStudio,
          modelId: '',
        ),
        geminiApiKey: '',
        openRouterApiKey: '',
        doubaoApiKey: '',
        deepseekApiKey: '',
        customProviders: [p1, p2],
      );

      expect(config.resolveCustomProvider('id-1'), p1);
      expect(config.resolveCustomProvider('id-2'), p2);
      expect(config.apiKeyForSelection(sel1), 'secret-1');
      expect(config.apiKeyForSelection(sel2), 'secret-2');
    });
  });

  group('BackupSettingsPolicy', () {
    test('excludes dynamic per-channel custom provider API keys', () {
      expect(
        BackupSettingsPolicy.isExcluded('custom_provider_api_key_abc123'),
        isTrue,
      );
      expect(
        BackupSettingsPolicy.isExcluded('custom_provider_api_key'),
        isTrue,
      );
    });
  });
}
