import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'local_db.dart';
import 'models.dart';

/// State per kader. Dibuat ulang setiap kali user berganti
/// (karena HomeShell memakai ValueKey(user.id)).
class Store extends ChangeNotifier {
  Store(this.userId) {
    load();
  }

  final String userId;
  final _db = LocalDb.instance;

  List<Catatan> _all = [];
  String _query = '';
  bool syncing = false;
  DateTime? lastSync;
  String? loadError;

  String get query => _query;
  set query(String v) {
    _query = v;
    notifyListeners();
  }

  List<Catatan> get filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all
        .where(
          (c) =>
              c.judul.toLowerCase().contains(q) ||
              c.isi.toLowerCase().contains(q),
        )
        .toList();
  }

  int get total => _all.length;
  int get pendingCount => _all.where((c) => !c.synced).length;
  int get todayCount {
    final n = DateTime.now();
    return _all
        .where(
          (c) =>
              c.createdAt.year == n.year &&
              c.createdAt.month == n.month &&
              c.createdAt.day == n.day,
        )
        .length;
  }

  Future<void> load() async {
    try {
      if (kIsWeb) {
        final remote = await Supabase.instance.client
            .from('catatan')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false);
        _all = remote.map((r) => Catatan.fromRemote(r)).toList();
      } else {
        _all = await _db.list(userId);
      }
      loadError = null;
    } catch (e) {
      loadError = 'Gagal memuat catatan: $e';
    } finally {
      notifyListeners();
    }
  }

  Future<Catatan> add(String judul, String isi) async {
    final c = Catatan(
      id: const Uuid().v4(),
      userId: userId,
      judul: judul,
      isi: isi,
      createdAt: DateTime.now(),
      synced: kIsWeb,
    );
    if (kIsWeb) {
      await Supabase.instance.client.from('catatan').insert({
        'id': c.id,
        'user_id': userId,
        'judul': c.judul,
        'isi': c.isi,
        'created_at': c.createdAt.toUtc().toIso8601String(),
      });
    } else {
      await _db.upsert(c);
    }
    await load();
    return c;
  }

  Future<void> edit(Catatan old, String judul, String isi) async {
    final updated = old.copyWith(judul: judul, isi: isi, synced: kIsWeb);
    if (kIsWeb) {
      await Supabase.instance.client
          .from('catatan')
          .update({'judul': judul, 'isi': isi})
          .eq('id', old.id)
          .eq('user_id', userId);
    } else {
      await _db.upsert(updated);
    }
    await load();
  }

  Future<void> remove(Catatan c) async {
    if (kIsWeb) {
      await Supabase.instance.client
          .from('catatan')
          .delete()
          .eq('id', c.id)
          .eq('user_id', userId);
    } else {
      await _db.setDeleted(c.id, true);
    }
    await load();
  }

  Future<void> undoRemove(Catatan c) async {
    if (kIsWeb) {
      await Supabase.instance.client.from('catatan').upsert({
        'id': c.id,
        'user_id': userId,
        'judul': c.judul,
        'isi': c.isi,
        'created_at': c.createdAt.toUtc().toIso8601String(),
      });
    } else {
      await _db.setDeleted(c.id, false);
    }
    await load();
  }

  /// Unggah catatan tertunda, lalu tarik data dari server.
  Future<String> sync() async {
    if (syncing) return 'Sinkronisasi sedang berjalan';
    syncing = true;
    notifyListeners();
    try {
      final client = Supabase.instance.client;
      if (kIsWeb) {
        await load();
        if (loadError != null) return loadError!;
        lastSync = DateTime.now();
        return 'Data berhasil dimuat dari Supabase';
      }
      final pending = await _db.pending(userId);
      for (final p in pending) {
        if (p.deleted) {
          await client.from('catatan').delete().eq('id', p.id);
          await _db.purge(p.id);
        } else {
          await client.from('catatan').upsert({
            'id': p.id,
            'user_id': userId,
            'judul': p.judul,
            'isi': p.isi,
            'created_at': p.createdAt.toUtc().toIso8601String(),
          });
          await _db.markSynced(p.id);
        }
      }
      final remote = await client
          .from('catatan')
          .select()
          .eq('user_id', userId);
      for (final r in remote) {
        await _db.insertIgnore(Catatan.fromRemote(r));
      }
      lastSync = DateTime.now();
      await load();
      return 'Sinkronisasi berhasil (${pending.length} perubahan diunggah)';
    } catch (e) {
      return 'Gagal sinkronisasi. Periksa sinyal lalu coba lagi.';
    } finally {
      syncing = false;
      notifyListeners();
    }
  }
}

String formatTanggal(DateTime d) {
  String p(int n) => n.toString().padLeft(2, '0');
  return '${p(d.day)}/${p(d.month)}/${d.year} ${p(d.hour)}:${p(d.minute)}';
}
