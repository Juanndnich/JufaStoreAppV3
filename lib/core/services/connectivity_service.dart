import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class ConnectivityService {
  ConnectivityService({
    Connectivity? connectivity,
    InternetConnection? internetConnection,
  }) : _connectivity = connectivity ?? Connectivity(),
       _internetConnection = internetConnection ?? InternetConnection();

  final Connectivity _connectivity;
  final InternetConnection _internetConnection;

  Future<bool> hasInternetAccess() async {
    try {
      final results = await _connectivity.checkConnectivity();
      if (results.every((r) => r == ConnectivityResult.none)) {
        return false;
      }
      return await _internetConnection.hasInternetAccess;
    } catch (_) {
      return false;
    }
  }

  Stream<bool> watchInternetStatus() {
    final controller = StreamController<bool>.broadcast();
    StreamSubscription<InternetStatus>? sub;
    StreamSubscription<List<ConnectivityResult>>? connSub;

    bool? lastEmitted;
    void emit(bool online) {
      if (lastEmitted != online && !controller.isClosed) {
        lastEmitted = online;
        controller.add(online);
      }
    }

    controller.onListen = () {
      hasInternetAccess().then(emit);
      sub = _internetConnection.onStatusChange.listen((status) {
        emit(status == InternetStatus.connected);
      });
      connSub = _connectivity.onConnectivityChanged.listen((results) async {
        if (results.every((r) => r == ConnectivityResult.none)) {
          emit(false);
        } else {
          emit(await hasInternetAccess());
        }
      });
    };

    controller.onCancel = () async {
      await sub?.cancel();
      await connSub?.cancel();
    };

    return controller.stream;
  }
}

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final internetStatusProvider = StreamProvider<bool>((ref) {
  return ref.watch(connectivityServiceProvider).watchInternetStatus();
});
