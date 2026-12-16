import 'package:material_ui/material_ui.dart';
import 'package:rescate_montana/core/theme/app_theme.dart';
import 'package:rescate_montana/features/chat/application/session_chat_controller.dart';

class SessionChatPanel extends StatefulWidget {
  const SessionChatPanel({super.key, required this.controller});

  final SessionChatController controller;

  @override
  State<SessionChatPanel> createState() => _SessionChatPanelState();
}

class _SessionChatPanelState extends State<SessionChatPanel> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = _messageController.text;
    await widget.controller.send(message);
    if (widget.controller.error == null) _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Chat',
                      style: TextStyle(
                        color: AppTheme.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar chat',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: widget.controller,
                  builder: (context, _) {
                    if (widget.controller.messages.isEmpty &&
                        widget.controller.error == null) {
                      return const Center(child: Text('Aún no hay mensajes.'));
                    }

                    return ListView(
                      reverse: true,
                      children: [
                        ...widget.controller.messages.reversed.map(
                          (message) => _MessageBubble(
                            content: message.content,
                            senderRole: message.senderRole,
                            isSystem: message.messageType == 'system',
                            isOwnMessage:
                                message.senderRole ==
                                widget.controller.senderRole,
                          ),
                        ),
                        if (widget.controller.error case final error?)
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              error,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Escribe un mensaje…',
                        filled: true,
                        fillColor: AppTheme.canvas,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedBuilder(
                    animation: widget.controller,
                    builder: (context, _) => IconButton.filled(
                      onPressed: widget.controller.isSending ? null : _send,
                      tooltip: 'Enviar mensaje',
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.content,
    required this.senderRole,
    required this.isSystem,
    required this.isOwnMessage,
  });

  final String content;
  final String senderRole;
  final bool isSystem;
  final bool isOwnMessage;

  @override
  Widget build(BuildContext context) {
    if (isSystem) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 7),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.amber.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            content,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.ink,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: isOwnMessage ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isOwnMessage ? AppTheme.forest : AppTheme.paleGreen,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              senderRole,
              style: TextStyle(
                color: isOwnMessage
                    ? Colors.white.withValues(alpha: 0.72)
                    : AppTheme.pine,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              content,
              style: TextStyle(
                color: isOwnMessage ? Colors.white : AppTheme.ink,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
