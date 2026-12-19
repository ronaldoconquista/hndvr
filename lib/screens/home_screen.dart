import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/repo.dart';
import '../core/theme.dart';
import '../player/live_stream.dart';
import '../widgets/live_view.dart';
import 'add_camera_screen.dart';
import 'live_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final repo = Repo.i;
    return ListenableBuilder(
      listenable: repo,
      builder: (ctx, _) {
        final cams = repo.camsHere;
        return CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Row(children: [
                DropdownButton<String>(
                  value: repo.placeId, underline: const SizedBox(),
                  icon: const Icon(Icons.keyboard_arrow_down),
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  items: [for (final p in repo.places) DropdownMenuItem(value: p.id, child: Text(p.name))],
                  onChanged: (v) => repo.setPlace(v!),
                ),
                const Spacer(),
                IconButton.filledTonal(
                  onPressed: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => const AddCameraScreen())),
                  icon: const Icon(Icons.add)),
                IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(children: const [
                Expanded(child: _QuickCard(Icons.grid_view_rounded, 'Mosaico', AppColors.petrol)),
                SizedBox(width: 12),
                Expanded(child: _QuickCard(Icons.bolt_rounded, 'Eventos recentes', AppColors.emerald)),
              ]),
            ),
          ),
          if (cams.isEmpty)
            const SliverFillRemaining(hasScrollBody: false,
                child: Center(child: Text('Nenhuma câmera ainda.\nToque em + para adicionar.', textAlign: TextAlign.center)))
          else
            SliverList.separated(
              itemCount: cams.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CamCard(key: ValueKey(cams[i].id), cam: cams[i])),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ]);
      },
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard(this.icon, this.label, this.color);
  final IconData icon; final String label; final Color color;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(backgroundColor: color.withOpacity(.15), child: Icon(icon, color: color)),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          ]),
        ),
      );
}

/// Cartão da câmera: vídeo ao vivo (substream) só enquanto visível na lista.
class CamCard extends StatefulWidget {
  const CamCard({super.key, required this.cam});
  final Cam cam;
  @override
  State<CamCard> createState() => _CamCardState();
}

class _CamCardState extends State<CamCard> {
  late final LiveStream s = LiveStream(widget.cam, q: Quality.sd);
  bool ai = false;

  @override
  void dispose() { s.dispose(); super.dispose(); }

  void _toast(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t), duration: const Duration(seconds: 2)));

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LiveScreen(cam: widget.cam))),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(fit: StackFit.expand, children: [
              LiveView(s),
              Positioned(left: 12, top: 12, child: StatusPill(s)),
              Positioned(left: 14, bottom: 10,
                  child: Text(widget.cam.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, shadows: [Shadow(blurRadius: 6)]))),
            ]),
          ),
        ),
        ListenableBuilder(
          listenable: s,
          builder: (_, __) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _Act(Icons.photo_camera_outlined, 'Foto', false, () async => _toast(await s.snapshot() ? 'Foto salva na galeria' : 'Falhou')),
              _Act(s.recording ? Icons.stop_circle : Icons.fiber_manual_record, s.recording ? 'Parar' : 'Gravar', s.recording, () async {
                await s.toggleRecord(); _toast(s.recording ? 'Gravando…' : 'Clipe salvo na galeria');
              }),
              _Act(Icons.person_search_outlined, 'Detecção', ai, () => setState(() => ai = !ai)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Act extends StatelessWidget {
  const _Act(this.icon, this.label, this.active, this.onTap);
  final IconData icon; final String label; final bool active; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = active ? AppColors.emerald : Theme.of(context).colorScheme.onSurface.withOpacity(.75);
    return TextButton.icon(onPressed: onTap, icon: Icon(icon, color: c, size: 20),
        label: Text(label, style: TextStyle(color: c, fontSize: 13)));
  }
}
