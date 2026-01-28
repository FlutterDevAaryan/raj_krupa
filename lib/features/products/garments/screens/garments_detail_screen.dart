import 'package:flutter/material.dart';

class GarmentsDetailScreen extends StatelessWidget {
  final String id;
  
  const GarmentsDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Garment Details'),
      ),
      body: Center(
        child: Text('Garment Detail Screen - ID: $id'),
      ),
    );
  }
}
