import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BatchIdentityWidget extends StatelessWidget {
  final String rollNo;
  final String shade;
  final String styleCode;
  final bool isCompact;

  const BatchIdentityWidget({
    super.key,
    required this.rollNo,
    required this.shade,
    required this.styleCode,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.primaryColor.withOpacity(0.3),
          ),
        ),
        child: Text(
          '$rollNo / $shade / $styleCode',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Batch Identity',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildIdentityItem('Roll No', rollNo),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildIdentityItem('Shade', shade),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildIdentityItem('Style Code', styleCode),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentityItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
