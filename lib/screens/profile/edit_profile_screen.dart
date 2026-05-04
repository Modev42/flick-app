import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';

/// Tam ekran profil düzenleme ekranı
class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  final VoidCallback onSaved;

  const EditProfileScreen({
    super.key,
    required this.userData,
    required this.onSaved,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  late TextEditingController _displayNameCtrl;
  late TextEditingController _bioCtrl;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  Uint8List? _selectedImageBytes;
  String? _currentPhotoUrl;
  bool _saving = false;
  bool _uploadingPhoto = false;
  String? _errorMsg;
  bool _hasChanges = false;

  // Biyografi karakter sayacı
  int get _bioLength => _bioCtrl.text.length;
  static const int _maxBio = 150;

  @override
  void initState() {
    super.initState();
    _displayNameCtrl = TextEditingController(
      text: widget.userData['displayName'] ?? widget.userData['username'] ?? '',
    );
    _bioCtrl = TextEditingController(
      text: widget.userData['bio'] ?? '',
    );
    _currentPhotoUrl = widget.userData['photoUrl'] as String?;

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();

    // Değişiklik takibi
    _displayNameCtrl.addListener(_onChanged);
    _bioCtrl.addListener(_onChanged);
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _bioCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  void _onChanged() {
    final nameChanged = _displayNameCtrl.text !=
        (widget.userData['displayName'] ?? widget.userData['username'] ?? '');
    final bioChanged = _bioCtrl.text != (widget.userData['bio'] ?? '');
    final hasChange = nameChanged || bioChanged || _selectedImageBytes != null;
    if (hasChange != _hasChanges) {
      setState(() => _hasChanges = hasChange);
    }
  }

  // ─── Avatar Seçimi ───────────────────────────────────────────────

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
        _hasChanges = true;
      });
    } catch (e) {
      _showError('Fotoğraf seçilemedi: $e');
    }
  }

  void _showAvatarPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _AvatarPickerSheet(
        onGallery: () {
          Navigator.pop(context);
          _pickImage(ImageSource.gallery);
        },
        onCamera: () {
          Navigator.pop(context);
          _pickImage(ImageSource.camera);
        },
        onRemove: _currentPhotoUrl != null || _selectedImageBytes != null
            ? () {
                Navigator.pop(context);
                setState(() {
                  _selectedImageBytes = null;
                  _currentPhotoUrl = null;
                  _hasChanges = true;
                });
              }
            : null,
      ),
    );
  }

  // ─── Kaydet ───────────────────────────────────────────────────────

  Future<void> _save() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final displayName = _displayNameCtrl.text.trim();
    if (displayName.isEmpty) {
      _showError('İsim boş bırakılamaz');
      return;
    }

    setState(() { _saving = true; _errorMsg = null; });

    try {
      String? newPhotoUrl = _currentPhotoUrl;

      // Avatar yükle
      if (_selectedImageBytes != null) {
        setState(() => _uploadingPhoto = true);
        newPhotoUrl = await StorageService.uploadAvatar(
          imageBytes: _selectedImageBytes!,
        );
        setState(() => _uploadingPhoto = false);
      }

      // Profil güncelle
      await FirestoreService.updateProfile(
        uid: uid,
        bio: _bioCtrl.text.trim(),
        displayName: displayName,
        photoUrl: newPhotoUrl,
      );

      widget.onSaved();

      if (mounted) {
        _showSuccess('Profil güncellendi ✓');
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _uploadingPhoto = false);
      _showError('Bir hata oluştu, tekrar dene');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String msg) {
    setState(() => _errorMsg = msg);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _errorMsg = null);
    });
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
            const SizedBox(width: 8),
            Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
        backgroundColor: const Color(0xFF1A1A1A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final username = widget.userData['username'] ?? 'kullanici';
    final avatarLetter = username.isNotEmpty ? username[0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar bölümü
              _buildAvatarSection(avatarLetter),

              const SizedBox(height: 32),

              // Form alanları
              _buildFormFields(),

              const SizedBox(height: 16),

              // Hata mesajı
              if (_errorMsg != null) _buildErrorBanner(),

              const SizedBox(height: 24),

              // Kaydet butonu
              _buildSaveButton(),

              const SizedBox(height: 32),

              // İpuçları
              _buildTips(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: GestureDetector(
        onTap: () {
          if (_hasChanges) {
            _showDiscardDialog();
          } else {
            Navigator.pop(context);
          }
        },
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
        ),
      ),
      title: const Text(
        'Profili Düzenle',
        style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
      ),
      actions: [
        if (_hasChanges && !_saving)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _save,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Text(
                  'Kaydet',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAvatarSection(String avatarLetter) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 24),
          GestureDetector(
            onTap: _showAvatarPicker,
            child: Stack(
              children: [
                // Avatar
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.5),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: _buildAvatarContent(avatarLetter),
                  ),
                ),

                // Kamera ikonu (sağ alt)
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      border: Border.all(color: AppColors.background, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.4),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                ),

                // Yükleniyor overlay
                if (_uploadingPhoto)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.6),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 2.5,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          GestureDetector(
            onTap: _showAvatarPicker,
            child: Text(
              'Fotoğrafı Değiştir',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            'JPG veya PNG · En fazla 5 MB',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarContent(String letter) {
    // Yeni seçilen fotoğraf
    if (_selectedImageBytes != null) {
      return Image.memory(
        _selectedImageBytes!,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
      );
    }
    // Mevcut fotoğraf (URL)
    if (_currentPhotoUrl != null && _currentPhotoUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: _currentPhotoUrl!,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        placeholder: (_, __) => Center(
          child: Text(
            letter,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        errorWidget: (_, __, ___) => Center(
          child: Text(
            letter,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }
    // Harf avatar
    return Center(
      child: Text(
        letter,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 36,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── İsim ───
        _fieldLabel('İsim / Takma Ad'),
        const SizedBox(height: 8),
        _buildTextField(
          controller: _displayNameCtrl,
          hint: 'Adını gir...',
          icon: Icons.person_outline_rounded,
          maxLength: 40,
          maxLines: 1,
        ),

        const SizedBox(height: 20),

        // ─── Kullanıcı adı (salt okunur) ───
        _fieldLabel('Kullanıcı Adı'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: AppColors.card2,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(Icons.alternate_email_rounded, color: AppColors.textMuted, size: 20),
              const SizedBox(width: 12),
              Text(
                widget.userData['username'] ?? '',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.border,
                ),
                child: const Text(
                  'Değiştirilemez',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ─── Biyografi ───
        Row(
          children: [
            _fieldLabel('Biyografi'),
            const Spacer(),
            Text(
              '$_bioLength/$_maxBio',
              style: TextStyle(
                color: _bioLength > _maxBio * 0.9 ? AppColors.warning : AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildTextField(
          controller: _bioCtrl,
          hint: 'Kendini tanıt, yeteneklerinden bahset...',
          icon: Icons.edit_note_rounded,
          maxLength: _maxBio,
          maxLines: 5,
          minLines: 3,
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required int maxLength,
    required int maxLines,
    int minLines = 1,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
      maxLength: maxLength,
      maxLines: maxLines,
      minLines: minLines,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 12, right: 8),
          child: Icon(icon, color: AppColors.textMuted, size: 20),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        filled: true,
        fillColor: AppColors.card,
        counterStyle: const TextStyle(color: Colors.transparent, fontSize: 0),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildErrorBanner() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.error.withOpacity(0.1),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMsg!,
              style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return GestureDetector(
      onTap: _hasChanges && !_saving ? _save : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: _hasChanges && !_saving
              ? const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : LinearGradient(
                  colors: [AppColors.card, AppColors.card],
                ),
          boxShadow: _hasChanges && !_saving
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: _saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_rounded,
                      color: _hasChanges ? Colors.white : AppColors.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Değişiklikleri Kaydet',
                      style: TextStyle(
                        color: _hasChanges ? Colors.white : AppColors.textMuted,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildTips() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: AppColors.warning, size: 16),
              SizedBox(width: 6),
              Text(
                'İpuçları',
                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _tipRow('🖼', 'Fotoğraf eklemek profilini %3x daha ilgi çekici yapar'),
          _tipRow('✍️', 'Biyografinde yeteneklerini ve ilgi alanlarını belirt'),
          _tipRow('🔗', 'Profil linkin paylaşılabilir ve tekil'),
        ],
      ),
    );
  }

  Widget _tipRow(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  void _showDiscardDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Değişiklikleri Sil?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: const Text(
          'Kaydedilmemiş değişiklikler kaybolacak.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Devam Et', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Sil', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ─── Avatar Seçim Bottom Sheet ────────────────────────────────────────────

class _AvatarPickerSheet extends StatelessWidget {
  final VoidCallback onGallery;
  final VoidCallback onCamera;
  final VoidCallback? onRemove;

  const _AvatarPickerSheet({
    required this.onGallery,
    required this.onCamera,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tutamaç
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            const Text(
              'Profil Fotoğrafı',
              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Yeni fotoğraf seçin veya kaldırın',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),

            // Galeri
            _sheetOption(
              icon: Icons.photo_library_rounded,
              label: 'Galeriden Seç',
              color: AppColors.primary,
              onTap: onGallery,
            ),
            const SizedBox(height: 10),

            // Kamera
            _sheetOption(
              icon: Icons.camera_alt_rounded,
              label: 'Kamera ile Çek',
              color: AppColors.primary,
              onTap: onCamera,
            ),

            // Kaldır (varsa)
            if (onRemove != null) ...[
              const SizedBox(height: 10),
              _sheetOption(
                icon: Icons.delete_outline_rounded,
                label: 'Fotoğrafı Kaldır',
                color: AppColors.error,
                onTap: onRemove!,
                subtle: true,
              ),
            ],

            const SizedBox(height: 10),

            // İptal
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.white.withOpacity(0.06),
                ),
                child: const Center(
                  child: Text(
                    'İptal',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget _sheetOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool subtle = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: subtle ? color.withOpacity(0.07) : color.withOpacity(0.12),
          border: Border.all(
            color: color.withOpacity(subtle ? 0.2 : 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                color: subtle ? color : Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
