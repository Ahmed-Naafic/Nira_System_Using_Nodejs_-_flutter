import '../config/api_config.dart';

class Citizen {
  final int? id; // Database ID (from MySQL)
  final String nationalId; // national_id in database
  final String firstName; // first_name in database
  final String? middleName; // middle_name in database (nullable)
  final String lastName; // last_name in database
  final String gender; // gender in database (MALE/FEMALE)
  final DateTime dateOfBirth; // date_of_birth in database
  final String placeOfBirth; // place_of_birth in database
  final String? nationality; // nationality in database (default: 'Somali')
  final String status; // status in database (ACTIVE/DECEASED)
  final String? imagePath; // image_path in database
  final String? imageUrl; // Computed URL from imagePath
  final String? documentPath; // document_path in database
  final String? documentUrl; // Computed URL from documentPath
  final DateTime createdAt; // created_at in database
  final DateTime? updatedAt; // updated_at in database
  final DateTime? deletedAt; // deleted_at in database (for soft delete)

  Citizen({
    this.id,
    required this.nationalId,
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.gender,
    required this.dateOfBirth,
    required this.placeOfBirth,
    this.nationality,
    required this.status,
    this.imagePath,
    this.imageUrl,
    this.documentPath,
    this.documentUrl,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory Citizen.fromJson(Map<String, dynamic> json) {
    return Citizen(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      nationalId: json['nationalId'] ?? json['national_id'] ?? '',
      firstName: json['firstName'] ?? json['first_name'] ?? '',
      middleName: json['middleName'] ?? json['middle_name'],
      lastName: json['lastName'] ?? json['last_name'] ?? '',
      gender: json['gender'] ?? '',
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth'])
          : DateTime.now(),
      placeOfBirth: json['placeOfBirth'] ?? json['place_of_birth'] ?? '',
      nationality: json['nationality'] ?? 'Somali',
      status: json['status'] ?? 'ACTIVE',
      imagePath: json['imagePath'] ?? json['image_path'],
      imageUrl: ApiConfig.fixUrl(json['imageUrl'] ?? json['image_url']),
      documentPath: json['documentPath'] ?? json['document_path'],
      documentUrl: ApiConfig.fixUrl(
        json['documentUrl'] ?? json['document_url'],
      ),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      deletedAt: json['deletedAt'] != null
          ? DateTime.parse(json['deletedAt'])
          : json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nationalId': nationalId,
      'firstName': firstName,
      if (middleName != null) 'middleName': middleName,
      'lastName': lastName,
      'gender': gender,
      'dateOfBirth': dateOfBirth.toIso8601String().split(
        'T',
      )[0], // YYYY-MM-DD format
      'placeOfBirth': placeOfBirth,
      if (nationality != null) 'nationality': nationality,
      'status': status,
      if (imagePath != null) 'imagePath': imagePath,
      if (documentPath != null) 'documentPath': documentPath,
    };
  }

  // Full name getter - includes middle name if available
  String get fullName {
    if (middleName != null && middleName!.isNotEmpty) {
      return '$firstName $middleName $lastName';
    }
    return '$firstName $lastName';
  }

  // Calculate age from date of birth
  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }
}
