import 'package:flutter_starter/core/session/session_end_reason.dart';
import 'package:flutter_starter/core/session/session_manager.dart';
import 'package:flutter_starter/core/session/session_tokens.dart';
import 'package:flutter_starter/core/storage/cache_store.dart';
import 'package:flutter_starter/core/storage/preferences_store.dart';
import 'package:flutter_starter/core/storage/secure_store.dart';
import 'package:flutter_starter/core/storage/storage_keys.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSecureStore extends Mock implements SecureStore {}

class MockCacheStore extends Mock implements CacheStore {}

class MockPreferencesStore extends Mock implements PreferencesStore {}

void main() {
  late MockSecureStore secureStore;
  late MockCacheStore cacheStore;
  late MockPreferencesStore preferences;
  late SessionManager session;

  const tokens = SessionTokens(accessToken: 'access', refreshToken: 'refresh');

  setUp(() {
    secureStore = MockSecureStore();
    cacheStore = MockCacheStore();
    preferences = MockPreferencesStore();
    session = SessionManager(
      secureStore: secureStore,
      cacheStore: cacheStore,
      preferences: preferences,
    );
    when(() => secureStore.write(any(), any())).thenAnswer((_) async {});
    when(() => secureStore.delete(any())).thenAnswer((_) async {});
    when(() => secureStore.read(any())).thenAnswer((_) async => null);
    when(() => cacheStore.clear()).thenAnswer((_) async {});
    when(() => preferences.write(any(), any())).thenAnswer((_) async {});
    when(() => preferences.delete(any())).thenAnswer((_) async {});
    when(() => preferences.read(StorageKeys.installMarker)).thenReturn('1');
    when(() => preferences.read(StorageKeys.wipePending)).thenReturn(null);
  });

  group('restore', () {
    test('reads the saved tokens', () async {
      when(
        () => secureStore.read(StorageKeys.accessToken),
      ).thenAnswer((_) async => 'access');
      when(
        () => secureStore.read(StorageKeys.refreshToken),
      ).thenAnswer((_) async => 'refresh');

      await session.restore();

      expect(session.isAuthenticated, isTrue);
      expect(session.refreshToken, 'refresh');
    });

    test('a fresh install starts signed out and wipes leftovers', () async {
      when(() => preferences.read(StorageKeys.installMarker)).thenReturn(null);

      await session.restore();

      expect(session.isAuthenticated, isFalse);
      verify(() => secureStore.delete(StorageKeys.accessToken)).called(1);
      verify(() => secureStore.delete(StorageKeys.refreshToken)).called(1);
      verify(() => preferences.write(StorageKeys.installMarker, '1')).called(1);
      verifyNever(() => secureStore.read(StorageKeys.accessToken));
    });

    test('finishes a sign-out that could not complete', () async {
      when(() => preferences.read(StorageKeys.wipePending)).thenReturn('1');

      await session.restore();

      expect(session.isAuthenticated, isFalse);
      verify(() => cacheStore.clear()).called(1);
      verify(() => preferences.delete(StorageKeys.wipePending)).called(1);
    });

    test('starts signed out when the keystore fails', () async {
      when(() => secureStore.read(any())).thenThrow(Exception('keystore'));

      await session.restore();

      expect(session.isAuthenticated, isFalse);
    });
  });

  group('start and updateTokens', () {
    test('start saves both tokens and notifies the router', () async {
      var notifications = 0;
      session.addListener(() => notifications++);

      await session.start(tokens);

      expect(session.accessToken, 'access');
      expect(notifications, 1);
      expect(session.lastEndReason, isNull);
      verify(() => secureStore.write(StorageKeys.accessToken, 'access'));
      verify(() => secureStore.write(StorageKeys.refreshToken, 'refresh'));
    });

    test('updateTokens keeps the refresh token when none comes back', () async {
      await session.start(tokens);
      var notifications = 0;
      session.addListener(() => notifications++);

      await session.updateTokens(const SessionTokens(accessToken: 'renewed'));

      expect(session.accessToken, 'renewed');
      expect(session.refreshToken, 'refresh');
      expect(notifications, 0);
    });

    test('updateTokens is ignored once the session ended', () async {
      await session.updateTokens(tokens);

      expect(session.isAuthenticated, isFalse);
    });
  });

  group('end', () {
    test('forgets the tokens, keeps the reason and wipes everything', () async {
      await session.start(tokens);

      await session.end(reason: SessionEndReason.expired);

      expect(session.isAuthenticated, isFalse);
      expect(session.lastEndReason, SessionEndReason.expired);
      verify(() => secureStore.delete(StorageKeys.accessToken)).called(1);
      verify(() => secureStore.delete(StorageKeys.refreshToken)).called(1);
      verify(() => cacheStore.clear()).called(1);
      verify(() => preferences.delete(StorageKeys.wipePending)).called(1);
    });

    test('still clears the cache when the keystore fails, and leaves the '
        'wipe marked for the next start', () async {
      await session.start(tokens);
      when(() => secureStore.delete(any())).thenThrow(Exception('keystore'));

      await session.end();

      expect(session.isAuthenticated, isFalse);
      verify(() => cacheStore.clear()).called(1);
      verify(() => preferences.write(StorageKeys.wipePending, '1')).called(1);
      verifyNever(() => preferences.delete(StorageKeys.wipePending));
    });

    test('does nothing without a session', () async {
      await session.end();

      verifyNever(() => secureStore.delete(any()));
      verifyNever(() => cacheStore.clear());
    });
  });
}
