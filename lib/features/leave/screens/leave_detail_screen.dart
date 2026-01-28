import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:raj_krupa/data/models/leave.dart';
import 'package:raj_krupa/data/repositories/leave_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/widgets/detail_screen_wrapper.dart';
import 'package:raj_krupa/widgets/status_chip.dart';

class LeaveDetailScreen extends StatefulWidget {
  final String id;
  
  const LeaveDetailScreen({super.key, required this.id});

  @override
  State<LeaveDetailScreen> createState() => _LeaveDetailScreenState();
}

class _LeaveDetailScreenState extends State<LeaveDetailScreen> {
  final LeaveRepository _leaveRepo = LeaveRepository();
  Leave? _leave;

  @override
  void initState() {
    super.initState();
    _loadLeave();
  }

  void _loadLeave() {
    final leave = _leaveRepo.getLeaveById(widget.id);
    setState(() {
      _leave = leave;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    
    if (_leave == null) {
      return DetailScreenWrapper(
        title: 'Leave Details',
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return DetailScreenWrapper(
      title: 'Leave Details',
      actions: [
        if (appProvider.canDeleteItems())
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.go('/leave/${widget.id}/edit'),
            tooltip: 'Edit Leave',
          ),
      ],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Employee Information Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                          child: Icon(
                            Icons.person,
                            size: 30,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _leave!.employeeName,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'ID: ${_leave!.employeeId}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Leave Details Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Leave Information',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Status and Type Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoItem(
                            'Status',
                            StatusChip(status: _leave!.status.name),
                            Icons.info,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildInfoItem(
                            'Leave Type',
                            _buildLeaveTypeChip(_leave!.type),
                            Icons.category,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                                         // Duration and Dates
                     Row(
                       children: [
                         Expanded(
                           child: _buildInfoItemText(
                             'Duration',
                             '${_leave!.numberOfDays} days',
                             Icons.schedule,
                           ),
                         ),
                         const SizedBox(width: 16),
                         Expanded(
                           child: _buildInfoItemText(
                             'Applied On',
                             DateFormat('MMM dd, yyyy').format(_leave!.createdAt),
                             Icons.access_time,
                           ),
                         ),
                       ],
                     ),
                    
                    const SizedBox(height: 16),
                    
                                         // Start and End Dates
                     Row(
                       children: [
                         Expanded(
                           child: _buildInfoItemText(
                             'Start Date',
                             DateFormat('MMM dd, yyyy').format(_leave!.startDate),
                             Icons.calendar_today,
                           ),
                         ),
                         const SizedBox(width: 16),
                         Expanded(
                           child: _buildInfoItemText(
                             'End Date',
                             DateFormat('MMM dd, yyyy').format(_leave!.endDate),
                             Icons.calendar_today,
                           ),
                         ),
                       ],
                     ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Reason Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reason for Leave',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Text(
                        _leave!.reason,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Rejection Reason (if rejected)
            if (_leave!.status == LeaveStatus.rejected && _leave!.rejectionReason != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.cancel, color: Colors.red[600]),
                          const SizedBox(width: 8),
                          Text(
                            'Rejection Reason',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.red[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red[200]!),
                        ),
                        child: Text(
                          _leave!.rejectionReason!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.red[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            // Approval Information (if approved)
            if (_leave!.status == LeaveStatus.approved && _leave!.approvedBy != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green[600]),
                          const SizedBox(width: 8),
                          Text(
                            'Approval Information',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                                             _buildInfoItemText(
                         'Approved By',
                         _leave!.approvedBy!,
                         Icons.person,
                       ),
                    ],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 24),
            
            // Action Buttons
            if (appProvider.canDeleteItems())
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Leave'),
                      onPressed: () => context.go('/leave/${widget.id}/edit'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.delete),
                      label: const Text('Delete'),
                      onPressed: _showDeleteDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, Widget value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              value,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItemText(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLeaveTypeChip(LeaveType type) {
    Color color;
    IconData icon;
    
    switch (type) {
      case LeaveType.casual:
        color = Colors.blue;
        icon = Icons.beach_access;
        break;
      case LeaveType.sick:
        color = Colors.red;
        icon = Icons.local_hospital;
        break;
      case LeaveType.annual:
        color = Colors.green;
        icon = Icons.beach_access;
        break;
      case LeaveType.maternity:
        color = Colors.pink;
        icon = Icons.family_restroom;
        break;
      case LeaveType.paternity:
        color = Colors.purple;
        icon = Icons.family_restroom;
        break;
      case LeaveType.unpaid:
        color = Colors.orange;
        icon = Icons.money_off;
        break;
      case LeaveType.other:
        color = Colors.grey;
        icon = Icons.more_horiz;
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            type.name.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Leave Request'),
        content: Text('Are you sure you want to delete this leave request for ${_leave!.employeeName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _leaveRepo.deleteLeave(widget.id);
              Navigator.of(context).pop();
              context.go('/leave');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Leave request deleted successfully')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
