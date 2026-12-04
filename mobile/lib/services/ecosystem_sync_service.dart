import 'dart:async';
import 'dart:math';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Live cross-app synchronization bridge connecting:
///   - CIJ Driving (`cij-driving.vercel.app`)
///   - CIJ Mitra   (`cij-partner.vercel.app`)
///   - CIJ Master  (`cij-console.vercel.app`)
///
/// Uses Supabase Realtime Broadcast + Presence out-of-the-box (requires zero
/// manual DB migration for live sessions) and seamlessly reads/writes the
/// `public.cij_shared_state` table when available for cross-session persistence.
class EcosystemSyncService with WidgetsBindingObserver {
  static const String _channelName = 'cij_ecosystem_sync_v1';
  static const String _stateTable = 'cij_shared_state';
  static const String _globalRowId = 'global';

  final String _clientId =
      '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(99999)}';

  final Map<String, dynamic> Function() buildSnapshot;
  final bool Function() hasShareableData;
  final void Function(Map<String, dynamic> snapshot) applyRemoteSnapshot;

  RealtimeChannel? _channel;
  Timer? _syncTimer;
  Timer? _followupTimer;
  bool _started = false;
  bool _subscribed = false;
  bool _pendingPush = false;
  bool _disposed = false;
  int _lastSentTs = 0;

  EcosystemSyncService({
    required this.buildSnapshot,
    required this.hasShareableData,
    required this.applyRemoteSnapshot,
  });

