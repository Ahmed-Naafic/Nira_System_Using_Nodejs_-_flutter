import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/citizen_model.dart';
import '../services/citizen_service.dart';
import '../config/api_config.dart';

class CitizenDetailsScreen extends StatefulWidget {
  final String nationalId;

  const CitizenDetailsScreen({super.key, required this.nationalId});

  @override
  State<CitizenDetailsScreen> createState() => _CitizenDetailsScreenState();
}

class _CitizenDetailsScreenState extends State<CitizenDetailsScreen> {
  Citizen? _citizen;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCitizen();
  }

  Future<void> _loadCitizen() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result =
          await CitizenService.getCitizenByNationalId(widget.nationalId);

      if (result['success'] == true) {
        if (mounted) {
          setState(() {
            _citizen = result['data'];
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = result['message'] ?? 'Failed to load citizen';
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
        title: Text('Citizen Details'),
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
                        onPressed: _loadCitizen,
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _citizen == null
                  ? Center(child: Text('Citizen not found'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Profile header
                          Card(
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                children: [
                                  // Citizen Image or Avatar
                                  _buildCitizenImage(),
                                  const SizedBox(height: 16),
                                  Text(
                                    _citizen!.fullName,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: _citizen!.status == 'DECEASED'
                                          ? Colors.red.shade100
                                          : Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      _citizen!.status,
                                      style: TextStyle(
                                        color: _citizen!.status == 'DECEASED'
                                            ? Colors.red.shade700
                                            : Colors.green.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Files Section (Image and Document)
                          if (_citizen!.imageUrl != null || _citizen!.documentUrl != null) ...[
                            _buildSectionTitle('Attached Files'),
                            Card(
                              elevation: 2,
                              child: Column(
                                children: [
                                  if (_citizen!.imageUrl != null) ...[
                                    _buildFileTile(
                                      'Citizen Photo',
                                      _citizen!.imageUrl!,
                                      Icons.image,
                                      isImage: true,
                                    ),
                                    if (_citizen!.documentUrl != null) Divider(),
                                  ],
                                  if (_citizen!.documentUrl != null)
                                    _buildFileTile(
                                      'Document',
                                      _citizen!.documentUrl!,
                                      Icons.description,
                                      isImage: false,
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                          const SizedBox(height: 24),

                          // Personal Information
                          _buildSectionTitle('Personal Information'),
                          Card(
                            elevation: 2,
                            child: Column(
                              children: [
                                _buildInfoTile(
                                  'National ID',
                                  _citizen!.nationalId,
                                  Icons.badge,
                                ),
                                Divider(),
                                _buildInfoTile(
                                  'First Name',
                                  _citizen!.firstName,
                                  Icons.person,
                                ),
                                if (_citizen!.middleName != null &&
                                    _citizen!.middleName!.isNotEmpty) ...[
                                  Divider(),
                                  _buildInfoTile(
                                    'Middle Name',
                                    _citizen!.middleName!,
                                    Icons.person_outline,
                                  ),
                                ],
                                Divider(),
                                _buildInfoTile(
                                  'Last Name',
                                  _citizen!.lastName,
                                  Icons.person_outline,
                                ),
                                Divider(),
                                _buildInfoTile(
                                  'Gender',
                                  _citizen!.gender,
                                  Icons.wc,
                                ),
                                Divider(),
                                _buildInfoTile(
                                  'Date of Birth',
                                  DateFormat('yyyy-MM-dd')
                                      .format(_citizen!.dateOfBirth),
                                  Icons.calendar_today,
                                ),
                                Divider(),
                                _buildInfoTile(
                                  'Age',
                                  '${_citizen!.age} years',
                                  Icons.cake,
                                ),
                                Divider(),
                                _buildInfoTile(
                                  'Place of Birth',
                                  _citizen!.placeOfBirth,
                                  Icons.location_on,
                                ),
                                if (_citizen!.nationality != null &&
                                    _citizen!.nationality!.isNotEmpty) ...[
                                  Divider(),
                                  _buildInfoTile(
                                    'Nationality',
                                    _citizen!.nationality!,
                                    Icons.flag,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Additional Information
                          _buildSectionTitle('Additional Information'),
                          Card(
                            elevation: 2,
                            child: Column(
                              children: [
                                _buildInfoTile(
                                  'Created At',
                                  DateFormat('yyyy-MM-dd HH:mm')
                                      .format(_citizen!.createdAt),
                                  Icons.access_time,
                                ),
                                if (_citizen!.updatedAt != null) ...[
                                  Divider(),
                                  _buildInfoTile(
                                    'Updated At',
                                    DateFormat('yyyy-MM-dd HH:mm')
                                        .format(_citizen!.updatedAt!),
                                    Icons.update,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade600,
        ),
      ),
      subtitle: Text(
        value,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildCitizenImage() {
    final imageUrl = _getImageUrl();
    
    if (imageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(50),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          placeholder: (context, url) => CircleAvatar(
            radius: 50,
            backgroundColor: _citizen!.status == 'DECEASED'
                ? Colors.red.shade100
                : Colors.green.shade100,
            child: CircularProgressIndicator(
              color: _citizen!.status == 'DECEASED'
                  ? Colors.red.shade700
                  : Colors.green.shade700,
            ),
          ),
          errorWidget: (context, url, error) => CircleAvatar(
            radius: 50,
            backgroundColor: _citizen!.status == 'DECEASED'
                ? Colors.red.shade100
                : Colors.green.shade100,
            child: Text(
              _citizen!.firstName[0].toUpperCase(),
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: _citizen!.status == 'DECEASED'
                    ? Colors.red.shade700
                    : Colors.green.shade700,
              ),
            ),
          ),
        ),
      );
    }
    
    // Fallback to CircleAvatar with initial
    return CircleAvatar(
      radius: 50,
      backgroundColor: _citizen!.status == 'DECEASED'
          ? Colors.red.shade100
          : Colors.green.shade100,
      child: Text(
        _citizen!.firstName[0].toUpperCase(),
        style: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          color: _citizen!.status == 'DECEASED'
              ? Colors.red.shade700
              : Colors.green.shade700,
        ),
      ),
    );
  }

  String? _getImageUrl() {
    return _getFileUrl(_citizen!.imageUrl ?? _citizen!.imagePath);
  }

  String? _getFileUrl(String? urlOrPath) {
    if (urlOrPath == null || urlOrPath.isEmpty) {
      return null;
    }

    // Check if it's already a full URL
    if (urlOrPath.startsWith('http')) {
      // Replace localhost with the actual server IP if needed
      String url = urlOrPath;
      if (url.contains('localhost') || url.contains('127.0.0.1')) {
        // Extract the port and path
        try {
          final uri = Uri.parse(url);
          final path = uri.path;
          url = '${ApiConfig.baseUrl}$path';
        } catch (e) {
          // If parsing fails, try to extract path manually
          final pathMatch = RegExp(r'/(uploads/.*)').firstMatch(url);
          if (pathMatch != null) {
            url = '${ApiConfig.baseUrl}/${pathMatch.group(1)}';
          }
        }
      }
      return url;
    }
    
    // It's a relative path - construct the full URL
    String path = urlOrPath.replaceFirst(RegExp(r'^\.?/?'), '');
    
    // Ensure path starts with 'uploads/' if it's a file path
    if (!path.startsWith('uploads/') && !path.startsWith('/uploads/')) {
      // Check if it looks like a file path (has extension or contains images/documents/profiles)
      if (path.contains('images/') || path.contains('documents/') || path.contains('profiles/')) {
        // Already has the subdirectory, just ensure it starts with uploads/
        path = 'uploads/$path';
      } else if (RegExp(r'\.(jpg|jpeg|png|gif|webp|pdf|doc|docx)$', caseSensitive: false).hasMatch(path)) {
        // Has file extension, assume it's in images folder
        path = 'uploads/images/$path';
      } else {
        // Default to uploads/
        path = 'uploads/$path';
      }
    }
    
    // Remove leading slash if present and construct full URL
    path = path.replaceFirst(RegExp(r'^/'), '');
    return '${ApiConfig.baseUrl}/$path';
  }

  Widget _buildFileTile(String label, String url, IconData icon, {required bool isImage}) {
    final fullUrl = _getFileUrl(url);
    
    if (fullUrl == null) {
      return ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        subtitle: Text(
          'File URL not available',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      );
    }
    
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade600,
        ),
      ),
      subtitle: isImage
          ? GestureDetector(
              onTap: () {
                // Show full image in dialog
                showDialog(
                  context: context,
                  builder: (context) => Dialog(
                    child: Container(
                      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppBar(
                            title: Text(label),
                            actions: [
                              IconButton(
                                icon: Icon(Icons.close),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                          Expanded(
                            child: CachedNetworkImage(
                              imageUrl: fullUrl,
                              fit: BoxFit.contain,
                              placeholder: (context, url) => Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (context, url, error) => Center(
                                child: Icon(Icons.error, size: 48, color: Colors.red),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              child: CachedNetworkImage(
                imageUrl: fullUrl,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 200,
                  color: Colors.grey.shade200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, size: 48, color: Colors.red),
                        SizedBox(height: 8),
                        Text('Failed to load image'),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : Text(
              'Tap to view document',
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue,
                decoration: TextDecoration.underline,
              ),
            ),
      trailing: Icon(Icons.chevron_right),
      onTap: isImage
          ? null
          : () {
              // Open document URL (could be enhanced to open in browser or PDF viewer)
              // For now, just show a message
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Document: $fullUrl')),
              );
            },
    );
  }
}
