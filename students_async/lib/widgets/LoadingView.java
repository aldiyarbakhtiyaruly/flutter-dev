
import 'package:flutter/material.dart';
import '../api/fake_api.dart';

// 1. Loading State
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading students...'),
        ],
      ),
    );
  }
}

// 2. Error State
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.onRetry,
  });

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.wifi_off,
            size: 60,
            color: Colors.red,
          ),
          SizedBox(height: 16),
          Text(
            'Could not load students',
            style: TextStyle(fontSize: 18),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: onRetry,
            child: Text('Retry'),
          ),
        ],
      ),
    );
  }
}

// 3. Empty State
class EmptyView extends StatelessWidget {
  const EmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No students yet',
        style: TextStyle(fontSize: 20),
      ),
    );
  }
}

// 4. Data State
class StudentList extends StatelessWidget {
  const StudentList({
    super.key,
    required this.students,
    this.compact = false,
  });

  final List<Student> students;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: students.length,
      itemBuilder: (context, index) {
        final student = students[index];

        return Card(
          margin: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          child: ListTile(
            dense: compact,
            leading: CircleAvatar(
              child: Text(student.name[0]),
            ),
            title: Text(student.name),
            subtitle: Text(student.group),
            trailing: Text(
              student.gpa?.toStringAsFixed(1) ?? '—',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }
}
