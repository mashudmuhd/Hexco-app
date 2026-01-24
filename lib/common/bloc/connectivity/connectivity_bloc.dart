import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// Events
abstract class ConnectivityEvent extends Equatable {
  const ConnectivityEvent();
  @override
  List<Object?> get props => [];
}

class ConnectivityChanged extends ConnectivityEvent {
  final List<ConnectivityResult> results;
  const ConnectivityChanged(this.results);
  @override
  List<Object?> get props => [results];
}

// States
enum ConnectivityStatus { initial, connected, disconnected }

class ConnectivityState extends Equatable {
  final ConnectivityStatus status;
  final bool hasConnected;
  const ConnectivityState({
    this.status = ConnectivityStatus.initial,
    this.hasConnected = false,
  });

  ConnectivityState copyWith({
    ConnectivityStatus? status,
    bool? hasConnected,
  }) {
    return ConnectivityState(
      status: status ?? this.status,
      hasConnected: hasConnected ?? this.hasConnected,
    );
  }

  @override
  List<Object?> get props => [status, hasConnected];
}

// Bloc
class ConnectivityBloc extends Bloc<ConnectivityEvent, ConnectivityState> {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription? _subscription;

  ConnectivityBloc() : super(const ConnectivityState()) {
    on<ConnectivityChanged>((event, emit) {
      if (event.results.contains(ConnectivityResult.none)) {
        emit(state.copyWith(status: ConnectivityStatus.disconnected));
      } else {
        emit(state.copyWith(
          status: ConnectivityStatus.connected,
          hasConnected: true,
        ));
      }
    });

    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      add(ConnectivityChanged(results));
    });

    // Initial check
    _checkInitial();
  }

  Future<void> _checkInitial() async {
    final results = await _connectivity.checkConnectivity();
    add(ConnectivityChanged(results));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
