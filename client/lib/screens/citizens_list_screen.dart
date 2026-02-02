import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../models/citizen_model.dart';
import '../services/citizen_service.dart';
import '../providers/auth_provider.dart';
import 'citizen_details_screen.dart';
import 'citizen_edit_screen.dart';
import 'citizen_create_screen.dart';

class CitizensListScreen extends StatefulWidget {
  const CitizensListScreen({super.key});

  @override
  State<CitizensListScreen> createState() => _CitizensListScreenState();
}

class _CitizensListScreenState extends State<CitizensListScreen> {
  List<Citizen> _citizens = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _page = 1;
  final int _limit = 50;
  bool _hasMore = true;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadCitizens();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCitizens({bool refresh = false}) async {
    if (refresh && mounted) {
      setState(() {
        _page = 1;
        _citizens = [];
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await CitizenService.getCitizens(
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
            _errorMessage = result['message'] ?? 'Failed to load citizens';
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

  Future<void> _searchCitizens(String query) async {
    if (query.isEmpty) {
      _loadCitizens(refresh: true);
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await CitizenService.searchCitizens(query);

      if (result['success'] == true) {
        if (mounted) {
          setState(() {
            _citizens = result['data'];
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = result['message'] ?? 'Search failed';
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

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchCitizens(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final canEdit = authProvider.hasPermission('UPDATE_CITIZEN');
    final canDelete = authProvider.hasPermission('DELETE_CITIZEN');

    final canCreate = authProvider.hasPermission('CREATE_CITIZEN');

    return Scaffold(
      appBar: AppBar(
        title: Text('Citizens'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          if (canCreate)
            IconButton(
              icon: Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CitizenCreateScreen(),
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name or National ID...',
                prefixIcon: Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadCitizens(refresh: true);
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: _searchCitizens,
              onChanged: _onSearchChanged,
            ),
          ),

          // Content
          Expanded(
            child: _isLoading && _citizens.isEmpty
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
                          onPressed: () => _loadCitizens(refresh: true),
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
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No citizens found',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () => _loadCitizens(refresh: true),
                    child: ListView.builder(
                      itemCount: _citizens.length + (_hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _citizens.length) {
                          // Load more
                          _page++;
                          _loadCitizens();
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final citizen = _citizens[index];
                        return _CitizenListItem(
                          citizen: citizen,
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
                          onEdit: canEdit
                              ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CitizenEditScreen(
                                        nationalId: citizen.nationalId,
                                      ),
                                    ),
                                  ).then((_) => _loadCitizens(refresh: true));
                                }
                              : null,
                          onDelete: canDelete
                              ? () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text('Delete Citizen'),
                                      content: Text(
                                        'Are you sure you want to delete this citizen?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          child: Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirm == true) {
                                    final result =
                                        await CitizenService.deleteCitizen(
                                          citizen.nationalId,
                                        );
                                    if (result['success'] == true) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              result['message'] ??
                                                  'Citizen deleted successfully',
                                            ),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                        _loadCitizens(refresh: true);
                                      }
                                    } else {
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              result['message'] ??
                                                  'Failed to delete citizen',
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  }
                                }
                              : null,
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CitizenListItem extends StatelessWidget {
  final Citizen citizen;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _CitizenListItem({
    required this.citizen,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: citizen.status == 'DECEASED'
              ? Colors.red.shade100
              : Colors.green.shade100,
          child: Text(
            citizen.firstName[0].toUpperCase(),
            style: TextStyle(
              color: citizen.status == 'DECEASED'
                  ? Colors.red.shade700
                  : Colors.green.shade700,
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
            Text('Age: ${citizen.age} years'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: citizen.status == 'DECEASED'
                    ? Colors.red.shade100
                    : Colors.green.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                citizen.status,
                style: TextStyle(
                  color: citizen.status == 'DECEASED'
                      ? Colors.red.shade700
                      : Colors.green.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (onEdit != null || onDelete != null) ...[
              const SizedBox(width: 8),
              PopupMenuButton(
                itemBuilder: (context) => [
                  if (onEdit != null)
                    PopupMenuItem(
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          const SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                      onTap: () {
                        // Navigator.pop handled automatically by PopupMenu
                        Future.delayed(Duration(milliseconds: 100), onEdit!);
                      },
                    ),
                  if (onDelete != null)
                    PopupMenuItem(
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          const SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                      onTap: () {
                        // Navigator.pop handled automatically by PopupMenu
                        Future.delayed(Duration(milliseconds: 100), onDelete!);
                      },
                    ),
                ],
              ),
            ],
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
