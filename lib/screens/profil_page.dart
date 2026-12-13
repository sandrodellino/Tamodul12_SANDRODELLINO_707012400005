import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../main.dart';
import '../store.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key, required this.store, required this.user});
  final Store store;
  final User user;

  Future<void> _setDark(bool v) async {
    themeMode.value = v ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark', v);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return ListView(padding: const EdgeInsets.all(16), children: [
          const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
          const SizedBox(height: 12),
          Center(
              child: Text(user.email ?? '-',
                  style: Theme.of(context).textTheme.titleMedium)),
          Center(
              child: Text('ID: ${user.id.substring(0, 8)}...',
                  style: Theme.of(context).textTheme.bodySmall)),
          const SizedBox(height: 20),
          Card(
            child: Column(children: [
              ListTile(
                  leading: const Icon(Icons.storage),
                  title: const Text('Total catatan (SQLite lokal)'),
                  trailing: Text('${store.total}')),
              ListTile(
                  leading: const Icon(Icons.cloud_off),
                  title: const Text('Belum tersinkron'),
                  trailing: Text('${store.pendingCount}')),
              ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('Sinkron terakhir'),
                  trailing: Text(store.lastSync == null
                      ? 'Belum pernah'
                      : formatTanggal(store.lastSync!))),
            ]),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: store.syncing
                ? null
                : () async {
                    final m = await store.sync();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(m)));
                    }
                  },
            icon: const Icon(Icons.sync),
            label: Text(store.syncing ? 'Menyinkronkan...' : 'Sinkronkan manual'),
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeMode,
            builder: (_, mode, __) => SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: const Text('Mode gelap'),
              value: mode == ThemeMode.dark,
              onChanged: _setDark,
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Keluar', style: TextStyle(color: Colors.red)),
            onTap: () async {
              if (store.pendingCount > 0) {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Ada catatan belum tersinkron'),
                    content: Text(
                        '${store.pendingCount} catatan belum diunggah. Tetap keluar? (data lokal tetap tersimpan di perangkat)'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Batal')),
                      FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Keluar')),
                    ],
                  ),
                );
                if (ok != true) return;
              }
              await Supabase.instance.client.auth.signOut();
            },
          ),
        ]);
      },
    );
  }
}
