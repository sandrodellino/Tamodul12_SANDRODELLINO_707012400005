import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../widgets/catatan_dialog.dart';

class CatatanPage extends StatelessWidget {
  const CatatanPage({super.key, required this.store});
  final Store store;

  void _delete(BuildContext context, Catatan c) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await store.remove(c);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Catatan ${c.judul} dihapus'),
          action: SnackBarAction(
            label: 'URUNGKAN',
            onPressed: () async {
              try {
                await store.undoRemove(c);
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text('Gagal mengembalikan catatan: $e')),
                );
              }
            },
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menghapus catatan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.filtered;
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showCatatanDialog(context, store),
            icon: const Icon(Icons.add),
            label: const Text('Catat'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: SearchBar(
                  hintText: 'Cari nama / catatan...',
                  leading: const Icon(Icons.search),
                  onChanged: (v) => store.query = v,
                ),
              ),
              if (store.loadError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    store.loadError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          store.query.isEmpty
                              ? 'Belum ada catatan kunjungan'
                              : 'Tidak ada hasil untuk "${store.query}"',
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final c = items[i];
                          return ListTile(
                            leading: Icon(
                              c.synced ? Icons.cloud_done : Icons.cloud_off,
                              color: c.synced ? Colors.green : Colors.orange,
                            ),
                            title: Text(
                              c.judul,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${c.isi}\n${formatTanggal(c.createdAt)}',
                            ),
                            isThreeLine: true,
                            onTap: () =>
                                showCatatanDialog(context, store, existing: c),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _delete(context, c),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
