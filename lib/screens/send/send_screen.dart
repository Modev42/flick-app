import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common/xp_toast.dart';
import '../upload_screen.dart';

class SendScreen extends StatefulWidget {
  const SendScreen({super.key});

  @override
  State<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends State<SendScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedTask;
  final _usernameCtrl = TextEditingController();
  bool _sending = false;
  String _errorMsg = '';
  bool _sent = false;
  List<Map<String, dynamic>> _tasks = [];
  bool _loadingTasks = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTasks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _usernameCtrl.dispose();
    super.dispose();
  }

  void _loadTasks() async {
    final tasks = await FirestoreService.getTasks();
    setState(() {
      _tasks = tasks;
      _loadingTasks = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Görev', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          indicatorWeight: 2,
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'Görev At'),
            Tab(text: 'Videomu Yükle'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _sent ? _buildSuccess() : _buildSendForm(),
          _buildUploadTab(),
        ],
      ),
    );
  }

  Widget _buildSendForm() {
    return _loadingTasks
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kime
                const Text('Kime göndermek istiyorsun?', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Kullanıcı adını gir', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 12),
                TextField(
                  controller: _usernameCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: '@kullanici_adi',
                    hintStyle: const TextStyle(color: AppColors.textMuted),
                    prefixIcon: const Icon(Icons.alternate_email_rounded, color: AppColors.textMuted, size: 20),
                    filled: true,
                    fillColor: AppColors.card,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),

                if (_errorMsg.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 14),
                      const SizedBox(width: 6),
                      Text(_errorMsg, style: const TextStyle(color: AppColors.error, fontSize: 12)),
                    ],
                  ),
                ],

                const SizedBox(height: 24),

                const Text('Bir görev seç', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Arkadaşına göndermek istediğin görevi seç', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 12),

                Column(
                  children: _tasks.map((task) {
                    final isSelected = _selectedTask == task['id'];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTask == task['id'] ? _selectedTask = null : _selectedTask = task['id']),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.card,
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: isSelected ? AppColors.primary.withOpacity(0.2) : AppColors.card2,
                              ),
                              child: Icon(
                                Icons.bolt_rounded,
                                color: isSelected ? AppColors.primary : AppColors.textMuted,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task['category'] ?? '',
                                    style: TextStyle(
                                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    task['text'] ?? '',
                                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600, height: 1.3),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.people_outline_rounded, color: AppColors.textMuted, size: 12),
                                      const SizedBox(width: 4),
                                      Text('${task['completionCount'] ?? 0} kez yapıldı', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 22),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                // Gönder butonu
                GestureDetector(
                  onTap: _selectedTask != null && !_sending ? () async {
                    if (_usernameCtrl.text.isEmpty) {
                      setState(() => _errorMsg = 'Kullanıcı adı gir!');
                      return;
                    }
                    setState(() { _sending = true; _errorMsg = ''; });
                    try {
                      final uid = FirebaseAuth.instance.currentUser!.uid;
                      final task = _tasks.firstWhere((t) => t['id'] == _selectedTask);
                      await FirestoreService.sendFlick(
                        fromUserId: uid,
                        toUsername: _usernameCtrl.text.trim(),
                        taskId: task['id'] ?? '',
                        taskText: task['text'] ?? '',
                      );
                      // XP toast göster
                      if (context.mounted) {
                        XpToast.show(context, xpAmount: 50);
                      }
                      setState(() { _sent = true; _sending = false; });
                    } catch (e) {
                      setState(() { _sending = false; _errorMsg = 'Kullanıcı bulunamadı!'; });
                    }
                  } : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: _selectedTask != null ? AppColors.primary : AppColors.card,
                    ),
                    child: Center(
                      child: _sending
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.send_rounded, color: _selectedTask != null ? Colors.white : AppColors.textMuted, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'Görevi Gönder',
                                  style: TextStyle(
                                    color: _selectedTask != null ? Colors.white : AppColors.textMuted,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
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
    final task = _tasks.isNotEmpty && _selectedTask != null
        ? _tasks.firstWhere((t) => t['id'] == _selectedTask, orElse: () => _tasks.first)
        : <String, dynamic>{};

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.primary.withOpacity(0.15),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 44),
            ),
            const SizedBox(height: 20),
            const Text('Görev Gönderildi!', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              'Arkadaşın tamamladığında seni haberdar edeceğiz.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => UploadScreen(task: task)),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.primary,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.video_call_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('Videomu Yükle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => setState(() { _sent = false; _selectedTask = null; }),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.card,
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('Yeni Görev At', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.primary.withOpacity(0.15),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: const Icon(Icons.video_call_rounded, color: AppColors.primary, size: 44),
            ),
            const SizedBox(height: 20),
            const Text('Videounu Yükle', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text(
              'Tamamladığın görevi videoya çek ve topluluğunla paylaş.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () {
                if (_tasks.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => UploadScreen(task: _tasks.first)),
                  );
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: AppColors.primary,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.upload_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('Video Seç ve Yükle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}