import 'package:flutter/material.dart';
import '../core/repo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final r = Repo.i;
    return ListenableBuilder(
      listenable: r,
      builder: (ctx, _) => ListView(padding: const EdgeInsets.all(16), children: [
        Text('Ajustes', style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Card(child: SwitchListTile(title: const Text('Modo escuro'), value: r.mode == ThemeMode.dark, onChanged: r.setDark)),
        const SizedBox(height: 10),
        Card(child: ListTile(
          leading: const Icon(Icons.add_home_outlined), title: const Text('Novo local'),
          onTap: () async {
            final c = TextEditingController();
            final name = await showDialog<String>(context: ctx, builder: (_) => AlertDialog(
              title: const Text('Nome do local'), content: TextField(controller: c, autofocus: true),
              actions: [TextButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('Criar'))]));
            if (name != null && name.trim().isNotEmpty) r.addPlace(name.trim());
          })),
        const SizedBox(height: 10),
        for (final c in r.cams)
          Card(child: ListTile(
            leading: const Icon(Icons.videocam_outlined), title: Text(c.name),
            trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => r.removeCam(c.id)))),
        const SizedBox(height: 16),
        const Center(child: Text('Sem anúncios · Sem rastreadores', style: TextStyle(fontSize: 12))),
      ]),
    );
  }
}
