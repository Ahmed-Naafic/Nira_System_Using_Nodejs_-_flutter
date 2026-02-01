# Setting Up Flutter App for Physical Phone Connection

This guide will help you connect your Flutter app running on a physical phone to the Node.js server running on your computer.

## Step 1: Find Your Computer's IP Address

### Windows:
1. Open Command Prompt (CMD) or PowerShell
2. Run: `ipconfig`
3. Look for **IPv4 Address** under your active network adapter (usually WiFi or Ethernet)
4. Example: `192.168.1.100`

### Mac/Linux:
1. Open Terminal
2. Run: `ifconfig` (Mac) or `ip addr` (Linux)
3. Look for **inet** address under your active network interface (usually `en0` on Mac or `wlan0` on Linux)
4. Example: `192.168.1.100`

## Step 2: Update Flutter App API Configuration

1. Open the file: `lib/config/api_config.dart`
2. Update the `baseUrl` with your computer's IP address:

```dart
static const String baseUrl = 'http://192.168.1.100:3000';
```

Replace `192.168.1.100` with your actual IP address.

## Step 3: Start the Node.js Server

1. Navigate to the server directory:
   ```bash
   cd NiraProject_using_Nodejs/server
   ```

2. Install dependencies (if not already done):
   ```bash
   npm install
   ```

3. Start the server:
   ```bash
   npm start
   ```
   
   Or for development with auto-reload:
   ```bash
   npm run dev
   ```

4. You should see:
   ```
   🚀 NIRA System Server running on port 3000
   📱 Mobile Access: http://YOUR_IP:3000/api
   ```

## Step 4: Ensure Phone and Computer are on Same Network

**IMPORTANT:** Both your phone and computer must be connected to the same WiFi network.

- ✅ Phone connected to WiFi: "MyHomeNetwork"
- ✅ Computer connected to WiFi: "MyHomeNetwork"
- ❌ Phone on mobile data, Computer on WiFi (won't work)

## Step 5: Test Connection

1. On your phone, open a web browser
2. Navigate to: `http://YOUR_IP:3000/health`
3. You should see a JSON response: `{"status":"ok",...}`

If this works, your Flutter app should be able to connect!

## Step 6: Run Flutter App

1. Connect your phone via USB (or use WiFi debugging)
2. Run the Flutter app:
   ```bash
   cd NiraProject_using_Nodejs/client
   flutter run
   ```

## Troubleshooting

### Can't Connect from Phone

1. **Check Firewall:**
   - Windows: Allow Node.js through Windows Firewall
   - Mac: System Preferences > Security & Privacy > Firewall
   - Linux: `sudo ufw allow 3000`

2. **Check IP Address:**
   - Make sure you're using the correct IP (WiFi IP, not Ethernet if using WiFi)
   - IP address might change if you reconnect to WiFi

3. **Check Server is Running:**
   - Verify server is running: `http://localhost:3000/health`
   - Check server logs for errors

4. **Check Network:**
   - Ensure phone and computer are on same WiFi
   - Try pinging your computer from phone (use network tools app)

5. **Check CORS:**
   - Server is configured to allow all origins in development
   - If issues persist, check server logs for CORS errors

### Connection Works but API Calls Fail

1. **Check API Endpoints:**
   - Verify endpoints match between Flutter and server
   - Check server routes are properly configured

2. **Check Authentication:**
   - Ensure JWT tokens are being sent in headers
   - Check token expiration

3. **Check MongoDB:**
   - Ensure MongoDB is running
   - Check connection string in `.env` file

## Quick Reference

- **Server Port:** 3000 (default)
- **API Base URL Format:** `http://YOUR_IP:3000`
- **Health Check:** `http://YOUR_IP:3000/health`
- **API Endpoint:** `http://YOUR_IP:3000/api`

## Example Configuration

If your computer's IP is `192.168.1.100`:

```dart
// In lib/config/api_config.dart
static const String baseUrl = 'http://192.168.1.100:3000';
```

Then your API calls will go to:
- Login: `http://192.168.1.100:3000/api/auth/login`
- Citizens: `http://192.168.1.100:3000/api/citizens`
- etc.
