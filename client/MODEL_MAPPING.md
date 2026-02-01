# Database Model Mapping

This document shows how the Flutter models map to the MySQL database schema in niraSystem.

## Citizens Table Mapping

### MySQL Database Schema (`citizens` table)
```sql
- id (INT, PRIMARY KEY)
- national_id (VARCHAR(20), UNIQUE)
- first_name (VARCHAR(100))
- middle_name (VARCHAR(100), nullable)
- last_name (VARCHAR(100))
- gender (ENUM('MALE', 'FEMALE'))
- date_of_birth (DATE)
- place_of_birth (VARCHAR(200))
- nationality (VARCHAR(100), default 'Somali')
- status (ENUM('ACTIVE', 'DECEASED'))
- image_path (VARCHAR(500), nullable) - added via migration
- document_path (VARCHAR(500), nullable) - added via migration
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
- deleted_at (TIMESTAMP, nullable) - added via migration
```

### Flutter Citizen Model
```dart
- id (int?) - Maps to `id`
- nationalId (String) - Maps to `national_id`
- firstName (String) - Maps to `first_name`
- middleName (String?) - Maps to `middle_name`
- lastName (String) - Maps to `last_name`
- gender (String) - Maps to `gender` (MALE/FEMALE)
- dateOfBirth (DateTime) - Maps to `date_of_birth`
- placeOfBirth (String) - Maps to `place_of_birth`
- nationality (String?) - Maps to `nationality` (default: 'Somali')
- status (String) - Maps to `status` (ACTIVE/DECEASED)
- imagePath (String?) - Maps to `image_path`
- imageUrl (String?) - Computed from `image_path`
- documentPath (String?) - Maps to `document_path`
- documentUrl (String?) - Computed from `document_path`
- createdAt (DateTime) - Maps to `created_at`
- updatedAt (DateTime?) - Maps to `updated_at`
- deletedAt (DateTime?) - Maps to `deleted_at`
```

### JSON Field Mapping
The `fromJson` factory handles both formats:
- **camelCase** (from Node.js/MongoDB): `nationalId`, `firstName`, `dateOfBirth`, etc.
- **snake_case** (from PHP/MySQL): `national_id`, `first_name`, `date_of_birth`, etc.

## Users Table Mapping

### MySQL Database Schema (`nira_users` table)
```sql
- id (INT, PRIMARY KEY)
- username (VARCHAR(100), UNIQUE)
- password (VARCHAR(255))
- role_id (INT, FK to roles table)
- status (ENUM('ACTIVE', 'DISABLED'))
- phone_number (VARCHAR(20), nullable) - added via migration
- profile_picture_path (VARCHAR(500), nullable) - added via migration
- created_at (TIMESTAMP)
- deleted_at (TIMESTAMP, nullable) - added via migration
```

### Flutter User Model
```dart
- id (int?) - Maps to `id`
- username (String) - Maps to `username`
- phoneNumber (String?) - Maps to `phone_number`
- profilePictureUrl (String?) - Maps to `profile_picture_path`
- role (Role?) - From `role_id` foreign key relationship
- status (String) - Maps to `status` (ACTIVE/DISABLED)
- createdAt (DateTime?) - Maps to `created_at`
- deletedAt (DateTime?) - Maps to `deleted_at`
```

### JSON Field Mapping
The `fromJson` factory handles multiple field name variations:
- `phoneNumber` or `phone_number`
- `profilePictureUrl` or `profilePicturePath` or `profile_picture_path`

## Notes

1. **Field Name Conversion**: The models automatically handle conversion between:
   - Database snake_case (`first_name`) ↔ Model camelCase (`firstName`)
   - Database snake_case (`date_of_birth`) ↔ Model camelCase (`dateOfBirth`)

2. **Nullable Fields**: Fields that are nullable in the database are marked as optional (`?`) in Dart.

3. **Computed Fields**: 
   - `imageUrl` and `documentUrl` are computed from `imagePath` and `documentPath` by the backend
   - `fullName` is a computed getter in the Citizen model
   - `age` is a computed getter in the Citizen model

4. **Soft Delete**: Both models support soft delete via the `deletedAt` field.

5. **Timestamps**: Both models include `createdAt` and `updatedAt`/`deletedAt` for audit trails.
