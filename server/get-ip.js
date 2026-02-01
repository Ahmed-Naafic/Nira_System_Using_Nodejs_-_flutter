/**
 * Helper script to find your computer's IP address
 * Run: node get-ip.js
 */

const os = require('os');

function getLocalIP() {
  const interfaces = os.networkInterfaces();
  const addresses = [];

  for (const name of Object.keys(interfaces)) {
    for (const iface of interfaces[name]) {
      // Skip internal (loopback) and non-IPv4 addresses
      if (iface.family === 'IPv4' && !iface.internal) {
        addresses.push({
          interface: name,
          address: iface.address
        });
      }
    }
  }

  return addresses;
}

console.log('\n🌐 Your Computer IP Addresses:\n');
const ips = getLocalIP();

if (ips.length === 0) {
  console.log('❌ No network interfaces found');
} else {
  ips.forEach((ip, index) => {
    console.log(`${index + 1}. ${ip.interface}: ${ip.address}`);
    console.log(`   Flutter API URL: http://${ip.address}:3000\n`);
  });
  
  // Suggest WiFi IP first, then Ethernet, then first available
  const wifiIP = ips.find(ip => 
    ip.interface.toLowerCase().includes('wi-fi') || 
    ip.interface.toLowerCase().includes('wifi') ||
    ip.interface.toLowerCase().includes('wireless') ||
    ip.interface.toLowerCase().includes('wlan')
  );
  
  const ethernetIP = ips.find(ip => 
    ip.interface.toLowerCase().includes('ethernet') ||
    ip.interface.toLowerCase().includes('lan') ||
    (!ip.interface.toLowerCase().includes('virtualbox') && 
     !ip.interface.toLowerCase().includes('vmware') && 
     !ip.interface.toLowerCase().includes('hyper-v'))
  );
  
  const mainIP = wifiIP || ethernetIP || ips[0];
  
  console.log(`💡 Recommended IP for Phone: ${mainIP.address}`);
  console.log(`   (Using ${mainIP.interface} interface)`);
  console.log(`   Update Flutter app: lib/config/api_config.dart`);
  console.log(`   Set baseUrl to: http://${mainIP.address}:3000\n`);
}
