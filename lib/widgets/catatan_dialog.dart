import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';

/// Form tambah/ubah catatan memakai AlertDialog.
Future<void> showCatatanDialog(
  BuildContext context,
  Store store, {
  Catatan? existing,
}) async {
  final result = await showDialog<List<String>>(
    context: context,
    builder: (_) => _CatatanDialog(existing: existing),
  );

  if (result == null || !context.mounted) return;
  final judul = result[0];
  final isi = result[1];

  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  try {
    if (existing == null) {
      final c = await store.add(judul, isi);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            kIsWeb
                ? 'Catatan berhasil disimpan ke Supabase'
                : 'Catatan disimpan (belum diunggah)',
          ),
          action: SnackBarAction(
            label: 'URUNGKAN',
            onPressed: () => store.remove(c),
          ),
        ),
      );
    } else {
      await store.edit(existing, judul, isi);
      messenger.showSnackBar(
        const SnackBar(content: Text('Catatan diperbarui')),
      );
    }
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Gagal menyimpan catatan: $e')),
    );
  }
}

class _CatatanDialog extends StatefulWidget {
  const _CatatanDialog({this.existing});
  final Catatan? existing;

  @override
  State<_CatatanDialog> createState() => _CatatanDialogState();
}

class _CatatanDialogState extends State<_CatatanDialog> {
  late final TextEditingController _judul;
  late final TextEditingController _isi;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _judul = TextEditingController(text: widget.existing?.judul);
    _isi = TextEditingController(text: widget.existing?.isi);
  }

  @override
  void dispose() {
    _judul.dispose();
    _isi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Catat Kunjungan' : 'Ubah Catatan'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _judul,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Inisial warga',
                  hintText: 'mis. Ibu S. / Bpk H.',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Inisial wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _isi,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Hasil pemeriksaan',
                  hintText: 'Tensi 120/80, BB 55 kg, keluhan...',
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Hasil pemeriksaan wajib diisi'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, [_judul.text.trim(), _isi.text.trim()]);
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
