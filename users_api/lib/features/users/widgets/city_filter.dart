import 'package:flutter/material.dart';

class CityFilter extends StatelessWidget {
  const CityFilter({super.key, required this.city, required this.onClear});
  final String city;
  final VoidCallback onClear;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(8),
    child: InputChip(
      avatar: const Icon(Icons.location_city),
      label: Text(city),
      onDeleted: onClear,
    ),
  );
}
