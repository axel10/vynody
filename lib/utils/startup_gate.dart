import 'dart:async';

/// Coordinates heavy Windows startup work so it runs after the main window
/// has been shown rather than racing with `windowManager.waitUntilReadyToShow`.
class StartupGate {
  StartupGate._();

  static Completer<void>? _windowShownCompleter;

  static void expectWindowShow() {
    if (_windowShownCompleter != null) return;
    _windowShownCompleter = Completer<void>();
  }

  static void markWindowShown() {
    final completer = _windowShownCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  static Future<void> whenWindowShown({
    Duration timeout = const Duration(milliseconds: 1500),
    Duration settleDelay = const Duration(milliseconds: 50),
  }) async {
    final completer = _windowShownCompleter;
    if (completer == null) return;
    if (!completer.isCompleted) {
      await completer.future.timeout(timeout, onTimeout: () {});
    }
    if (settleDelay > Duration.zero) {
      await Future<void>.delayed(settleDelay);
    }
  }
}
