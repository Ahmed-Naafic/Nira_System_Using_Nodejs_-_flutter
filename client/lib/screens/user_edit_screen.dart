import 'package:flutter/material.dart';
import '../services/user_service.dart';

class UserEditScreen extends StatefulWidget {
  final String? userId; // Null if creating new user
  final Map<String, dynamic>? initialUserData;

  const UserEditScreen({super.key, this.userId, this.initialUserData});

  @override
  State<UserEditScreen> createState() => _UserEditScreenState();
}

class _UserEditScreenState extends State<UserEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _roleIdController = TextEditingController();
  final _statusController = TextEditingController();

  List<dynamic> _roles = [];
  String? _selectedRoleId;
  String? _selectedStatus;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isTargetUserAdmin = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadRoles();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneNumberController.dispose();
    _roleIdController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  Future<void> _loadRoles() async {
    try {
      final roles = await UserService.getRoles();
      if (mounted) {
        setState(() {
          _roles = roles;
          // If no roles returned, keep default fallback
          if (_roles.isEmpty) {
            _roles = [
              {
                'id': '1',
                'name': 'ADMIN',
                'description': 'System Administrator',
              },
              {'id': '2', 'name': 'OFFICER', 'description': 'Officer'},
              {'id': '3', 'name': 'VIEWER', 'description': 'Viewer'},
            ];
          }
        });
      }
    } catch (e) {
      print('Error loading roles: $e');
    }
  }

  Future<void> _loadUserData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      // Use initial data if provided, otherwise fetch from API
      Map<String, dynamic>? userData = widget.initialUserData;

      if (userData == null) {
        if (widget.userId == null) {
          // Creating new user - empty form
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
          return;
        }

        final result = await UserService.getUserById(widget.userId!);
        if (result['success'] == true && result['data'] != null) {
          userData = result['data'] as Map<String, dynamic>;
        } else {
          if (mounted) {
            setState(() {
              _errorMessage =
                  result['message']?.toString() ?? 'Failed to load user';
              _isLoading = false;
            });
          }
          return;
        }
      }

      final finalUserData = userData; // Non-nullable reference
      if (mounted) {
        setState(() {
          _usernameController.text =
              finalUserData['username']?.toString() ?? '';
          _phoneNumberController.text =
              finalUserData['phoneNumber']?.toString() ??
              finalUserData['phone_number']?.toString() ??
              '';

          // Handle role - could be roleId or role object
          // Since database uses MongoDB ObjectIds but dropdown uses hardcoded IDs,
          // we need to match by role name instead
          final roleId = finalUserData['roleId'];
          final role = finalUserData['role'];

          // Try to find role by name first (most reliable)
          // Since database uses MongoDB ObjectIds but dropdown uses hardcoded IDs,
          // we need to match by role name instead
          String? roleName;
          if (role != null) {
            if (role is Map) {
              roleName = role['name']?.toString();
            } else {
              roleName = role.toString();
            }
          }

          // Robust check for ADMIN status
          if (roleName != null && roleName.toUpperCase() == 'ADMIN') {
            _isTargetUserAdmin = true;
          }

          // If we have a role name, find matching role in dropdown
          if (roleName != null && roleName.isNotEmpty) {
            final roleNameUpper = roleName.toUpperCase();
            final foundRole = _roles.firstWhere(
              (r) =>
                  (r['name']?.toString().toUpperCase() ?? '') == roleNameUpper,
              orElse: () => <String, dynamic>{},
            );
            if (foundRole.isNotEmpty) {
              _selectedRoleId =
                  foundRole['_id']?.toString() ?? foundRole['id']?.toString();
              if (roleNameUpper == 'ADMIN') {
                _isTargetUserAdmin = true;
              }
            }
          } else if (roleId != null) {
            // Fallback: try to match by ID
            final roleIdStr = roleId.toString();
            final foundRole = _roles.firstWhere(
              (r) => (r['_id']?.toString() ?? r['id']?.toString()) == roleIdStr,
              orElse: () => <String, dynamic>{},
            );
            if (foundRole.isNotEmpty) {
              _selectedRoleId =
                  foundRole['_id']?.toString() ?? foundRole['id']?.toString();
              if (foundRole['name']?.toString().toUpperCase() == 'ADMIN') {
                _isTargetUserAdmin = true;
              }
            }
          }

          _selectedStatus = finalUserData['status']?.toString() ?? 'ACTIVE';
          _isLoading = false;
        });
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

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_isTargetUserAdmin && _selectedRoleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a role'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (mounted) {
      setState(() {
        _isSaving = true;
        _errorMessage = null;
      });
    }

    try {
      // Get role name from selected role ID to help backend find the role
      final selectedRole = _roles.firstWhere(
        (r) => (r['_id']?.toString() ?? r['id']?.toString()) == _selectedRoleId,
        orElse: () => <String, dynamic>{},
      );
      final roleName = selectedRole['name']?.toString();

      final updateData = {
        'username': _usernameController.text.trim(),
        'phoneNumber': _phoneNumberController.text.trim().isEmpty
            ? null
            : _phoneNumberController.text.trim(),
        'status': _selectedStatus,
      };

      if (!_isTargetUserAdmin) {
        // Only include role if not admin
        updateData['role_id'] = _selectedRoleId;
        updateData['roleName'] = roleName;
      }

      Map<String, dynamic> result;
      if (widget.userId == null) {
        // Create mode
        updateData['password'] = _passwordController.text;
        result = await UserService.createUser(updateData);
      } else {
        // Edit mode
        result = await UserService.updateUser(widget.userId!, updateData);
      }

      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'User updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Return true to indicate success
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = result['message'] ?? 'Failed to update user';
            _isSaving = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.userId == null ? 'Create User' : 'Edit User'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _errorMessage != null && _usernameController.text.isEmpty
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
                    onPressed: () => _loadUserData(),
                    child: Text('Retry'),
                  ),
                ],
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  if (_errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red.shade700),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(color: Colors.red.shade700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Username (read-only)
                  TextFormField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: 'Username *',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: widget.userId != null, // Grey out if editing
                      fillColor: widget.userId != null
                          ? Colors.grey.shade100
                          : null,
                    ),
                    readOnly: widget.userId != null, // Read-only if editing
                    enabled: widget.userId == null,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Username is required';
                      }
                      if (value.trim().length < 3) {
                        return 'Username must be at least 3 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Password Fields (Create Mode Only)
                  if (widget.userId == null) ...[
                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Password *',
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password is required';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmPasswordController,
                      decoration: InputDecoration(
                        labelText: 'Confirm Password *',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm password';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Phone Number
                  TextFormField(
                    controller: _phoneNumberController,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      hintText: 'Optional',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        if (!RegExp(
                          r'^[+]?[0-9]{8,15}$',
                        ).hasMatch(value.trim())) {
                          return 'Invalid phone number format';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  // Role
                  if (_isTargetUserAdmin)
                    TextFormField(
                      initialValue: 'ADMIN',
                      decoration: InputDecoration(
                        labelText: 'Role',
                        prefixIcon: Icon(Icons.badge),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                      readOnly: true,
                      enabled: false,
                    )
                  else
                    DropdownButtonFormField<String>(
                      value:
                          _selectedRoleId != null &&
                              _roles.any(
                                (r) =>
                                    (r['_id']?.toString() ??
                                        r['id']?.toString()) ==
                                    _selectedRoleId,
                              )
                          ? _selectedRoleId
                          : null,
                      decoration: InputDecoration(
                        labelText: 'Role *',
                        prefixIcon: Icon(Icons.badge),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        hintText: 'Select a role',
                      ),
                      isExpanded: true,
                      items: _roles.map<DropdownMenuItem<String>>((role) {
                        final roleId =
                            role['_id']?.toString() ?? role['id']?.toString();
                        return DropdownMenuItem<String>(
                          value: roleId,
                          child: Text(
                            '${role['name']} - ${role['description']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedRoleId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a role';
                        }
                        return null;
                      },
                    ),
                  if (_isTargetUserAdmin)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Admin role cannot be changed',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  // Status
                  DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      prefixIcon: Icon(
                        _selectedStatus == 'ACTIVE'
                            ? Icons.check_circle
                            : Icons.block,
                        color: _selectedStatus == 'ACTIVE'
                            ? Colors.green
                            : Colors.red,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: ['ACTIVE', 'DISABLED'].map<DropdownMenuItem<String>>(
                      (status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(status),
                        );
                      },
                    ).toList(),
                    onChanged: _isTargetUserAdmin
                        ? null
                        : (value) {
                            setState(() {
                              _selectedStatus = value;
                            });
                          },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a status';
                      }
                      return null;
                    },
                  ),
                  if (_isTargetUserAdmin)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Admin status cannot be changed',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.blue[800],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            widget.userId == null
                                ? 'Create User'
                                : 'Update User',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
