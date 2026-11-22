import 'package:ezwitti/l10n/language_vm/language_vm.dart';
import 'package:ezwitti/di/locator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Top-level provider for the app language ViewModel backed by GetIt.
/// The provider returns the singleton instance already registered in [locator].
final languageVmProvider = Provider<LanguageVm>(
  (ref) => locator.get<LanguageVm>(),
);
