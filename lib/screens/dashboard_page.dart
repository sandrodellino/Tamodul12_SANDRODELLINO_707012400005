import 'package:flutter/material.dart';

import '../store.dart';
import '../widgets/catatan_dialog.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.store, required this.onOpenList});
  final Store store;
  final VoidCallback onOpenList;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text('Halo, Kader!', style: Theme.of(context).textTheme.headlineSmall),
          const Text('Ringkasan kunjungan Anda'),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: _StatCard(
                    icon: Icons.home_work_outlined,
                    label: 'Kunjungan hari ini',
                    value: '${store.todayCount}')),
            const SizedBox(width: 12),
            Expanded(
                child: _StatCard(
                    icon: Icons.cloud_off_outlined,
                    label: 'Catatan tertunda',
                    value: '${store.pendingCount}',
                    highlight: store.pendingCount > 0)),
          ]),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => showCatatanDialog(context, store),
            icon: const Icon(Icons.add),
            label: const Text('Catat Kunjungan Baru'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onOpenList,
            icon: const Icon(Icons.list_alt),
            label: Text('Lihat semua catatan (${store.total})'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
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
            label: Text(store.syncing ? 'Menyinkronkan...' : 'Sinkronkan sekarang'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
        ]);
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.icon,
      required this.label,
      required this.value,
      this.highlight = false});
  final IconData icon;
  final String label, value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: highlight ? cs.tertiaryContainer : cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon),
          const SizedBox(height: 8),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(label),
        ]),
      ),
    );
  }
}
