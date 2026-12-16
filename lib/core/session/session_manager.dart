import 'package:flutter/foundation.dart';
import 'package:flutter_starter/core/logging/app_logger.dart';
import 'package:flutter_starter/core/session/session_end_reason.dart';
import 'package:flutter_starter/core/session/session_tokens.dart';
import 'package:flutter_starter/core/storage/cache_store.dart';
import 'package:flutter_starter/core/storage/preferences_store.dart';
import 'package:flutter_starter/core/storage/secure_store.dart';
import 'package:flutter_starter/core/storage/storage_keys.dart';

/// Owns the signed-in state.
///
/// Tokens are read once at startup ([restore]) and kept in memory, so the
/// router guard and the HTTP layer can check them synchronously. Listeners
/// (the router) are notified when a session starts or ends, which is how the
/// app moves between sign-in and the rest without any feature navigating by
/// hand. Renewed tokens ([updateTokens]) change nothing visible.
class SessionManager extends ChangeNotifier {
  SessionManager({
    required this._secureStore,
    required this._cacheStore,
    required this._preferences,
  });

  final SecureStore _secureStore;
  final CacheStore _cacheStore;
  final PreferencesStore _preferences;

  String? _accessToken;
  String? _refreshToken;
  SessionEndReason? _lastEndReason;

  String? get accessToken => _accessToken;

  String? get refreshToken => _refreshToken;

  bool get isAuthenticated => _accessToken != null;

  /// Why the last session of this app run ended; null if none ended since
  /// the app started or the user last signed in.
  SessionEndReason? get lastEndReason => _lastEndReason;

  /// Loads the saved tokens. Called once by `configureDependencies`.
  ///
  /// Starts signed out, wiping leftovers, on a fresh install (iOS keeps
  /// Keychain items after the app is deleted) and when an earlier sign-out
  /// could not finish its cleanup.
  Future<void> restore() async {
    try {
      final isFreshInstall =
          _preferences.read(StorageKeys.installMarker) == null;
      final isWipePending = _preferences.read(StorageKeys.wipePending) != null;
      if (isFreshInstall || isWipePending) {
        await _wipe();
        await _preferences.write(StorageKeys.installMarker, '1');
        return;
      }
      _accessToken = await _secureStore.read(StorageKeys.accessToken);
      _refreshToken = await _secureStore.read(StorageKeys.refreshToken);
    } on Exception catch (error, stackTrace) {
      // A broken keystore must not block startup: the user signs in again.
      _accessToken = null;
      _refreshToken = null;
      AppLogger.error(
        'Could not restore the session',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> start(SessionTokens tokens) async {
    await _save(tokens);
    _accessToken = tokens.accessToken;
    _refreshToken = tokens.refreshToken;
    _lastEndReason = null;
    notifyListeners();
  }

  /// Keeps renewed tokens. The user stays where they are, so listeners are
  /// not notified. Ignored when the session ended in the meantime.
  Future<void> updateTokens(SessionTokens tokens) async {
    if (_accessToken == null) return;
    final renewed = SessionTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken ?? _refreshToken,
    );
    _accessToken = renewed.accessToken;
    _refreshToken = renewed.refreshToken;
    // Memory is the source of truth for this run; a failed write only means
    // signing in again after a restart.
    await _attempt('save renewed tokens', () => _save(renewed));
  }

  /// Ends the session: forgets the tokens at once (the router reacts on the
  /// next frame), then wipes them from the keystore and clears cached user
  /// data. Each wipe step runs even if another fails, and an unfinished
  /// wipe is completed at the next start.
  Future<void> end({
    SessionEndReason reason = SessionEndReason.signedOut,
  }) async {
    if (_accessToken == null) return;
    _accessToken = null;
    _refreshToken = null;
    _lastEndReason = reason;
    notifyListeners();
    await _wipe();
  }

  Future<void> _save(SessionTokens tokens) async {
    await _secureStore.write(StorageKeys.accessToken, tokens.accessToken);
    final refreshToken = tokens.refreshToken;
    if (refreshToken == null) {
      await _secureStore.delete(StorageKeys.refreshToken);
    } else {
      await _secureStore.write(StorageKeys.refreshToken, refreshToken);
    }
  }

  /// Deletes the stored tokens and cached user data. The marker written
  /// first lets [restore] finish the job if a step fails or the app dies.
  Future<void> _wipe() async {
    await _attempt(
      'mark the wipe',
      () => _preferences.write(StorageKeys.wipePending, '1'),
    );
    final accessDeleted = await _attempt(
      'delete the access token',
      () => _secureStore.delete(StorageKeys.accessToken),
    );
    final refreshDeleted = await _attempt(
      'delete the refresh token',
      () => _secureStore.delete(StorageKeys.refreshToken),
    );
    final cacheCleared = await _attempt('clear the cache', _cacheStore.clear);
    if (accessDeleted && refreshDeleted && cacheCleared) {
      await _attempt(
        'unmark the wipe',
        () => _preferences.delete(StorageKeys.wipePending),
      );
    }
  }

  static Future<bool> _attempt(
    String step,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      return true;
    } on Exception catch (error, stackTrace) {
      AppLogger.error(
        'Session: could not $step',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }
}
