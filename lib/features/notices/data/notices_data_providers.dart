import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/debug_switches.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/notices_repository.dart';
import 'mock/mock_notices_adapter.dart';
import 'notices_api.dart';
import 'notices_repository_impl.dart';
import 'read_flags_store.dart';

part 'notices_data_providers.g.dart';

@Riverpod(keepAlive: true)
MockNoticesAdapter mockNoticesAdapter(Ref ref) {
  final switches = ref.read(debugSwitchesProvider.notifier);
  return MockNoticesAdapter(
    loadSeed: () => rootBundle.loadString('assets/mock/notices.json'),
    isOnline: ref.watch(onlineCheckProvider),
    failures: MockFailurePolicy(
      consumeLoadFailure: switches.consumeLoadFailure,
      consumeSaveFailure: switches.consumeSaveFailure,
      serveEmpty: () => ref.read(debugSwitchesProvider).serveEmpty,
    ),
  );
}

@Riverpod(keepAlive: true)
Dio noticesDio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      // Never leaves the device: the mock adapter answers every request.
      baseUrl: 'https://mock.notice101.local/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  )..httpClientAdapter = ref.watch(mockNoticesAdapterProvider);
  ref.onDispose(dio.close);
  return dio;
}

@Riverpod(keepAlive: true)
NoticesRepository noticesRepositoryImpl(Ref ref) {
  final adapter = ref.watch(mockNoticesAdapterProvider);
  return NoticesRepositoryImpl(
    api: NoticesApi(ref.watch(noticesDioProvider)),
    store: ReadFlagsStore(ref.watch(sharedPreferencesProvider)),
    resetServer: adapter.reset,
  );
}
