import 'dart:async';

import 'package:flutter/material.dart';

import 'api/countdown.dart';

class CountdownScreen extends StatelessWidget {
  const CountdownScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Countdown'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'A: StreamBuilder'),
              Tab(text: 'B: Subscription'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [StreamCountdown(), SubscriptionCountdown()],
        ),
      ),
    );
  }
}

class StreamCountdown extends StatefulWidget {
  const StreamCountdown({super.key});

  @override
  State<StreamCountdown> createState() => _StreamCountdownState();
}

class _StreamCountdownState extends State<StreamCountdown> {
  late final Stream<int> _stream = countdown(10);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _stream,
      builder: (context, snapshot) {
        return CountdownDisplay(
          value: snapshot.data ?? 10,
          mode: 'StreamBuilder',
        );
      },
    );
  }
}

class SubscriptionCountdown extends StatefulWidget {
  const SubscriptionCountdown({super.key});

  @override
  State<SubscriptionCountdown> createState() => _SubscriptionCountdownState();
}

class _SubscriptionCountdownState extends State<SubscriptionCountdown> {
  int _left = 10;

  late final StreamSubscription<int> _subscription;

  @override
  void initState() {
    super.initState();

    _subscription = countdown(10).listen((value) {
      setState(() {
        _left = value;
      });
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CountdownDisplay(value: _left, mode: 'StreamSubscription');
  }
}

class CountdownDisplay extends StatelessWidget {
  const CountdownDisplay({super.key, required this.value, required this.mode});

  final int value;
  final String mode;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 70, color: Colors.indigo),
          const SizedBox(height: 20),
          Text(
            '$value',
            style: const TextStyle(fontSize: 90, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(mode, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 10),
          const Text('Countdown from 10 to 0'),
        ],
      ),
    );
  }
}
