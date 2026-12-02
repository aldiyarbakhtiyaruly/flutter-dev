import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => Counter(),
      child: const MaterialApp(home: CounterPage(title: 'Counter')),
    ),
  );
}

class Counter extends ChangeNotifier {
  int _value = 0;
  int get value => _value;

  void increment() {
    _value++;
    notifyListeners();
  }
}

class CounterPage extends StatelessWidget {
  const CounterPage({super.key, required this.title, this.showDetails = true});

  final String title;
  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    final value = context.watch<Counter>().value;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$value', style: Theme.of(context).textTheme.displayMedium),
            FilledButton(
              onPressed: () => context.read<Counter>().increment(),
              child: const Text('Increment'),
            ),
            if (showDetails)
              TextButton(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CounterPage(
                        title: 'Shared count',
                        showDetails: false,
                      ),
                    ),
                  );
                },
                child: const Text('Open second screen'),
              ),
          ],
        ),
      ),
    );
  }
}
