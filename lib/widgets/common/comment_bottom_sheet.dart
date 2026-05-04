import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../services/firestore_service.dart';

class CommentBottomSheet extends StatefulWidget {
  final String taskId;
  final String taskText;

  const CommentBottomSheet({
    super.key,
    required this.taskId,
    required this.taskText,
  });

  static Future<void> show(
    BuildContext context, {
    required String taskId,
    required String taskText,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => CommentBottomSheet(taskId: taskId, taskText: taskText),
    );
  }

  @override
  State<CommentBottomSheet> createState() => _CommentBottomSheetState();
}

class _CommentBottomSheetState extends State<CommentBottomSheet>
    with SingleTickerProviderStateMixin {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final FocusNode _focusNode = FocusNode();
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  bool _sending = false;
  List<Map<String, dynamic>> _comments = [];
  bool _loading = true;
  String? _replyTo; // username being replied to
  String? _replyToId;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    _loadComments();
  }

  Future<void> _loadComments() async {
    final list = await FirestoreService.getComments(widget.taskId);
    if (mounted) {
      setState(() {
        _comments = list;
        _loading = false;
      });
    }
  }

  Future<void> _sendComment() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _sending = true);

    await FirestoreService.addComment(
      taskId: widget.taskId,
      userId: uid,
      text: text,
      replyToId: _replyToId,
    );

    _ctrl.clear();
    setState(() {
      _sending = false;
      _replyTo = null;
      _replyToId = null;
    });

    await _loadComments();

    // En alta kaydır
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _likeComment(String commentId, bool isLiked) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirestoreService.likeComment(
      taskId: widget.taskId,
      commentId: commentId,
      userId: uid,
      isLiked: isLiked,
    );
    await _loadComments();
  }

  void _setReply(String username, String commentId) {
    setState(() {
      _replyTo = username;
      _replyToId = commentId;
    });
    _focusNode.requestFocus();
  }

  void _clearReply() {
    setState(() {
      _replyTo = null;
      _replyToId = null;
    });
  }

  String _formatTime(dynamic ts) {
    if (ts == null) return '';
    DateTime? dt;
    try {
      if (ts is DateTime) {
        dt = ts;
      } else {
        dt = (ts as dynamic).toDate();
      }
    } catch (_) {
      return '';
    }
    final diff = DateTime.now().difference(dt!);
    if (diff.inSeconds < 60) return 'şimdi';
    if (diff.inMinutes < 60) return '${diff.inMinutes}dk';
    if (diff.inHours < 24) return '${diff.inHours}s';
    if (diff.inDays < 7) return '${diff.inDays}g';
    return '${(diff.inDays / 7).floor()}hf';
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    _focusNode.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final screenH = MediaQuery.of(context).size.height;

    return FadeTransition(
      opacity: _fadeAnim,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Container(
          height: screenH * 0.78,
          decoration: BoxDecoration(
            color: const Color(0xFF0D0D0D),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: AppColors.border.withOpacity(0.4),
              width: 0.5,
            ),
          ),
          child: Column(
            children: [
              // Üst kenar rengi (mor vurgu)
              Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.border.withOpacity(0.3),
                      AppColors.primary.withOpacity(0.5),
                      AppColors.border.withOpacity(0.3),
                    ],
                  ),
                ),
              ),

              // Tutamaç
              _buildHandle(),

              // Başlık
              _buildHeader(),

              // Görev önizleme
              _buildTaskPreview(),

              // Ayırıcı
              Divider(color: AppColors.border.withOpacity(0.4), height: 1),

              // Yorumlar listesi
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2,
                        ),
                      )
                    : _comments.isEmpty
                        ? _buildEmptyState()
                        : _buildCommentList(),
              ),

              // Yanıt bar
              if (_replyTo != null) _buildReplyBar(),

              // Input alanı
              _buildInput(bottomPadding),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.chat_bubble_rounded, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          const Text(
            'Yorumlar',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${_comments.length}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.card2,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskPreview() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt_rounded, color: AppColors.primary, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.taskText,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary, size: 36),
          ),
          const SizedBox(height: 16),
          const Text(
            'Henüz yorum yok',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'İlk yorumu sen yap!',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentList() {
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _comments.length,
      itemBuilder: (ctx, i) => _buildCommentTile(_comments[i]),
    );
  }

  Widget _buildCommentTile(Map<String, dynamic> comment) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final likedBy = List<String>.from(comment['likedBy'] ?? []);
    final isLiked = uid != null && likedBy.contains(uid);
    final likeCount = comment['likeCount'] ?? 0;
    final username = comment['username'] ?? comment['userId'] ?? 'kullanıcı';
    final isReply = comment['replyToId'] != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: 16,
        left: isReply ? 36.0 : 0.0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: isReply ? 28 : 34,
            height: isReply ? 28 : 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.8),
                  AppColors.primaryDark,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Text(
                (username.isNotEmpty ? username[0] : 'U').toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: isReply ? 11 : 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // İçerik
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kullanıcı adı + zaman
                Row(
                  children: [
                    Text(
                      '@$username',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatTime(comment['createdAt']),
                      style: const TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // Yorum metni
                Text(
                  comment['text'] ?? '',
                  style: const TextStyle(
                    color: Color(0xDEFFFFFF),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 8),

                // Aksiyonlar
                Row(
                  children: [
                    // Yanıtla
                    GestureDetector(
                      onTap: () => _setReply(username, comment['id']),
                      child: const Text(
                        'Yanıtla',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),

                    // Beğen
                    GestureDetector(
                      onTap: () => _likeComment(comment['id'], !isLiked),
                      child: Row(
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              key: ValueKey(isLiked),
                              color: isLiked ? AppColors.heart : Colors.white38,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            likeCount > 0 ? '$likeCount' : '',
                            style: TextStyle(
                              color: isLiked ? AppColors.heart : Colors.white38,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        border: Border(top: BorderSide(color: AppColors.primary.withOpacity(0.2))),
      ),
      child: Row(
        children: [
          const Icon(Icons.reply_rounded, color: AppColors.primary, size: 16),
          const SizedBox(width: 6),
          Text(
            '@$_replyTo yanıtlanıyor',
            style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _clearReply,
            child: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildInput(double bottomPadding) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomPadding),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        border: Border(top: BorderSide(color: AppColors.border.withOpacity(0.5))),
      ),
      child: Row(
        children: [
          // Avatar küçük
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primary.withOpacity(0.8), AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              child: Icon(Icons.person_rounded, color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 10),

          // Metin alanı
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.card2,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _ctrl,
                focusNode: _focusNode,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                maxLines: 4,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: _replyTo != null
                      ? '@$_replyTo\'ya yanıtla...'
                      : 'Yorum yaz...',
                  hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
                onSubmitted: (_) => _sendComment(),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Gönder butonu
          GestureDetector(
            onTap: _sending ? null : _sendComment,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: _sending
                      ? [Colors.white12, Colors.white12]
                      : [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: _sending
                    ? []
                    : [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: _sending
                  ? const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      ),
                    )
                  : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
