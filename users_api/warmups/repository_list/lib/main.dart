import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => ListModel(FakeRepository())..load(Scenario.data),
    child: const MaterialApp(home: ItemsPage()),
  ),
);

enum Scenario { data, empty, fail }

enum LoadState { loading, error, empty, data }

abstract interface class ItemRepository {
  Future<List<String>> fetch(Scenario scenario);
}

class FakeRepository implements ItemRepository {
  @override
  Future<List<String>> fetch(Scenario scenario) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return switch (scenario) {
      Scenario.data => ['Flutter', 'Dart'],
      Scenario.empty => [],
      Scenario.fail => throw const LoadException(),
    };
  }
}

class LoadException implements Exception {
  const LoadException();
}

class ListModel extends ChangeNotifier {
  ListModel(this._repository);

  final ItemRepository _repository;
  List<String> items = const [];
  LoadState state = LoadState.loading;
  bool _requestInProgress = false;
  bool _disposed = false;

  Future<void> load(Scenario scenario) async {
    if (_requestInProgress) return;
    _requestInProgress = true;
    state = LoadState.loading;
    notifyListeners();
    try {
      items = await _repository.fetch(scenario);
      state = items.isEmpty ? LoadState.empty : LoadState.data;
    } on LoadException {
      state = LoadState.error;
    } finally {
      _requestInProgress = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class ItemsPage extends StatelessWidget {
  const ItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ListModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Repository list'),
        actions: [
          PopupMenuButton<Scenario>(
            enabled: model.state != LoadState.loading,
            onSelected: (scenario) async {
              await model.load(scenario);
            },
            itemBuilder: (context) => [
              for (final scenario in Scenario.values)
                PopupMenuItem(value: scenario, child: Text(scenario.name)),
            ],
          ),
        ],
      ),
      body: switch (model.state) {
        LoadState.loading => const Center(child: CircularProgressIndicator()),
        LoadState.error => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Load failed'),
              FilledButton(
                onPressed: () async {
                  await model.load(Scenario.data);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        LoadState.empty => const Center(child: Text('No items')),
        LoadState.data => ListView.builder(
          itemCount: model.items.length,
          itemBuilder: (context, index) =>
              ListTile(title: Text(model.items[index])),
        ),
      },
    );
  }
}
