// lib/screens/map_screen.dart — flutter_map + 腾讯瓦片版
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map/gestures.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../services/socket_service.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../config.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapCtrl = MapController();
  final Set<Marker> _markers = {};
  LatLng? _myPos;
  StreamSubscription<Position>? _posSub;
  String _partnerName = '';
  String _partnerUpdatedAt = '';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _partnerName = await _fetchPartnerName();
    await _checkPermission();
    _startLocation();
    _connectSocket();
  }

  Future<String> _fetchPartnerName() async {
    try {
      final data = await ApiService.getMe();
      return data['partner']?['nickname'] ?? '对方';
    } catch (_) {
      return '对方';
    }
  }

  Future<void> _checkPermission() async {
    // 检查定位服务是否开启
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    // 检查并请求权限
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return;
  }

  void _connectSocket() {
    SocketService.connect();
    SocketService.onPartnerLocation = (lat, lng, updatedAt) {
      if (!mounted) return;
      setState(() {
        _partnerUpdatedAt = _formatTime(updatedAt);
        _markers.removeWhere((m) => m.key == const ValueKey('partner'));
        _markers.add(Marker(
          key: const ValueKey('partner'),
          point: LatLng(lat, lng),
          width: 40,
          height: 40,
          child: const Icon(Icons.person_pin, color: Color(0xFFFF6B8A), size: 40),
        ));
      });
    };
  }

  void _startLocation() {
    _posSub = Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        intervalDuration: Duration(seconds: AppConfig.locationUpdateInterval),
      ),
    ).listen((pos) {
      final ll = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _myPos = ll;
        _markers.removeWhere((m) => m.key == const ValueKey('me'));
        _markers.add(Marker(
          key: const ValueKey('me'),
          point: ll,
          width: 40,
          height: 40,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 36),
        ));
      });
      SocketService.sendLocation(pos.latitude, pos.longitude);
      // 首次定位自动移动镜头
      if (_myPos == null) {
        _mapCtrl.move(ll, 15);
      }
    });
  }

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  void _moveToMe() {
    if (_myPos == null) return;
    _mapCtrl.move(_myPos!, 15);
  }

  @override
  void dispose() {
    _posSub?.cancel();
    SocketService.disconnect();
    super.dispose();
  }

  // 腾讯地图瓦片 URL（用你的 Key）
  // 文档：https://lbs.qq.com/webApi/gets/getsGuide/getsTileGuide
  String _tileUrl(int z, int x, int y) {
    final key = AppConfig.tencentMapKey;
    return 'https://rt1.map.gtimg.com/tile?z=$z&x=$x&y=$y&type=vector&styleid=0&offset=0&r=0&version=1&key=$key';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我们在哪 🏠', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_partnerUpdatedAt.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Text(
                  '$_partnerName · $_partnerUpdatedAt',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ),
            ),
        ],
      ),
      body: FlutterMap(
        mapController: _mapCtrl,
        options: MapOptions(
          initialCenter: _myPos ?? const LatLng(39.9042, 116.4074),
          initialZoom: 12,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: AppConfig.tencentMapKey == 'YOUR_TENCENT_MAP_KEY'
                ? 'https://tile.openstreetmap.org/{z}/{x}/{y}.png' // 未填 Key 时用 OSM 兜底
                : 'https://rt1.map.gtimg.com/tile?z={z}&x={x}&y={y}&type=vector&styleid=0&offset=0&r=0&version=1&key=${AppConfig.tencentMapKey}',
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'com.example.couple_locator',
          ),
          MarkerLayer(markers: _markers.toList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        heroTag: 'refresh',
        backgroundColor: Colors.white,
        onPressed: _moveToMe,
        child: const Icon(Icons.my_location, color: Color(0xFFFF6B8A)),
      ),
    );
  }
}
