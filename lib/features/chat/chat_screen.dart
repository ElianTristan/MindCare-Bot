import 'package:flutter/material.dart';
import '../../core/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/coach_fab.dart';
import '../../core/avatar/avatar_view.dart';
import '../../core/services/profile_photo_service.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/services/coach_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _fire = FirestoreService();
  final _ctrl = TextEditingController();
  final _scrollController = ScrollController();
  const _coach = const CoachService();
  final _photoService = ProfilePhotoService();
  final _gemini = GeminiCloudService();
  String? _coachBanner;
  bool _hideCoach = false;
  String? _userPhotoPath;

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Cargar foto de perfil (si existe) para mostrar junto a los mensajes propios
    _photoService.loadPath().then((path) {
      if (mounted) setState(() => _userPhotoPath = path);
    });
  }

  Widget _userAvatarSmall(User? user) {
    // 1) Foto local guardada (solo mobile)
    if (!kIsWeb && _userPhotoPath != null && _userPhotoPath!.isNotEmpty) {
      final file = File(_userPhotoPath!);
      if (file.existsSync()) {
        return CircleAvatar(
          radius: 14,
          backgroundImage: FileImage(file),
        );
      }
    }
    // 2) Foto de Firebase Auth
    final url = user?.photoURL;
    if (url != null && url.isNotEmpty) {
      return CircleAvatar(
        radius: 14,
        backgroundImage: NetworkImage(url),
      );
    }
    // 3) Inicial del nombre o ícono
    final initial = (user?.displayName?.isNotEmpty == true)
        ? user!.displayName!.trim().characters.first.toUpperCase()
        : null;
    if (initial != null) {
      return CircleAvatar(
        radius: 14,
        backgroundColor: AppColors.primary.withOpacity(0.15),
        child: Text(initial,
            style: AppTextStyles.caption.copyWith(
                color: AppColors.primary, fontWeight: FontWeight.w600)),
      );
    }
    return CircleAvatar(
      radius: 14,
      backgroundColor: AppColors.primary.withOpacity(0.15),
      child: const Icon(Icons.person, size: 14, color: AppColors.primary),
    );
  }

  void _send() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;

    _ctrl.clear();

    await _fire.sendMessage(user.uid, {
      'text': text,
      'createdAt': DateTime.now(),
      'from': user.uid,
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const AvatarView(size: 32),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MindCare Bot',
                    style: AppTextStyles.title.copyWith(fontSize: 16)),
                Text('En línea',
                    style: AppTextStyles.caption.copyWith(fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Coach banner
          if (!_hideCoach)
            FutureBuilder(
              future: () async {
                final uid = user?.uid;
                if (uid == null) return null;
                final doc = await _fire.getUserDocument(uid);
                final data = doc.data();
                final goals = (data?['goals'] as List?)
                        ?.map((e) => e.toString())
                        .toList() ??
                    <String>[];
                return _coachBanner ??
                    _coach.coachGreeting(name: '', goals: goals);
              }(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox.shrink();
                final text = snapshot.data?.toString();
                if (text == null) return const SizedBox.shrink();
                return Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      bottom:
                          BorderSide(color: AppColors.borderLight, width: 1),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.assistant,
                          color: AppColors.secondary, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(text, style: AppTextStyles.caption)),
                      IconButton(
                        tooltip: 'Ocultar',
                        onPressed: () => setState(() => _hideCoach = true),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                );
              },
            ),
          // Messages list
          Expanded(
            child: user == null
                ? const Center(child: Text('No autenticado'))
                : StreamBuilder(
                    stream: _fire.messagesStream(user.uid),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.chat_bubble_outline,
                                  size: 40,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text('No hay mensajes',
                                  style: AppTextStyles.title),
                              const SizedBox(height: 8),
                              Text(
                                'Envía un mensaje para comenzar',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        );
                      }

                      final docs = snapshot.data!.docs;
                      return ListView.builder(
                        controller: _scrollController,
                        reverse: true,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data = docs[index].data();
                          final text = data['text']?.toString() ?? '';
                          final from = data['from']?.toString() ?? '';
                          final isMe = from == user.uid;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Align(
                              alignment: isMe
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (!isMe) ...[
                                    const AvatarView(size: 28),
                                    const SizedBox(width: 8),
                                  ],
                                  Container(
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width *
                                              0.75,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isMe
                                          ? AppColors.primary
                                          : AppColors.surface,
                                      borderRadius: BorderRadius.only(
                                        topLeft: const Radius.circular(16),
                                        topRight: const Radius.circular(16),
                                        bottomLeft:
                                            Radius.circular(isMe ? 16 : 4),
                                        bottomRight:
                                            Radius.circular(isMe ? 4 : 16),
                                      ),
                                      border: Border.all(
                                        color: isMe
                                            ? Colors.transparent
                                            : AppColors.borderLight,
                                        width: 1,
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                    child: Text(
                                      text,
                                      style: AppTextStyles.body.copyWith(
                                        color: isMe
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (isMe) ...[
                                    const SizedBox(width: 8),
                                    _userAvatarSmall(user),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),

          // Input area
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.borderLight, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      maxLines: null,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Escribe un mensaje...',
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, size: 20),
                      color: Colors.white,
                      onPressed: _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: const CoachFab(),
    );
  }
}
