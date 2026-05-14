// lib/services/socket_service.dart
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config.dart';
import 'storage_service.dart';

class SocketService {
  static IO.Socket? _socket;
  static Function(double lat, double lng, String updatedAt)? onPartnerLocation;

  static void connect() {
    final uid = StorageService.uid;
    if (uid == null) return;

    _socket = IO.io(AppConfig.socketUrl, IO.OptionBuilder()
        .setTransports(['websocket'])
        .disableAutoConnect()
        .build());

    _socket!.connect();

    _socket!.onConnect((_) {
      print('Socket 已连接');
      _socket!.emit('join', uid);
    });

    _socket!.on('partner_location', (data) {
      if (onPartnerLocation != null) {
        onPartnerLocation!(
          (data['lat'] as num).toDouble(),
          (data['lng'] as num).toDouble(),
          data['updatedAt'] ?? '',
        );
      }
    });

    _socket!.onDisconnect((_) => print('Socket 已断开'));
  }

  static void sendLocation(double lat, double lng) {
    final uid = StorageService.uid;
    final coupleCode = StorageService.coupleCode;
    if (_socket == null || uid == null || coupleCode == null || coupleCode.isEmpty) return;
    _socket!.emit('location_update', {
      'uid': uid,
      'lat': lat,
      'lng': lng,
      'coupleCode': coupleCode,
    });
  }

  static void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }
}
