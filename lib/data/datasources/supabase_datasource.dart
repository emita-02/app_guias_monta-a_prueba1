import 'package:rescate_montana/data/models/chat_message.dart';
import 'package:rescate_montana/data/models/device_location.dart';
import 'package:rescate_montana/data/models/fall_event.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseDatasource {
  const SupabaseDatasource(this._client);

  final SupabaseClient _client;

  Future<void> checkConnection() async {
    await _client.from('locations').select().limit(1);
  }

  Future<void> saveLocation({required DeviceLocation location}) async {
    await _client.from('locations').insert({
      'latitude': location.latitude,
      'longitude': location.longitude,
      'accuracy_m': location.accuracyMeters,
    });
  }

  Stream<List<DeviceLocation>> watchLocations() {
    return _client
        .from('locations')
        .stream(primaryKey: ['id'])
        .order('recorded_at', ascending: true)
        .map(
          (rows) => rows
              .map(
                (row) => DeviceLocation(
                  latitude: (row['latitude'] as num).toDouble(),
                  longitude: (row['longitude'] as num).toDouble(),
                  accuracyMeters: (row['accuracy_m'] as num?)?.toDouble(),
                ),
              )
              .toList(growable: false),
        );
  }

  Future<void> recordFallEvent({
    required double? latitude,
    required double? longitude,
    required double acceleration,
    required String status,
  }) async {
    await _client.from('fall_events').insert({
      'latitude': latitude,
      'longitude': longitude,
      'acceleration': acceleration,
      'status': status,
    });
  }

  Stream<List<FallEvent>> watchFallEvents() {
    return _client
        .from('fall_events')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(FallEvent.fromJson).toList(growable: false));
  }

  Future<void> sendMessage({
    required String senderRole,
    required String content,
    String messageType = 'user',
  }) async {
    await _client.from('messages').insert({
      'sender_role': senderRole,
      'message_type': messageType,
      'content': content,
    });
  }

  Stream<List<ChatMessage>> watchMessages() {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true)
        .map((rows) => rows.map(ChatMessage.fromJson).toList(growable: false));
  }
}
