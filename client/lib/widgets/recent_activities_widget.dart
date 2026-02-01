import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/activity_service.dart';
import 'package:intl/intl.dart';

class RecentActivitiesWidget extends StatefulWidget {
  const RecentActivitiesWidget({super.key});

  @override
  State<RecentActivitiesWidget> createState() => _RecentActivitiesWidgetState();
}

class _RecentActivitiesWidgetState extends State<RecentActivitiesWidget> {
  List<dynamic> _activities = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadActivities();
    // Refresh every 30 seconds
    Future.delayed(Duration(seconds: 30), () {
      if (mounted) _loadActivities();
    });
  }

  Future<void> _loadActivities() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.hasPermission('VIEW_ACTIVITIES')) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await ActivityService.getRecentActivities(limit: 20);

      if (result['success'] == true) {
        if (mounted) {
          setState(() {
            _activities = result['data'] ?? [];
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = result['message'] ?? 'Failed to load activities';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minute${difference.inMinutes != 1 ? 's' : ''} ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hour${difference.inHours != 1 ? 's' : ''} ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} day${difference.inDays != 1 ? 's' : ''} ago';
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  IconData _getActivityIcon(String? action) {
    if (action == null) return Icons.info;
    
    if (action.contains('CREATE')) return Icons.add_circle;
    if (action.contains('UPDATE')) return Icons.edit;
    if (action.contains('DELETE')) return Icons.delete;
    if (action.contains('RESTORE')) return Icons.restore;
    if (action.contains('LOGIN')) return Icons.login;
    if (action.contains('LOGOUT')) return Icons.logout;
    
    return Icons.info;
  }

  Color _getActivityColor(String? action) {
    if (action == null) return Colors.grey;
    
    if (action.contains('CREATE')) return Colors.green;
    if (action.contains('UPDATE')) return Colors.blue;
    if (action.contains('DELETE')) return Colors.red;
    if (action.contains('RESTORE')) return Colors.orange;
    if (action.contains('LOGIN')) return Colors.blue;
    if (action.contains('LOGOUT')) return Colors.grey;
    
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    if (!authProvider.hasPermission('VIEW_ACTIVITIES')) {
      return SizedBox.shrink();
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Activities',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.refresh),
                  onPressed: _loadActivities,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              Center(child: CircularProgressIndicator())
            else if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: TextStyle(color: Colors.red),
              )
            else if (_activities.isEmpty)
              Text(
                'No recent activities',
                style: TextStyle(color: Colors.grey),
              )
            else
              ..._activities.take(10).map((activity) {
                final action = activity['action'] ?? '';
                final color = _getActivityColor(action);
                final createdAt = activity['createdAt'] != null
                    ? DateTime.parse(activity['createdAt'])
                    : DateTime.now();
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getActivityIcon(action),
                          color: color,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activity['description'] ?? action,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (activity['username'] != null)
                                  Text(
                                    activity['username'],
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                if (activity['username'] != null)
                                  Text(' • ', style: TextStyle(color: Colors.grey.shade600)),
                                Text(
                                  _formatTimeAgo(createdAt),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }
}
