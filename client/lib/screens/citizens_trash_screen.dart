import 'package:flutter/material.dart';
import '../models/citizen_model.dart';
import '../services/citizen_service.dart';
import 'citizen_details_screen.dart';

class CitizensTrashScreen extends StatefulWidget {
  const CitizensTrashScreen({super.key});

  @override
  State<CitizensTrashScreen> createState() => _CitizensTrashScreenState();
}

class _CitizensTrashScreenState extends State<CitizensTrashScreen> {
  List<Citizen> _citizens = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _page = 1;
  final int _limit = 50;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadTrash();
  }

  Future<void> _loadTrash({bool refresh = false}) async {
    if (refresh && mounted) {
      setState(() {
        _page = 1;
        _citizens = [];
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await CitizenService.getTrash(
        page: _page,
        limit: _limit,
      );

      if (result['success'] == true) {
        if (mounted) {
          setState(() {
            if (refresh) {
              _citizens = result['data'];
            } else {
              _citizens.addAll(result['data']);
            }
            _hasMore = result['totalPages'] > _page;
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

  Future<void> _restoreCitizen(String nationalId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Restore Citizen'),
        content: Text('Are you sure you want to restore this citizen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Restore'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final result = await CitizenService.restoreCitizen(nationalId);

      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Citizen restored successfully'),
              backgroundColor: Colors.green,
            ),
          );
          _loadTrash(refresh: true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to restore citizen'),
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

  Future<void> _permanentlyDeleteCitizen(String nationalId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Permanently Delete Citizen'),
        content: Text(
            'Are you sure you want to permanently delete this citizen? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete Permanently'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final result = await CitizenService.permanentlyDeleteCitizen(nationalId);

      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  result['message'] ?? 'Citizen permanently deleted'),
              backgroundColor: Colors.green,
            ),
          );
          _loadTrash(refresh: true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to delete citizen'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Deleted Citizens'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => _loadTrash(refresh: true),
          ),
        ],
      ),
      body: _isLoading && _citizens.isEmpty
          ? Center(child: CircularProgressIndicator())
          : _errorMessage != null && _citizens.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _loadTrash(refresh: true),
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _citizens.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.delete_outline, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            'No deleted citizens found',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => _loadTrash(refresh: true),
                      child: ListView.builder(
                        itemCount: _citizens.length + (_hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == _citizens.length) {
                            _page++;
                            _loadTrash();
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          final citizen = _citizens[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.red.shade100,
                                child: Text(
                                  citizen.firstName[0].toUpperCase(),
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                citizen.fullName,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('ID: ${citizen.nationalId}'),
                                  if (citizen.deletedAt != null)
                                    Text(
                                      'Deleted: ${citizen.deletedAt!.toString().split(' ')[0]}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.restore, color: Colors.green),
                                    onPressed: () =>
                                        _restoreCitizen(citizen.nationalId),
                                    tooltip: 'Restore',
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete_forever,
                                        color: Colors.red),
                                    onPressed: () => _permanentlyDeleteCitizen(
                                        citizen.nationalId),
                                    tooltip: 'Delete Permanently',
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CitizenDetailsScreen(
                                      nationalId: citizen.nationalId,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
