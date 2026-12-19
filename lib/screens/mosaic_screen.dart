import 'package:flutter/material.dart';
import '../core/repo.dart';
import '../player/live_stream.dart';
import '../widgets/live_view.dart';
import 'live_screen.dart';

/// 2x2 paginado ou 1xN (lista vertical). Sempre usa SUBSTREAM para poupar RAM/dados.
class MosaicScreen extends StatefulWidget {
  const MosaicScreen({super.key});
  @override
  State<MosaicScreen> createState() => _MosaicScreenState();
}

class _MosaicScreenState extends State<MosaicScreen> {
  bool grid = true;
  int page = 0;

  @override
  Widget build(BuildContext context) {
    final cams = Repo.i.camsHere;
    if (cams.isEmpty) return const Center(child: Text('Adicione câmeras para ver o mosaico'));
    final pages = (cams.length / 4).ceil();
    page = page.clamp(0, pages - 1);
    final shown = grid ? cams.skip(page * 4).take(4).toList() : cams; // máx. 4 players simultâneos no 2x2

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
        child: Row(children: [
          Text('Mosaico', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const Spacer(),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [ButtonSegment(value: true, icon: Icon(Icons.grid_view)), ButtonSegment(value: false, icon: Icon(Icons.view_agenda_outlined))],
            selected: {grid}, onSelectionChanged: (v) => setState(() => grid = v.first)),
        ]),
      ),
      Expanded(
        child: grid
            ? GridView.count(
                crossAxisCount: 2, padding: const EdgeInsets.all(12), mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 16 / 11,
                children: [for (final c in shown) _Tile(key: ValueKey(c.id), cam: c)])
            : ListView.separated(
                padding: const EdgeInsets.all(12), itemCount: shown.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => AspectRatio(aspectRatio: 16 / 9, child: _Tile(key: ValueKey(shown[i].id), cam: shown[i]))),
      ),
      if (grid && pages > 1)
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(onPressed: page > 0 ? () => setState(() => page--) : null, icon: const Icon(Icons.chevron_left)),
          Text('${page + 1}/$pages'),
          IconButton(onPressed: page < pages - 1 ? () => setState(() => page++) : null, icon: const Icon(Icons.chevron_right)),
        ]),
    ]);
  }
}

class _Tile extends StatefulWidget {
  const _Tile({super.key, required this.cam});
  final dynamic cam;
  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  late final LiveStream s = LiveStream(widget.cam, q: Quality.sd)..mute(true);
  @override
  void dispose() { s.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LiveScreen(cam: widget.cam))),
          child: Stack(fit: StackFit.expand, children: [
            LiveView(s),
            Positioned(left: 8, top: 8, child: StatusPill(s)),
            Positioned(left: 10, bottom: 8, child: Text(widget.cam.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, shadows: [Shadow(blurRadius: 6)]))),
          ]),
        ),
      );
}
