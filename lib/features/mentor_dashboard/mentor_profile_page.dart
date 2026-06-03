import 'package:flutter/material.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../core/storage/token_storage.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_constants.dart';
import '../login/login_screen.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

class MentorProfilePage extends StatefulWidget {
  const MentorProfilePage({super.key});
  @override
  State<MentorProfilePage> createState() => _MentorProfilePageState();
}

class _MentorProfilePageState extends State<MentorProfilePage> {
  final _client = ApiClient();

  String _name       = '';
  String _email      = '';
  String _university = '';
  String? _profilePicture;
  bool   _isLoading  = true;

  static const _navy = Color(0xFF132440);
  static const _teal = Color(0xFF016178);

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final cached = await TokenStorage.getName();
    if (cached != null && cached.isNotEmpty) {
      setState(() { _name = cached; _isLoading = false; });
    }
    try {
      final res  = await _client.get(ApiConstants.mentorProfile);
      final data = res.data as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _name           = data['name']       ?? _name;
        _email          = data['email']      ?? '';
        _university     = data['university'] ?? '';
        _profilePicture = data['profile_picture'];
        _isLoading      = false;
      });
    } on DioException {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Logout', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
        content: const Text('Apakah Anda yakin ingin keluar?', style: TextStyle(fontFamily: 'Poppins')),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey, fontFamily: 'Poppins')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red, fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try { await _client.post(ApiConstants.logout); } catch (_) {}
    await TokenStorage.clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (r) => false,
    );
  }

  // ── Edit Data Pribadi dialog ──────────────────────────────────────────
  void _showEditDataPribadi() {
    final nameCtrl  = TextEditingController(text: _name);
    final uniCtrl   = TextEditingController(text: _university);
    PlatformFile? selectedImage;
    bool isSaving   = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) {
          final bottom = MediaQuery.of(ctx).viewInsets.bottom;
          return Container(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottom),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(2)),
                )),
                const SizedBox(height: 20),
                const Text('Edit Data Pribadi',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                      fontSize: 16, color: _navy)),
                const SizedBox(height: 20),
                Center(
                  child: GestureDetector(
                    onTap: () async {
                      final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
                      if (result != null && result.files.isNotEmpty) {
                        setSt(() => selectedImage = result.files.first);
                      }
                    },
                    child: Stack(
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFEAF2FF),
                            image: selectedImage != null && selectedImage!.bytes != null
                                ? DecorationImage(image: MemoryImage(selectedImage!.bytes!), fit: BoxFit.cover)
                                : (_profilePicture != null
                                    ? DecorationImage(image: NetworkImage(_profilePicture!), fit: BoxFit.cover)
                                    : null),
                          ),
                          child: (selectedImage == null && _profilePicture == null)
                              ? const Icon(Icons.person, size: 40, color: _teal)
                              : null,
                        ),
                        Positioned(
                          bottom: 0, right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(color: _teal, shape: BoxShape.circle),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _inputField('Nama Lengkap', nameCtrl, Icons.person_outline),
                const SizedBox(height: 14),
                _inputField('Pendidikan', uniCtrl, Icons.school_outlined),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _teal,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: isSaving ? null : () async {
                      setSt(() => isSaving = true);
                      try {
                        FormData formData = FormData.fromMap({
                          'name':       nameCtrl.text.trim(),
                          'university': uniCtrl.text.trim(),
                        });

                        if (selectedImage != null && selectedImage!.bytes != null) {
                          formData.files.add(MapEntry(
                            'profile_picture',
                            MultipartFile.fromBytes(selectedImage!.bytes!, filename: selectedImage!.name),
                          ));
                        }

                        final res = await _client.post(ApiConstants.mentorUpdateProfile, data: formData);
                        final d = res.data as Map<String, dynamic>;
                        if (!mounted) return;
                        setState(() {
                          _name           = d['name']       ?? _name;
                          _university     = d['university'] ?? _university;
                          _profilePicture = d['profile_picture'] ?? _profilePicture;
                        });
                        await TokenStorage.saveUserInfo(
                          role:   await TokenStorage.getRole()   ?? '',
                          name:   _name,
                          userId: await TokenStorage.getUserId() ?? '',
                        );
                        Navigator.of(ctx).pop();
                        _showSnack('Profil berhasil diperbarui');
                      } on DioException catch (e) {
                        setSt(() => isSaving = false);
                        _showSnack(e.response?.data?['message'] ?? 'Gagal menyimpan');
                      }
                    },
                    child: isSaving
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Simpan',
                            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                                color: Colors.white, fontSize: 14)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Ubah Password dialog ──────────────────────────────────────────────
  void _showChangePassword() {
    final newCtrl    = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscNew     = true;
    bool obscConfirm = true;
    bool isSaving    = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) {
          final bottom = MediaQuery.of(ctx).viewInsets.bottom;
          return Container(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottom),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(2)),
                )),
                const SizedBox(height: 20),
                const Text('Ubah Password',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                      fontSize: 16, color: _navy)),
                const SizedBox(height: 20),
                // New password
                TextField(
                  controller: newCtrl,
                  obscureText: obscNew,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Password Baru',
                    labelStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.black45),
                    prefixIcon: const Icon(Icons.lock_outline, color: _teal),
                    suffixIcon: GestureDetector(
                      onTap: () => setSt(() => obscNew = !obscNew),
                      child: Icon(obscNew ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: Colors.black38, size: 20),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _teal, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 14),
                // Confirm password
                TextField(
                  controller: confirmCtrl,
                  obscureText: obscConfirm,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi Password',
                    labelStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.black45),
                    prefixIcon: const Icon(Icons.lock_outline, color: _teal),
                    suffixIcon: GestureDetector(
                      onTap: () => setSt(() => obscConfirm = !obscConfirm),
                      child: Icon(obscConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: Colors.black38, size: 20),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _teal, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _teal,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: isSaving ? null : () async {
                      if (newCtrl.text.trim().length < 8) {
                        _showSnack('Password minimal 8 karakter'); return;
                      }
                      if (newCtrl.text != confirmCtrl.text) {
                        _showSnack('Password tidak cocok'); return;
                      }
                      setSt(() => isSaving = true);
                      try {
                        await _client.put(ApiConstants.mentorUpdateProfile, data: {
                          'password':              newCtrl.text,
                          'password_confirmation': confirmCtrl.text,
                        });
                        if (!mounted) return;
                        Navigator.of(ctx).pop();
                        _showSnack('Password berhasil diubah');
                      } on DioException catch (e) {
                        setSt(() => isSaving = false);
                        _showSnack(e.response?.data?['message'] ?? 'Gagal mengubah password');
                      }
                    },
                    child: isSaving
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Ubah Password',
                            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                                color: Colors.white, fontSize: 14)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, style: const TextStyle(fontFamily: 'Poppins')),
          backgroundColor: _teal, duration: const Duration(seconds: 2)),
    );
  }

  Widget _inputField(String label, TextEditingController ctrl, IconData icon) =>
    TextField(
      controller: ctrl,
      style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.black45),
        prefixIcon: Icon(icon, color: _teal),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _teal, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );

  // ── Build ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    double sx(double v) => v / 402 * screenW;
    double sy(double v) => v / 874 * screenH;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: Stack(
        children: [
          // ── Gradient header ──
          Positioned(
            left: 0, right: 0, top: 0, height: sy(200),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.68, -0.73),
                  end:   Alignment(0.68,  0.73),
                  colors: [_navy, _teal],
                ),
              ),
              child: Image.asset('assets/images/backgroundBaru.png',
                  fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
          ),

          // ── Logo ──
          Positioned(
            left: sx(20), top: sy(55),
            child: Image.asset('assets/images/logoBaru.png',
                width: sx(84), height: sy(28), fit: BoxFit.contain),
          ),

          // ── Logout icon ──
          Positioned(
            right: sx(20), top: sy(56),
            child: GestureDetector(
              onTap: _logout,
              child: Icon(Icons.logout_outlined, size: sx(24), color: Colors.white),
            ),
          ),

          // ── Scrollable body ──
          Positioned(
            left: 0, right: 0, top: sy(99), bottom: sy(80),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(height: sy(16)),

                  // ── Profile card ──
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: sx(20)),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(sx(20)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(sx(20)),
                        boxShadow: const [
                          BoxShadow(color: Color(0x18000000), blurRadius: 12, offset: Offset(0, 4))
                        ],
                      ),
                      child: Row(
                        children: [
                          // Avatar
                          Container(
                            width: sx(64), height: sx(64),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF132440), _teal],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [BoxShadow(
                                color: _teal.withValues(alpha: 0.3),
                                blurRadius: 12, offset: const Offset(0, 4),
                              )],
                            ),
                            child: _profilePicture != null && _profilePicture!.isNotEmpty
                                ? ClipOval(child: Image.network(_profilePicture!, fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(Icons.person, color: Colors.white, size: 32)))
                                : const Icon(Icons.person, color: Colors.white, size: 32),
                          ),
                          SizedBox(width: sx(16)),
                          Expanded(
                            child: _isLoading
                              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Container(width: sx(120), height: 14,
                                    decoration: BoxDecoration(color: const Color(0xFFEAF2FF),
                                        borderRadius: BorderRadius.circular(4))),
                                  SizedBox(height: sy(6)),
                                  Container(width: sx(80), height: 10,
                                    decoration: BoxDecoration(color: const Color(0xFFEAF2FF),
                                        borderRadius: BorderRadius.circular(4))),
                                ])
                              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(_name.isNotEmpty ? _name : 'Mentor',
                                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                                        fontSize: sx(14), color: _navy),
                                    maxLines: 1, overflow: TextOverflow.ellipsis),
                                  if (_email.isNotEmpty) ...[
                                    SizedBox(height: sy(2)),
                                    Text(_email,
                                      style: TextStyle(fontFamily: 'Poppins', fontSize: sx(10),
                                          color: Colors.black45),
                                      maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ],
                                  if (_university.isNotEmpty) ...[
                                    SizedBox(height: sy(2)),
                                    Row(children: [
                                      Icon(Icons.school_outlined, size: sx(11), color: _teal),
                                      SizedBox(width: sx(4)),
                                      Expanded(child: Text(_university,
                                        style: TextStyle(fontFamily: 'Poppins', fontSize: sx(10),
                                            color: _teal),
                                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    ]),
                                  ],
                                ]),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: sy(24)),

                  // ── Section: Pengaturan Akun ──
                  _sectionHeader(sx, 'Pengaturan Akun'),
                  SizedBox(height: sy(8)),
                  _menuCard(sx, sy, [
                    _MenuItem(
                      icon: Icons.person_outline_rounded,
                      label: 'Data Pribadi',
                      subtitle: 'Ubah nama & pendidikan',
                      onTap: _showEditDataPribadi,
                    ),
                    _MenuItem(
                      icon: Icons.lock_outline_rounded,
                      label: 'Ubah Password',
                      subtitle: 'Perbarui password akun',
                      onTap: _showChangePassword,
                    ),
                  ]),

                  SizedBox(height: sy(20)),

                  // ── Section: Lainnya ──
                  _sectionHeader(sx, 'Lainnya'),
                  SizedBox(height: sy(8)),
                  _menuCard(sx, sy, [
                    _MenuItem(
                      icon: Icons.logout_rounded,
                      label: 'Keluar',
                      subtitle: 'Keluar dari akun',
                      onTap: _logout,
                      isDanger: true,
                    ),
                  ]),

                  SizedBox(height: sy(32)),
                ],
              ),
            ),
          ),

          // ── Bottom navbar ──
          AppBottomNavBar(
            activeItem: NavItem.profile,
            onItemTap: (item) {
              if (item != NavItem.profile) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(double Function(double) sx, String label) =>
    Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(24)),
      child: Text(label,
        style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
            fontSize: sx(11), color: Colors.black45, letterSpacing: 0.5)),
    );

  Widget _menuCard(double Function(double) sx, double Function(double) sy,
      List<_MenuItem> items) =>
    Padding(
      padding: EdgeInsets.symmetric(horizontal: sx(20)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(sx(16)),
          boxShadow: const [
            BoxShadow(color: Color(0x12000000), blurRadius: 8, offset: Offset(0, 2))
          ],
        ),
        child: Column(
          children: List.generate(items.length, (i) {
            final item = items[i];
            final isLast = i == items.length - 1;
            return Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(sx(16)),
                  onTap: item.onTap,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: sx(16), vertical: sy(14)),
                    child: Row(children: [
                      Container(
                        width: sx(38), height: sx(38),
                        decoration: BoxDecoration(
                          color: item.isDanger
                              ? Colors.red.withValues(alpha: 0.08)
                              : const Color(0xFFEAF2FF),
                          borderRadius: BorderRadius.circular(sx(10)),
                        ),
                        child: Icon(item.icon,
                            size: sx(18),
                            color: item.isDanger ? Colors.red : _teal),
                      ),
                      SizedBox(width: sx(14)),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.label,
                            style: TextStyle(fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600, fontSize: sx(12),
                                color: item.isDanger ? Colors.red : _navy)),
                          Text(item.subtitle,
                            style: TextStyle(fontFamily: 'Poppins',
                                fontSize: sx(10), color: Colors.black38)),
                        ],
                      )),
                      Icon(Icons.chevron_right_rounded,
                          size: sx(20),
                          color: item.isDanger ? Colors.red.withValues(alpha: 0.5) : Colors.black26),
                    ]),
                  ),
                ),
                if (!isLast)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: sx(16)),
                    child: Container(height: 0.5, color: const Color(0xFFE2E8F0)),
                  ),
              ],
            );
          }),
        ),
      ),
    );
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDanger;
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.isDanger = false,
  });
}
