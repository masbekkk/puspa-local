import 'package:network_info_plus/network_info_plus.dart';
import 'package:local_flora_app/models/quiz_room.dart';
import 'package:local_flora_app/services/network_service.dart';

/// Room discovery service
/// 
/// Handles discovery of available quiz rooms on local network.
/// Note: Full mDNS/Bonjour implementation would require additional packages.
/// This is a simplified version that works with a central server.
class RoomDiscoveryService {
  final NetworkInfo _networkInfo = NetworkInfo();
  final NetworkService _networkService = NetworkService();

  /// Get local IP address
  Future<String?> getLocalIpAddress() async {
    try {
      final wifiIP = await _networkInfo.getWifiIP();
      return wifiIP;
    } catch (e) {
      print('Error getting local IP: $e');
      return null;
    }
  }

  /// Discover available rooms
  /// In a full implementation, this would use mDNS/Bonjour
  /// For now, this connects to a server that maintains room list
  Future<List<QuizRoom>> discoverRooms({String? serverUrl}) async {
    try {
      final ip = await getLocalIpAddress();
      final url = serverUrl ?? LocalServerConfig.getLocalServerUrl(
        ip ?? '192.168.0.100',
      );

      // Initialize connection if not already connected
      if (!_networkService.isConnected) {
        await _networkService.initialize(url);
      }

      // Request room list from server
      // This would be implemented on the server side
      // For now, return empty list - server implementation needed
      return [];
    } catch (e) {
      print('Error discovering rooms: $e');
      return [];
    }
  }

  /// Get network service instance
  NetworkService get networkService => _networkService;
}

