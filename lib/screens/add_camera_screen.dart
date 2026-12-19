import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/net_scan.dart';
import '../core/repo.dart';

class AddCameraScreen extends StatefulWidget {
  const AddCameraScreen({super.key});
  @override
  State<AddCameraScreen> createState() => _AddCameraScreenState();
}

class _AddCameraScreenState extends State<AddCameraScreen> {
  final name = TextEditingController(), main = TextEditingController(), sub = TextEditingController(),
      ultra = TextEditingController(), user = TextEditingController(), pass = TextEditingController();
  final found = <String>[];
  bool scanning = false;

  Future<void> _scan() async {
    setState(() { scanning = true; found.clear(); });
    await for (final ip in scanRtsp()) { if (mounted) setState(() => found.add(ip)); }
    if (mounted) setState(() => scanning = false);
  }

  Widget _f(String l, TextEditingController c, {bool obscure = false, String? hint}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(controller: c, obscureText: obscure,
            decoration: InputDecoration(labelText: l, hintText: hint, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Adicionar câmera')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          FilledButton.tonalIcon(onPressed: scanning ? null : _scan, icon: const Icon(Icons.radar),
              label: Text(scanning ? 'Procurando na rede…' : 'Escanear rede local (RTSP :554)')),
          Wrap(spacing: 8, children: [
            for (final ip in found)
              ActionChip(label: Text(ip), onPressed: () => setState(() => main.text = 'rtsp://$ip:554/stream1')),
          ]),
          const SizedBox(height: 16),
          _f('Nome', name, hint: 'Porta da frente'),
          _f('URL principal (HD)', main, hint: 'rtsp://192.168.0.10:554/stream1'),
          _f('URL substream (SD) — opcional', sub, hint: 'rtsp://192.168.0.10:554/stream2'),
          _f('URL 4MP — opcional', ultra),
          _f('Usuário', user),
          _f('Senha', pass, obscure: true),
          FilledButton(
            onPressed: () async {
              if (name.text.isEmpty || main.text.isEmpty) return;
              await Repo.i.addCam(Cam(
                id: DateTime.now().millisecondsSinceEpoch.toString(), placeId: Repo.i.placeId,
                name: name.text.trim(), mainUrl: main.text.trim(),
                subUrl: sub.text.trim().isEmpty ? null : sub.text.trim(),
                ultraUrl: ultra.text.trim().isEmpty ? null : ultra.text.trim(),
                user: user.text, pass: pass.text));
              if (mounted) Navigator.pop(context);
            },
            child: const Padding(padding: EdgeInsets.all(14), child: Text('Salvar')),
          ),
        ]),
      );
}
