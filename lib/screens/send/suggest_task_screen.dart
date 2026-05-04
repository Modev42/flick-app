import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../services/firestore_service.dart';

class SuggestTaskScreen extends StatefulWidget {
  const SuggestTaskScreen({super.key});

  @override
  State<SuggestTaskScreen> createState() => _SuggestTaskScreenState();
}

class _SuggestTaskScreenState extends State<SuggestTaskScreen> {
  final _textCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _selectedCategory = 'Komedi';
  bool _loading = false;
  bool _success = false;

  final List<Map<String, dynamic>> _categories = [
    {'icon': Icons.sentiment_very_satisfied_rounded, 'label': 'Komedi'},
    {'icon': Icons.palette_rounded, 'label': 'Yaratıcılık'},
    {'icon': Icons.music_note_rounded, 'label': 'Müzik'},
    {'icon': Icons.fitness_center_rounded, 'label': 'Spor'},
    {'icon': Icons.restaurant_rounded, 'label': 'Yemek'},
    {'icon': Icons.psychology_rounded, 'label': 'Zeka'},
    {'icon': Icons.theater_comedy_rounded, 'label': 'Performans'},
    {'icon': Icons.public_rounded, 'label': 'Sosyal'},
  ];

  @override
  void dispose() {
    _textCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Görev açıklamasını gir!'), backgroundColor: AppColors.error),
      );
      return;
    }
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _loading = true);
    try {
      await FirestoreService.suggestTask(
        userId: uid,
        text: text,
        category: _selectedCategory,
        description: _descCtrl.text.trim(),
      );
      setState(() { _loading = false; _success = true; });
    } catch (_) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bir hata oluştu, tekrar dene.'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
        ),
        title: const Text('Görev Öner', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: _success ? _buildSuccess() : _buildForm(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [AppColors.primary.withOpacity(0.15), AppColors.primary.withOpacity(0.05)],
              ),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_rounded, color: AppColors.primary, size: 28),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Fikrini paylaş!', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                      SizedBox(height: 3),
                      Text('Önerilerin onaylanırsa herkes yapabilir 🚀', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Kategori seç
          const Text('KATEGORİ', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((cat) {
              final selected = _selectedCategory == cat['label'];
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = cat['label']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: selected ? AppColors.primary : AppColors.card,
                    border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(cat['icon'] as IconData, color: selected ? Colors.white : AppColors.textSecondary, size: 15),
                      const SizedBox(width: 6),
                      Text(
                        cat['label'],
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Görev metni
          const Text('GÖREV', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
          const SizedBox(height: 10),
          TextField(
            controller: _textCtrl,
            maxLength: 120,
            maxLines: 3,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Örn: 30 saniyede izleyiciyi güldür',
              hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
              filled: true,
              fillColor: AppColors.card,
              counterStyle: const TextStyle(color: AppColors.textMuted),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
              contentPadding: const EdgeInsets.all(14),
            ),
          ),

          const SizedBox(height: 16),

          // Ek açıklama (opsiyonel)
          const Text('EK AÇIKLAMA (İSTEĞE BAĞLI)', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
          const SizedBox(height: 10),
          TextField(
            controller: _descCtrl,
            maxLength: 300,
            maxLines: 3,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Görev hakkında daha fazla detay...',
              hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
              filled: true,
              fillColor: AppColors.card,
              counterStyle: const TextStyle(color: AppColors.textMuted),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
              contentPadding: const EdgeInsets.all(14),
            ),
          ),

          const SizedBox(height: 28),

          // Gönder butonu
          GestureDetector(
            onTap: _loading ? null : _submit,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: _loading
                    ? null
                    : const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
                color: _loading ? AppColors.card : null,
                boxShadow: _loading ? [] : [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4))],
              ),
              child: Center(
                child: _loading
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.send_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text('Öneriyi Gönder', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88, height: 88,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(colors: [AppColors.success.withOpacity(0.2), AppColors.success.withOpacity(0.05)]),
                border: Border.all(color: AppColors.success.withOpacity(0.5)),
              ),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 46),
            ),
            const SizedBox(height: 24),
            const Text('Önerin Alındı! 🎉', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            const Text(
              'Ekibimiz inceleyecek.\nOnaylanırsa Keşfet sayfasında görünecek!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.6),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: AppColors.primary),
                child: const Center(child: Text('Harika!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
