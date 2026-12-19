import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/repo.dart';
import '../core/theme.dart';

/// DEMO: eventos simulados. Integração real = ONVIF PullPoint/eventos do NVR (ver README).
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final list = <EventItem>[
      for (final c in Repo.i.camsHere) ...[
        EventItem(c.name, 'Humano detectado', now.subtract(const Duration(minutes: 9))),
        EventItem(c.name, 'Movimento', now.subtract(const Duration(hours: 2))),
      ]
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Eventos', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      if (list.isEmpty) const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Sem eventos'))),
      for (final e in list)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(child: ListTile(
            leading: const CircleAvatar(backgroundColor: AppColors.petrol, child: Icon(Icons.person, color: Colors.white)),
            title: Text(e.label), subtitle: Text(e.camName),
            trailing: Text('${e.time.hour.toString().padLeft(2, '0')}:${e.time.minute.toString().padLeft(2, '0')}'))),
        ),
    ]);
  }
}
