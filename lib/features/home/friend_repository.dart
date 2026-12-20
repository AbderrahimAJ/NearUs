import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/anonymous_auth_repository.dart';

final friendRepositoryProvider = Provider<FriendRepository>((ref) {
  return FriendRepository(ref.watch(supabaseClientProvider));
});

class FriendRepository {
  const FriendRepository(this._client);

  final SupabaseClient? _client;

  SupabaseClient get _db {
    final client = _client;
    if (client == null || client.auth.currentUser == null) {
      throw StateError('Your NearUs session is not available. Please sign in again.');
    }
    return client;
  }

  Future<String> getMyInviteCode() async {
    final user = _db.auth.currentUser!;
    final row = await _db
        .from('profiles')
        .select('invite_code')
        .eq('id', user.id)
        .single();
    return row['invite_code'] as String;
  }

  Future<List<Map<String, dynamic>>> getFriends() async {
    final result = await _db.rpc('get_my_friends');
    return _rows(result);
  }

  Future<List<Map<String, dynamic>>> getIncomingRequests() async {
    final result = await _db.rpc('get_my_incoming_requests');
    return _rows(result);
  }

  Future<String> sendRequest(String code) async {
    final result = await _db.rpc(
      'send_friend_request',
      params: {'p_invite_code': code.trim().toUpperCase()},
    );
    final rows = _rows(result);
    if (rows.isEmpty) return 'Invitation sent.';
    return 'Invitation sent to ${rows.first['recipient_name']}.';
  }

  Future<void> respond(String requestId, {required bool accept}) async {
    await _db.rpc(
      'respond_to_friend_request',
      params: {'p_request_id': requestId, 'p_accept': accept},
    );
  }

  Future<void> removeFriend(String friendId) async {
    await _db.rpc(
      'remove_friend',
      params: {'p_friend_id': friendId},
    );
  }

  List<Map<String, dynamic>> _rows(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList(growable: false);
  }
}
