// lib/screens/profile_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'setup_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _nickname = '';
  String _avatar = '';
  String _coupleCode = '';
  String _partnerName = '';
  bool _loading = false;
  final _nicknameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _nickname = StorageService.nickname ?? '';
      _avatar = StorageService.avatar ?? '';
      _coupleCode = StorageService.coupleCode ?? '';
      _nicknameCtrl.text = _nickname;
      _codeCtrl.text = _coupleCode;
    });
    try {
      final data = await ApiService.getMe();
      setState(() {
        _nickname = data['nickname'] ?? '';
        _avatar = data['avatar'] ?? '';
        _coupleCode = data['coupleCode'] ?? '';
        _partnerName = data['partner']?['nickname'] ?? '';
        _nicknameCtrl.text = _nickname;
        _codeCtrl.text = _coupleCode;
      });
    } catch (_) {}
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (file == null) return;
    setState(() => _loading = true);
    try {
      final url = await ApiService.uploadAvatar(File(file.path));
      await StorageService.updateAvatar(url);
      setState(() { _avatar = url; _loading = false; });
      _showSnack('头像已更新 ✅');
    } catch (_) {
      setState(() => _loading = false);
      _showSnack('头像上传失败');
    }
  }

  Future<void> _saveNickname() async {
    final name = _nicknameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _loading = true);
    try {
      await ApiService.updateProfile(nickname: name);
      await StorageService.updateNickname(name);
      setState(() { _nickname = name; _loading = false; });
      _showSnack('昵称已保存 ✅');
    } catch (_) {
      setState(() => _loading = false);
      _showSnack('保存失败');
    }
  }

  Future<void> _joinCouple() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() => _loading = true);
    try {
      final data = await ApiService.joinCouple(code);
      await StorageService.updateCoupleCode(code);
      setState(() {
        _coupleCode = code;
        _loading = false;
        if (data['paired'] == true) {
          _partnerName = data['partner']['nickname'] ?? '';
        }
      });
      _showSnack(data['paired'] == true ? '配对成功 💕 对方是 $_partnerName' : '配对码已设置，等待对方加入');
    } catch (_) {
      setState(() => _loading = false);
      _showSnack('配对失败，请检查配对码');
    }
  }

  void _showSnack(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的 👤', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFFFF5F7),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // 头像
          GestureDetector(
            onTap: _pickAvatar,
            child: Stack(alignment: Alignment.bottomRight, children: [
              CircleAvatar(
                radius: 52,
                backgroundColor: const Color(0xFFFFD6E2),
                backgroundImage: _avatar.isNotEmpty
                    ? CachedNetworkImageProvider(_avatar) : null,
                child: _avatar.isEmpty
                    ? Text(_nickname.isNotEmpty ? _nickname[0] : '?',
                        style: const TextStyle(fontSize: 36, color: Color(0xFFD63068)))
                    : null,
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                    color: Color(0xFFFF6B8A), shape: BoxShape.circle),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          Text(_nickname, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          if (_partnerName.isNotEmpty)
            Text('💕 与 $_partnerName 配对中', style: const TextStyle(color: Color(0xFFFF6B8A), fontSize: 13)),
          const SizedBox(height: 28),

          // 昵称设置
          _card(children: [
            const _SectionTitle('昵称'),
            Row(children: [
              Expanded(child: TextField(
                controller: _nicknameCtrl,
                decoration: _inputDeco('输入昵称'),
              )),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _loading ? null : _saveNickname,
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B8A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Text('保存'),
              ),
            ]),
          ]),
          const SizedBox(height: 16),

          // 配对码
          _card(children: [
            const _SectionTitle('情侣配对码'),
            const Text('与对方约定一个相同的配对码，两边都输入后即可配对',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextField(
                controller: _codeCtrl,
                decoration: _inputDeco('输入配对码'),
              )),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _loading ? null : _joinCouple,
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B8A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Text('配对'),
              ),
            ]),
          ]),
          const SizedBox(height: 32),

          // 退出
          TextButton(
            onPressed: () async {
              await StorageService.clear();
              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const SetupScreen()), (_) => false);
            },
            child: const Text('退出登录', style: TextStyle(color: Colors.redAccent)),
          ),
        ]),
      ),
    );
  }

  Widget _card({required List<Widget> children}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint, filled: true, fillColor: Colors.grey[100],
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    isDense: true,
  );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
  );
}
