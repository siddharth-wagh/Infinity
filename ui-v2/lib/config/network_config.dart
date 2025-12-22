/// Network configuration for different platforms
class NetworkConfig {
  // For Android Emulator - uses 10.0.2.2 to access host machine
  // With adb reverse, we can use localhost
  static const String androidEmulatorUrl = 'http://localhost:8000';
  
  // For real Android/iOS devices - your laptop's local IP on same network
  // This is your laptop's IP address (found via ipconfig)
  static const String realDeviceUrl = 'http://192.168.29.68:8000'; // Your laptop's IP
  
  // For desktop/web - uses localhost
  static const String desktopUrl = 'http://localhost:8000';
  
  // You can also set this dynamically based on environment
  static String getBackendUrl() {
    // TODO: Add logic to detect if running on emulator vs real device
    // For now, return the appropriate URL based on your setup
    return androidEmulatorUrl; // Use androidEmulatorUrl for emulator, realDeviceUrl for real phone
  }
}

