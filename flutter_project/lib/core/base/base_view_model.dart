import 'package:flutter/foundation.dart';

/// **Advanced:** Base class for screen ViewModels when not using Riverpod. Handles disposal and optional cleanup.
/// Prefer Riverpod notifiers for new features; extend this only for legacy or non-Riverpod screens.
abstract class BaseViewModel extends ChangeNotifier {
  bool _disposed = false;

  /// True after [dispose] has been called.
  bool get isDisposed => _disposed;

  @override
  void dispose() {
    if (!_disposed) {
      _disposed = true;
      onDispose();
      super.dispose();
    }
  }

  /// Override to cancel subscriptions, timers, or other cleanup.
  void onDispose() {}
}
