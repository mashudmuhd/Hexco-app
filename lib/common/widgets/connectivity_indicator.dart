import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexco_app/common/bloc/connectivity/connectivity_bloc.dart';

class ConnectivityIndicator extends StatelessWidget {
  const ConnectivityIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityBloc, ConnectivityState>(
      builder: (context, state) {
        if (state.status == ConnectivityStatus.initial) {
          return const SizedBox.shrink();
        }

        final bool isDisconnected =
            state.status == ConnectivityStatus.disconnected;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          height:
              isDisconnected ? (MediaQuery.of(context).padding.top + 50) : 0,
          curve: Curves.elasticOut,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                width: double.infinity,
                padding:
                    EdgeInsets.only(top: MediaQuery.of(context).padding.top),
                decoration: BoxDecoration(
                  color: isDisconnected
                      ? Colors.red.withOpacity(0.8)
                      : Colors.green.withOpacity(0.8),
                  boxShadow: [
                    if (isDisconnected)
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isDisconnected
                          ? Icons.cloud_off_rounded
                          : Icons.cloud_done_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isDisconnected ? 'No Internet Connection' : 'Back Online',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
