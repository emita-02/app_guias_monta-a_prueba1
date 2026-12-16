import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseDatasource {
  const SupabaseDatasource(this._client);

  final SupabaseClient _client;

  Future<void> checkConnection() async {
    await _client.from('locations').select().limit(1);
  }
}
