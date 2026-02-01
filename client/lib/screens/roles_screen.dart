import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RolesScreen extends StatefulWidget {
  const RolesScreen({super.key});

  @override
  State<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends State<RolesScreen> {
  List<dynamic> _roles = [];
  Map<String, List<String>> _rolePermissions = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  Future<void> _loadRoles() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      // Try to get roles from user data
      final userData = await AuthService.getCurrentUser();
      if (userData['success'] == true) {
        // For now, use default roles since backend might not have roles endpoint
        if (mounted) {
          setState(() {
            _roles = [
              {'id': '1', 'name': 'ADMIN', 'description': 'System Administrator'},
              {'id': '2', 'name': 'OFFICER', 'description': 'Officer'},
              {'id': '3', 'name': 'VIEWER', 'description': 'Viewer'},
            ];
            _rolePermissions = {
              '1': [
                'VIEW_DASHBOARD',
                'CREATE_CITIZEN',
                'VIEW_CITIZEN',
                'UPDATE_CITIZEN',
                'DELETE_CITIZEN',
                'RESTORE_CITIZEN',
                'VIEW_REPORTS',
                'MANAGE_USERS',
                'MANAGE_ROLES',
                'VIEW_NOTICES',
                'MANAGE_NOTICES',
                'VIEW_ACTIVITIES',
              ],
              '2': [
                'VIEW_DASHBOARD',
                'CREATE_CITIZEN',
                'VIEW_CITIZEN',
                'UPDATE_CITIZEN',
                'DELETE_CITIZEN',
                'RESTORE_CITIZEN',
                'VIEW_REPORTS',
                'VIEW_NOTICES',
                'VIEW_ACTIVITIES',
              ],
              '3': [
                'VIEW_DASHBOARD',
                'VIEW_CITIZEN',
              ],
            };
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = 'Failed to load roles';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Roles & Permissions'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _errorMessage != null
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
                        onPressed: _loadRoles,
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadRoles,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.blue),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Role management is currently read-only. To modify roles and permissions, please use the database directly or contact your system administrator.',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Roles',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ..._roles.map((role) {
                          final roleId = role['id'].toString();
                          final permissions = _rolePermissions[roleId] ?? [];
                          
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            role['name'] ?? 'Unknown',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (role['description'] != null)
                                            Text(
                                              role['description'],
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                        ],
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.indigo.shade100,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Text(
                                          '${permissions.length} Permissions',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.indigo.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Divider(),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Permissions:',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: permissions.map((perm) {
                                      return Chip(
                                        label: Text(
                                          perm,
                                          style: TextStyle(fontSize: 12),
                                        ),
                                        backgroundColor: Colors.green.shade50,
                                        labelStyle: TextStyle(
                                          color: Colors.green.shade700,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
    );
  }
}
