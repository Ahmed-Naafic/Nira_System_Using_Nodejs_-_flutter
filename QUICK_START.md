# Quick Start Guide - Physical Phone Connection

## 🚀 Quick Setup (3 Steps)

### Step 1: Find Your IP Address

**Windows:**
```bash
cd NiraProject_using_Nodejs/server
npm run get-ip
```

Or manually:
```bash
ipconfig
```
Look for **IPv4 Address** (usually something like `192.168.x.x`)

**Mac/Linux:**
```bash
cd NiraProject_using_Nodejs/server
npm run get-ip
```

Or manually:
```bash
ifconfig
# or
ip addr
```

### Step 2: Update Flutter App

1. Open: `NiraProject_using_Nodejs/client/lib/config/api_config.dart`
2. Change the `baseUrl` to your IP:
   ```dart
   static const String baseUrl = 'http://YOUR_IP:3000';
   ```
   Example: `http://192.168.154.181:3000`

### Step 3: Start Server and Run App

**Start Server:**
```bash
cd NiraProject_using_Nodejs/server
npm start
```

**Run Flutter App:**
```bash
cd NiraProject_using_Nodejs/client
flutter run
```

## ✅ Verify Connection

1. On your phone's browser, go to: `http://YOUR_IP:3000/health`
2. You should see: `{"status":"ok",...}`
3. If this works, your Flutter app will connect!

## ⚠️ Important Notes

1. **Same Network:** Phone and computer must be on the same WiFi
2. **Firewall:** Allow port 3000 through your firewall
3. **IP Changes:** If you reconnect to WiFi, IP might change - update the config

## 🔧 Troubleshooting

- **Can't connect?** Check firewall settings
- **Wrong IP?** Run `npm run get-ip` in server folder
- **CORS errors?** Server allows all origins in development mode
