import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../core/theme/app_colors.dart';
import '../services/storage_service.dart';

class UploadScreen extends StatefulWidget {
  final Map<String, dynamic> task;
  const UploadScreen({super.key, required this.task});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  Uint8List? _videoBytes;
  String? _videoName;
  bool _uploading = false;
  bool _uploaded = false;
  double _progress = 0;

  void _pickVideo() async {
    final picker = ImagePicker();
    final video = await picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      final bytes = await video.readAsBytes();
      setState(() {
        _videoBytes = bytes;
        _videoName = video.name;
      });
    }
  }

  void _upload() async {
    if (_videoBytes == null) return;
    setState(() { _uploading = true; _progress = 0; });

    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 200));
      setState(() => _progress = i / 10);
    }

    final url = await StorageService.uploadVideo(
      videoBytes: _videoBytes!,
      fileName: _videoName ?? '${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    if (url != null) {
      await StorageService.createFlick(
        videoUrl: url,
        taskId: widget.task['id'] ?? '',
        taskText: widget.task['text'] ?? '',
        category: widget.task['category'] ?? '',
        emoji: widget.task['emoji'] ?? '',
      );
      setState(() { _uploaded = true; _uploading = false; });
    } else {
      setState(() => _uploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yükleme başarısız, tekrar dene!'), backgroundColor: AppColors.error),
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
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
        ),
        title: const Text('Video Yükle', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: _uploaded ? _buildSuccess() : _buildForm(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Görev kutusu
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppColors.primary.withOpacity(0.1),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.primary.withOpacity(0.2),
                  ),
                  child: const Icon(Icons.bolt_rounded, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Görevin', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1)),
                      const SizedBox(height: 4),
                      Text(
                        widget.task['text'] ?? '',
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const Text('Videonı seç', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Görevi tamamladığın videoyu galerinden seç', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 14),

          // Video seç kutusu
          GestureDetector(
            onTap: _uploading ? null : _pickVideo,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppColors.card,
                border: Border.all(
                  color: _videoBytes != null ? AppColors.primary : AppColors.border,
                  width: _videoBytes != null ? 1.5 : 1,
                ),
              ),
              child: _videoBytes != null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: AppColors.primary.withOpacity(0.15),
                          ),
                          child: const Icon(Icons.video_file_rounded, color: AppColors.primary, size: 30),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _videoName ?? 'Video seçildi',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        const Text('Değiştirmek için tekrar tıkla', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: AppColors.card2,
                          ),
                          child: const Icon(Icons.add_rounded, color: AppColors.textMuted, size: 30),
                        ),
                        const SizedBox(height: 12),
                        const Text('Video seçmek için tıkla', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 6),
                        const Text('MP4, MOV desteklenir', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 24),

          // Progress
          if (_uploading) ...[
            Row(
              children: [
                const Icon(Icons.upload_rounded, color: AppColors.primary, size: 16),
                const SizedBox(width: 8),
                const Text('Yükleniyor...', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                const Spacer(),
                Text('${(_progress * 100).toInt()}%', style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _progress,
                backgroundColor: AppColors.card2,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Yükle butonu
          GestureDetector(
            onTap: _videoBytes != null && !_uploading ? _upload : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: _videoBytes != null && !_uploading ? AppColors.primary : AppColors.card,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.rocket_launch_rounded,
                    color: _videoBytes != null && !_uploading ? Colors.white : AppColors.textMuted,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _uploading ? 'Yükleniyor...' : 'Yayınla',
                    style: TextStyle(
                      color: _videoBytes != null && !_uploading ? Colors.white : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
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
            const Text('Yayında!', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              'Videon feed\'de yayınlandı.\nHerkes görebilir!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () => Navigator.pop(context),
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
                    Icon(Icons.home_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('Ana Sayfaya Dön', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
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