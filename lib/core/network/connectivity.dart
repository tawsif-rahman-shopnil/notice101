import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity.g.dart';

typedef OnlineCheck = Future<bool> Function();

/// Answers "is the device on a network right now?".
///
/// The mock API uses this so that turning off Wi-Fi and mobile data really
/// produces the error state, as the brief's test steps describe.
@Riverpod(keepAlive: true)
OnlineCheck onlineCheck(Ref ref) {
  final connectivity = Connectivity();
  return () async {
    try {
      final results = await connectivity.checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } on Object {
      // If the platform cannot tell us, assume we are online and let the
      // request decide.
      return true;
    }
  };
}