  SupabaseClient? _tryClient() {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  void start() {
    if (_started || _disposed) return;
    final client = _tryClient();
    if (client == null) return;

    _started = true;
    try {
      WidgetsBinding.instance.addObserver(this);
    } catch (_) {}

    _connectRealtime(client);
    unawaited(_pullFromDatabase(client));
    _syncTimer ??= Timer.periodic(const Duration(seconds: 4), (_) {
      if (_disposed) return;
      final ch = _channel;
      if (ch != null && _subscribed) {
        _ingestPresence(ch);
        if (_pendingPush) {
          _pendingPush = false;
          unawaited(pushNow());
        } else {
          unawaited(
            ch.sendBroadcastMessage(
              event: 'request_sync',
              payload: {'senderId': _clientId, 'ts': _lastSentTs},
            ),
          );
        }
      }
    });
  }

  void _connectRealtime(SupabaseClient client) {
    final ch = client.channel(
      _channelName,
      opts: RealtimeChannelConfig(
        self: false,
        ack: false,
        key: _clientId,
      ),
    );

    ch
        .onBroadcast(
          event: 'state_sync',
          callback: (payload) {
            if (_disposed) return;
            _handleIncomingBroadcast(payload);
          },
        )
        .onBroadcast(
          event: 'request_sync',
          callback: (payload) {
            if (_disposed) return;
            final data = _unwrapPayload(payload);
            if (data['senderId'] == _clientId) return;
            if (hasShareableData()) {
              unawaited(pushNow());
            }
          },
        )
        .onPresenceSync((_) {
          if (_disposed) return;
          _ingestPresence(ch);
        })
        .subscribe((status, error) {
          if (_disposed) return;
          if (status == RealtimeSubscribeStatus.subscribed) {
            _subscribed = true;
            _ingestPresence(ch);
            if (_pendingPush) {
              _pendingPush = false;
              unawaited(pushNow());
            } else {
              unawaited(_announcePresenceAndRequestSync(ch));
            }
            _followupTimer?.cancel();
            _followupTimer = Timer(const Duration(milliseconds: 1200), () {
              if (_disposed) return;
              _ingestPresence(ch);
              if (hasShareableData()) {
                unawaited(pushNow());
              } else {
                unawaited(
                  ch.sendBroadcastMessage(
                    event: 'request_sync',
                    payload: {'senderId': _clientId, 'ts': _lastSentTs},
                  ),
                );
              }
            });
          } else if (status == RealtimeSubscribeStatus.closed ||
              status == RealtimeSubscribeStatus.channelError) {
            _subscribed = false;
          }
        });

    _channel = ch;
  }

  Map<String, dynamic> _unwrapPayload(Map<String, dynamic> raw) {
    if (raw['payload'] is Map && raw['snapshot'] == null && raw['senderId'] == null) {
      return Map<String, dynamic>.from(raw['payload'] as Map);
    }
    return raw;
  }

  void _handleIncomingBroadcast(Map<String, dynamic> raw) {
    final data = _unwrapPayload(raw);
    if (data['senderId'] == _clientId) return;
    final snap = data['snapshot'];
    if (snap is Map) {
      applyRemoteSnapshot(Map<String, dynamic>.from(snap));
    }
  }

  void _ingestPresence(RealtimeChannel ch) {
    try {
      final list = ch.presenceState();
      for (final group in list) {
        if (group.key == _clientId) continue;
        for (final item in group.presences) {
          final snap = item.payload['snapshot'];
          if (snap is Map) {
            applyRemoteSnapshot(Map<String, dynamic>.from(snap));
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _announcePresenceAndRequestSync(RealtimeChannel ch) async {
    try {
      if (hasShareableData()) {
        final snap = buildSnapshot();
        await ch.track({
          'senderId': _clientId,
          'ts': DateTime.now().millisecondsSinceEpoch,
          'snapshot': snap,
        });
        await ch.sendBroadcastMessage(
          event: 'state_sync',
          payload: {
            'senderId': _clientId,
            'ts': DateTime.now().millisecondsSinceEpoch,
            'snapshot': snap,
          },
        );
      } else {
        await ch.track({
          'senderId': _clientId,
          'ts': DateTime.now().millisecondsSinceEpoch,
        });
      }
      await ch.sendBroadcastMessage(
        event: 'request_sync',
        payload: {'senderId': _clientId},
      );
    } catch (_) {}
  }

  /// Pushes the latest local ecosystem snapshot to peers and optional Supabase DB.
  Future<void> pushNow() async {
    if (_disposed) return;
    final client = _tryClient();
    if (client == null) return;
    if (!_started) start();

    final now = DateTime.now().millisecondsSinceEpoch;
    _lastSentTs = now;
    final snap = buildSnapshot();
    final packet = {
      'senderId': _clientId,
      'ts': now,
      'snapshot': snap,
    };

    final ch = _channel;
    if (ch != null) {
      try {
        if (_subscribed) {
          await ch.track(packet);
          await ch.sendBroadcastMessage(
            event: 'state_sync',
            payload: packet,
          );
          _pendingPush = false;
        } else {
          _pendingPush = true;
        }
      } catch (_) {
        _pendingPush = true;
      }
    } else {
      _pendingPush = true;
    }

    unawaited(_saveToDatabase(client, snap, now));
  }

  /// Requests an immediate state sync from connected peer apps and optional DB.
  Future<void> requestRefresh() async {
    if (_disposed) return;
    final client = _tryClient();
    if (client == null) return;
    if (!_started) start();

    final ch = _channel;
    if (ch != null) {
      _ingestPresence(ch);
      try {
        await ch.sendBroadcastMessage(
          event: 'request_sync',
          payload: {'senderId': _clientId, 'ts': _lastSentTs},
        );
      } catch (_) {}
    }
    await _pullFromDatabase(client);
  }

  Future<void> _pullFromDatabase(SupabaseClient client) async {
    try {
      final row = await client
          .from(_stateTable)
          .select('payload')
          .eq('id', _globalRowId)
          .maybeSingle();
      if (_disposed || row == null) return;
      final payload = row['payload'];
      if (payload is Map) {
        applyRemoteSnapshot(Map<String, dynamic>.from(payload));
      }
    } catch (_) {
      // Table optional: silently fall back to Supabase Realtime Broadcast + Presence
    }
  }

  Future<void> _saveToDatabase(
    SupabaseClient client,
    Map<String, dynamic> snapshot,
    int ts,
  ) async {
    try {
      await client.from(_stateTable).upsert({
        'id': _globalRowId,
        'payload': snapshot,
        'updated_at_ms': ts,
      });
    } catch (_) {
      // Table optional: silently ignore when schema table hasn't been added yet
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_disposed) {
      unawaited(requestRefresh());
      if (hasShareableData()) {
        unawaited(pushNow());
      }
    }
  }

  void dispose() {
    _disposed = true;
    _syncTimer?.cancel();
    _syncTimer = null;
    _followupTimer?.cancel();
    _followupTimer = null;
    try {
      WidgetsBinding.instance.removeObserver(this);
    } catch (_) {}
    final ch = _channel;
    _channel = null;
    if (ch != null) {
      unawaited(ch.unsubscribe());
    }
  }
}
