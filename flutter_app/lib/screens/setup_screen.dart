// lib/screens/setup_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'home_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _nicknameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  bool _loading = false;
  int _step = 0; // 0=填昵称 1=填配对码

  Future<void> _register() async {
    final name = _nicknameCtrl.text.trim();
    if (name.isEmpty) return _showErr('请输入昵称');
    setState(() => _loading = true);
    try {
      final data = await ApiService.register(name);
      await StorageService.saveUser(
        token: data['token'],
        uid: data['uid'],
        nickname: data['nickname'],
      );
      setState(() { _step = 1; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
      _showErr('注册失败，请检查网络');
    }
  }

  Future<void> _joinCouple() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return _showErr('请输入配对码');
    setState(() => _loading = true);
    try {
      final data = await ApiService.joinCouple(code);
      await StorageService.updateCoupleCode(code);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()));
    } catch (e) {
      setState(() => _loading = false);
      _showErr('配对失败，请检查配对码');
    }
  }

  void _showErr(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE0E8), Color(0xFFFFF0F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('💕', style: TextStyle(fontSize: 72)),
                const SizedBox(height: 16),
                const Text('我们在哪',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
                        color: Color(0xFFD63068))),
                const SizedBox(height: 8),
                Text(_step == 0 ? '告诉对方你是谁' : '输入你们的情侣配对码',
                    style: TextStyle(color: Colors.grey[600], fontSize: 15)),
                const SizedBox(height: 48),

                if (_step == 0) ...[
                  _buildTextField(_nicknameCtrl, '你的昵称', Icons.person_outline),
                  const SizedBox(height: 24),
                  _buildButton('开始 →', _loading ? null : _register),
                ] else ...[
                  _buildTextField(_codeCtrl, '情侣配对码（与对方商量一个）', Icons.favorite_outline),
                  const SizedBox(height: 24),
                  _buildButton('配对 💕', _loading ? null : _joinCouple),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const HomeScreen())),
                    child: const Text('暂时跳过，稍后配对'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, IconData icon) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFFFF6B8A)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      ),
    );
  }

  Widget _buildButton(String label, VoidCallback? onTap) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF6B8A),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: _loading
            ? const SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
