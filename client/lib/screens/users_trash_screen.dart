import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/user_service.dart';
import '../config/api_config.dart';

class UsersTrashScreen extends StatefulWidget {
  const UsersTrashScreen({super.key});

  @override
  State<UsersTrashScreen> createState() => _UsersTrashScreenState();
}

class _UsersTrashScreenState extends State<UsersTrashScreen> {
  List<dynamic> _users = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _page = 1;
  final int _limit = 50;

  @override
  void initState() {
    super.initState();
    _loadTrashUsers();
  }

  Future<void> _loadTrashUsers({bool refresh = false}) async {
    if (refresh && mounted) {
      setState(() {
        _page = 1;
        _users = [];
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await UserService.getTrash(page: _page, limit: _limit);

      if (result['success'] == true) {
        if (mounted) {
          setState(() {
            if (refresh) {
              _users = result['data'];
            } else {
              _users.addAll(result['data']);
            }
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = result['message'] ?? 'Failed to load trash';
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

  Future<void> _handleRestore(dynamic user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Restore User'),
        content: Text('Are you sure you want to restore ${user['username']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Restore', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final userId = user['id']?.toString() ?? user['_id']?.toString() ?? '';
        final result = await UserService.restoreUser(userId);

        if (result['success'] == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('User restored successfully'),
                backgroundColor: Colors.green,
              ),
            );
            _loadTrashUsers(refresh: true);
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message'] ?? 'Failed to restore user'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _handlePermanentDelete(dynamic user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Permanently'),
        content: Text(
          'Are you sure you want to PERMANENTLY delete ${user['username']}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete Forever', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final userId = user['id']?.toString() ?? user['_id']?.toString() ?? '';
        final result = await UserService.deleteUserPermanent(userId);

        if (result['success'] == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('User permanently deleted'),
                backgroundColor: Colors.green,
              ),
            );
            _loadTrashUsers(refresh: true);
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message'] ?? 'Failed to delete user'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  // Helper methods copied/adapted from UsersListScreen
  // In a real refactor, these should be in a shared widget/mixin
  String _getImageUrl(String? urlOrPath) {
    if (urlOrPath == null || urlOrPath.isEmpty) return '';
    if (urlOrPath.startsWith('http://') || urlOrPath.startsWith('https://')) {
      return urlOrPath;
    }
    String path = urlOrPath.replaceFirst(RegExp(r'^\.?/?'), '');
    if (!path.startsWith('uploads/') && !path.startsWith('/uploads/')) {
      path = 'uploads/$path';
    }
    path = path.replaceFirst(RegExp(r'^/'), '');
    return '${ApiConfig.baseUrl}/$path';
  }

  Widget _buildUserAvatar(dynamic user) {
    final profileUrl = user['profilePictureUrl'] ?? user['profilePicturePath'];
    final username = user['username'] ?? 'U';
    final firstLetter = username[0].toUpperCase();

    if (profileUrl != null && profileUrl.isNotEmpty) {
      final imageUrl = _getImageUrl(profileUrl);
      return CircleAvatar(
        radius: 24,
        backgroundImage: CachedNetworkImageProvider(imageUrl),
        child: Text(firstLetter, style: TextStyle(fontSize: 16)),
      );
    }

    return CircleAvatar(
      radius: 24,
      backgroundColor: Colors.grey,
      child: Text(firstLetter, style: TextStyle(color: Colors.white)),
    );
  }

  Widget _buildUserCard(dynamic user) {
    final username = user['username'] ?? 'Unknown';
    final role = user['role'] != null
        ? (user['role']['name'] ?? 'No Role')
        : 'No Role';
    final deletedAt = user['deletedAt'] != null
        ? DateFormat(
            'MMM d, yyyy HH:mm',
          ).format(DateTime.parse(user['deletedAt']))
        : '-';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                _buildUserAvatar(user),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        username,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(role, style: TextStyle(color: Colors.grey.shade600)),
                      Text(
                        'Deleted: $deletedAt',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _handleRestore(user),
                  icon: Icon(Icons.restore, color: Colors.green),
                  label: Text('Restore', style: TextStyle(color: Colors.green)),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _handlePermanentDelete(user),
                  icon: Icon(Icons.delete_forever, color: Colors.red),
                  label: Text(
                    'Delete Forever',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Trash Can'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Text(_errorMessage!, style: TextStyle(color: Colors.red)),
            )
          : _users.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Trash is empty',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _users.length,
              itemBuilder: (context, index) => _buildUserCard(_users[index]),
            ),
    );
  }
}
