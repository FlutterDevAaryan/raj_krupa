import 'package:flutter/material.dart';

class GarmentsFormScreen extends StatelessWidget {
  final String? id;
  
  const GarmentsFormScreen({super.key, this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Garment'),
      ),
      body: const Center(
        child: Text('Add/Edit Garment Form'),
      ),
    );
  }
}
