import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/chat_message.dart';
import '../../models/study_group.dart';
import '../../services/firestore_service.dart';
import '../../widgets/state_widgets.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.group});

  final StudyGroup group;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final text = TextEditingController();

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  void _markVisibleMessagesAsRead(
    FirestoreService service,
    String uid,
    List<ChatMessage> messages,
  ) {
    final unreadMessages = messages.where(
      (message) => message.senderId != uid && !message.readBy.contains(uid),
    );
    if (unreadMessages.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      service.markMessagesAsRead(
        groupId: widget.group.groupId,
        uid: uid,
        messages: unreadMessages,
      );
    });
  }

  Future<void> _deleteMessage(
    FirestoreService service,
    ChatMessage message,
  ) async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete message?'),
        content: const Text('This message will be removed from the chat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (delete != true || !mounted) return;

    await service.deleteMessage(
      groupId: widget.group.groupId,
      messageId: message.id,
    );
  }

  Future<void> _deleteReadMessages(
    FirestoreService service,
    List<ChatMessage> messages,
  ) async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete read messages?'),
        content: Text('${messages.length} read message(s) will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (delete != true || !mounted) return;

    await service.deleteMessages(
      groupId: widget.group.groupId,
      messageIds: messages.map((message) => message.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<FirestoreService>();
    final user = FirebaseAuth.instance.currentUser!;
    return Scaffold(
      appBar: AppBar(title: Text(widget.group.title)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: service.messagesStream(widget.group.groupId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const LoadingView();
                final messages = snapshot.data!;
                _markVisibleMessagesAsRead(service, user.uid, messages);
                final readMessages = messages
                    .where(
                      (message) =>
                          message.senderId == user.uid &&
                          message.readBy.any(
                            (readerId) => readerId != user.uid,
                          ),
                    )
                    .toList();
                if (messages.isEmpty) {
                  return const EmptyView(
                    icon: Icons.forum_outlined,
                    title: 'No messages',
                    message: 'Start the conversation with your group.',
                  );
                }
                return Column(
                  children: [
                    if (readMessages.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () =>
                                _deleteReadMessages(service, readMessages),
                            icon: const Icon(Icons.delete_sweep_outlined),
                            label: Text('Delete read (${readMessages.length})'),
                          ),
                        ),
                      ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message = messages[index];
                          final mine = message.senderId == user.uid;
                          final readCount = message.readBy
                              .where((readerId) => readerId != message.senderId)
                              .length;
                          return Align(
                            alignment: mine
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: GestureDetector(
                              onLongPress: mine
                                  ? () => _deleteMessage(service, message)
                                  : null,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                constraints: const BoxConstraints(
                                  maxWidth: 300,
                                ),
                                decoration: BoxDecoration(
                                  color: mine
                                      ? const Color(0xFFEAF4FF)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFFD8E7DF),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: mine
                                      ? CrossAxisAlignment.end
                                      : CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            message.senderName,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        if (mine) ...[
                                          const SizedBox(width: 4),
                                          PopupMenuButton<String>(
                                            tooltip: 'Message options',
                                            padding: EdgeInsets.zero,
                                            icon: const Icon(
                                              Icons.more_vert,
                                              size: 18,
                                            ),
                                            onSelected: (value) {
                                              if (value == 'delete') {
                                                _deleteMessage(
                                                  service,
                                                  message,
                                                );
                                              }
                                            },
                                            itemBuilder: (context) => const [
                                              PopupMenuItem(
                                                value: 'delete',
                                                child: Text('Delete'),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Align(
                                      alignment: mine
                                          ? Alignment.centerRight
                                          : Alignment.centerLeft,
                                      child: Text(message.text),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          DateFormat(
                                            'HH:mm',
                                          ).format(message.createdAt),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                        if (mine) ...[
                                          const SizedBox(width: 6),
                                          Icon(
                                            readCount > 0
                                                ? Icons.done_all
                                                : Icons.check,
                                            size: 16,
                                            color: readCount > 0
                                                ? Theme.of(
                                                    context,
                                                  ).colorScheme.primary
                                                : Theme.of(
                                                    context,
                                                  ).textTheme.bodySmall?.color,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            readCount > 0 ? 'Read' : 'Sent',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (!mine &&
                                        message.readBy.contains(user.uid)) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'Read',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: text,
                      decoration: const InputDecoration(hintText: 'Message'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () async {
                      if (text.text.trim().isEmpty) return;
                      await service.sendMessage(
                        groupId: widget.group.groupId,
                        senderId: user.uid,
                        senderName: user.displayName ?? user.email ?? 'Student',
                        text: text.text,
                      );
                      text.clear();
                    },
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
