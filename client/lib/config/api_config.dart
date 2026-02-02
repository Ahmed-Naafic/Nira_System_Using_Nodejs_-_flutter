class ApiConfig {
  // IMPORTANT: Update this to your computer's IP address for physical phone connection
  //
  // To find your IP address:
  // - Windows: Run "ipconfig" in CMD, look for IPv4 Address
  // - Mac/Linux: Run "ifconfig" or "ip addr", look for inet address
  //
  // Examples:
  // - Android emulator: http://10.0.2.2:3000
  // - iOS simulator: http://localhost:3000
  // - Physical device: http://192.168.1.100:3000 (replace with YOUR IP)
  //
  // NOTE: Phone and computer must be on the same WiFi network!
  // Your network IP address (found via ipconfig)
  // Run "npm run get-ip" in server folder to find your IP
  // Use WiFi IP if available, otherwise use Ethernet IP
  // Make sure phone and computer are on the same WiFi network!
  static const String baseUrl =
      'http://192.168.1.156:5000'; // ⚠️ UPDATE TO YOUR IP

  // API endpoints
  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String me = '/api/auth/me';
  static const String refresh = '/api/auth/refresh';

  static const String citizens = '/api/citizens';
  static const String citizenSearch = '/api/citizens/search';
  static const String citizenTrash = '/api/citizens/trash';

  static const String dashboard = '/api/dashboard/stats';
  static const String reports = '/api/reports';
  static const String activities = '/api/activities';
  static const String notices = '/api/notices';
  static const String users = '/api/users';

  // Helper method to get full URL
  static String getUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }

  // Helper method to fix image URLs from server
  // Converts localhost:3000 to the correct IP:5000 and fixes path separators
  static String? fixUrl(String? url) {
    if (url == null || url.isEmpty) return null;

    // Fix backslashes (Windows paths)
    String fixedUrl = url.replaceAll('\\', '/');

    // If URL starts with http://localhost:3000 or http://127.0.0.1:3000
    // Replace it with our configured baseUrl
    if (fixedUrl.contains('localhost:3000') ||
        fixedUrl.contains('127.0.0.1:3000')) {
      fixedUrl = fixedUrl
          .replaceAll('http://localhost:3000', baseUrl)
          .replaceAll('http://127.0.0.1:3000', baseUrl);
    }

    // Also handle case where port is 3000 but host is correct (unlikely but possible)
    if (fixedUrl.contains(':3000/')) {
      fixedUrl = fixedUrl.replaceAll(':3000/', ':5000/');
    }

    return fixedUrl;
  }
}
