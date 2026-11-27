// AI-assisted change: Picks the assistant's answer source (Gemini through the API in live mode, the device otherwise) and exposes the chat view model.
import 'package:ezwitti/core/config/app_config.dart';
import 'package:ezwitti/di/locator.dart';
import 'package:ezwitti/repository/remote/network/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/assistant_repository.dart';
import '../vm/assistant_vm.dart';

final assistantRepositoryProvider = Provider<AssistantRepository>(
  (ref) => AppConfig.live
      ? RemoteAssistant(locator<ApiClient>())
      : const OnDeviceAssistant(),
);

final assistantProvider = NotifierProvider<AssistantVm, AssistantState>(
  AssistantVm.new,
);
