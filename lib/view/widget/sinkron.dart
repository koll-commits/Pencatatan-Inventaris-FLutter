import 'package:flutter/material.dart';

class ProgresSinkron extends StatefulWidget {
  const ProgresSinkron({super.key, required this.mulai});

  final Stream<double> Function() mulai;

  @override
  State<ProgresSinkron> createState() => _ProgresSinkronState();
}

class _ProgresSinkronState extends State<ProgresSinkron> {
  Stream<double>? _aliran;

  void _mulaiSinkron() {
    setState(() {
      _aliran = widget.mulai();
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<double>(
      key: ObjectKey(_aliran),
      stream: _aliran,
      builder: (context, snapshot) {
        final berjalan = _aliran != null &&
            snapshot.connectionState != ConnectionState.done &&
            !snapshot.hasError;

        final nilai = snapshot.data ?? 0.0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              onPressed: berjalan ? null : _mulaiSinkron,
              icon: const Icon(Icons.sync),
              label: const Text('Sinkronkan'),
            ),
            if (berjalan) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: nilai),
            ] else if (snapshot.hasError) ...[
              const SizedBox(height: 6),
              const Text(
                'Sinkronisasi terputus.',
                style: TextStyle(color: Colors.red),
              ),
            ] else if (_aliran != null &&
                snapshot.connectionState == ConnectionState.done) ...[
              const SizedBox(height: 6),
              const Text(
                'Sinkronisasi selesai.',
                style: TextStyle(color: Colors.green),
              ),
            ],
          ],
        );
      },
    );
  }
}