import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rescate_montana/data/datasources/supabase_datasource.dart';
import 'package:rescate_montana/data/models/chat_message.dart';

class SessionChatController extends ChangeNotifier {
  SessionChatController({
    required this.supabaseDatasource,
    required this.senderRole,
  });

  final SupabaseDatasource supabaseDatasource;
  final String senderRole;

  StreamSubscription<List<ChatMessage>>? _subscription;
  List<ChatMessage> messages = const [];
  String? error;
  bool isSending = false;
  bool _isDisposed = false;

  void start() {
    if (_isDisposed || _subscription != null) return;
    try {
      _subscription = supabaseDatasource.watchMessages().listen(
        (messages) {
          if (_isDisposed) return;
          this.messages = messages;
          error = null;
          notifyListeners();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (_isDisposed) return;
          this.error = 'No se pudo actualizar el chat: $error';
          notifyListeners();
        },
      );
    } catch (error) {
      this.error = 'No se pudo iniciar el chat: $error';
      notifyListeners();
    }
  }

  Future<void> send(String content) async {
    final message = content.trim();
    if (_isDisposed || message.isEmpty || isSending) return;

    isSending = true;
    error = null;
    notifyListeners();
    try {
      await supabaseDatasource.sendMessage(
        senderRole: senderRole,
        content: message,
      );
    } catch (error) {
      if (!_isDisposed) this.error = 'No se pudo enviar el mensaje: $error';
    } finally {
      isSending = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  Future<void> close() async {
    if (_isDisposed) return;
    _isDisposed = true;
    try {
      await _subscription?.cancel();
    } finally {
      _subscription = null;
      super.dispose();
    }
  }
}
