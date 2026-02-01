# 🚀 How to Start the Server

## Quick Start

1. **Open a terminal/command prompt**

2. **Navigate to server directory:**
   ```bash
   cd NiraProject_using_Nodejs/server
   ```

3. **Start the server:**
   ```bash
   npm start
   ```
   
   Or for development with auto-reload:
   ```bash
   npm run dev
   ```

4. **You should see:**
   ```
   ✅ Connected to MongoDB
   🚀 NIRA System Server running on port 3000
   📱 Mobile Access: http://192.168.154.181:3000/api
   ```

5. **Keep this terminal open** - the server must stay running!

## Troubleshooting

### "Connection refused" Error

This means the server is **not running**. Start it using the steps above.

### MongoDB Connection Error

Make sure MongoDB is running:
- Windows: Check if MongoDB service is running in Services
- Or start MongoDB manually

### Port Already in Use

If port 3000 is already in use:
1. Find what's using it: `netstat -ano | findstr :3000`
2. Kill the process or change PORT in `.env` file

### Firewall Blocking

Windows Firewall might block the connection:
1. Go to Windows Defender Firewall
2. Allow Node.js through firewall
3. Or temporarily disable firewall for testing

## Verify Server is Running

1. Open browser on your computer
2. Go to: `http://localhost:3000/health`
3. You should see: `{"status":"ok",...}`

4. On your phone's browser:
5. Go to: `http://192.168.154.181:3000/health`
6. You should see: `{"status":"ok",...}`

If step 5 works, your Flutter app will connect!

## Important Notes

- ✅ Server must be running before using the Flutter app
- ✅ Keep the server terminal window open
- ✅ Phone and computer must be on same WiFi
- ✅ IP address might change if you reconnect to WiFi
