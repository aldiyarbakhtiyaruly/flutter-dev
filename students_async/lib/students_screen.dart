import 'package:flutter/material.dart';

import 'api/fake_api.dart';
import 'widgets/student_views.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key, this.empty = false, this.api});

  final bool empty;
  final FakeApi? api;

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  List<Student>? _students;
  Object? _error;

  late final FakeApi _api = widget.api ?? FakeApi(empty: widget.empty);

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _students = null;
      _error = null;
    });

    try {
      final students = await _api.fetchStudents();

      if (!mounted) return;

      setState(() {
        _students = students;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error;
      });
    }
  }

  Future<void> _save() async {
    if (_saving || _students == null) return;

    setState(() {
      _saving = true;
    });

    try {
      await _api.save(_students!.length);

      if (!mounted) return;

      Navigator.of(context).pop();
    } on StateError catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (_error != null) {
      body = ErrorView(onRetry: _load);
    } else if (_students == null) {
      body = const LoadingView();
    } else if (_students!.isEmpty) {
      body = const EmptyView();
    } else {
      body = StudentList(students: _students!);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Students — By hand'),
        actions: [
          IconButton(
            tooltip: 'Reload',
            onPressed: _saving ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: body,
      floatingActionButton: _students != null && _error == null
          ? FloatingActionButton.extended(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_saving ? 'Saving...' : 'Save'),
            )
          : null,
    );
  }
}
