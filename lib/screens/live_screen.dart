import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../player/live_stream.dart';
import '../widgets/live_view.dart';

class LiveScreen extends StatefulWidget {
  const LiveScreen({super.key, required this.cam});
  final Cam cam;
  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  late final LiveStream s = LiveStream(widget.cam, q: Quality.hd);
  bool muted = false, full = false;
  String filter = 'Todos';

  final events = <EventItem>[
    EventItem('', 'Humano detectado', DateTime.now().subtract(const Duration(minutes: 12))),
    EventItem('', 'Movimento', DateTime.now().subtract(const Duration(hours: 1, minutes: 5))),
    EventItem('', 'Humano detectado', DateTime.now().subtract(const Duration(hours: 3))),
  ];

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    s.dispose();
    super.dispose();
  }

  void _toggleFull() {
    full = !full;
    SystemChrome.setPreferredOrientations(full
        ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
        : [DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(full ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final video = Stack(fit: StackFit.expand, children: [
      // Zoom por pinça (PIP nativo: ver README, pacote `floating`).
      InteractiveViewer(minScale: 1, maxScale: 5, child: LiveView(s, fit: BoxFit.contain)),
      Positioned(left: 12, top: 12, child: StatusPill(s)),
    ]);

    if (full) {
      return Scaffold(backgroundColor: Colors.black, body: Stack(children: [
        video,
        Positioned(right: 12, top: 12,
            child: IconButton(color: Colors.white, icon: const Icon(Icons.fullscreen_exit), onPressed: _toggleFull)),
      ]));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cam.name),
        actions: [IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {})],
      ),
      body: Column(children: [
        AspectRatio(aspectRatio: 16 / 9, child: video),
        ListenableBuilder(
          listenable: s,
          builder: (_, __) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(children: [
              SegmentedButton<Quality>(
                showSelectedIcon: false,
                segments: [
                  const ButtonSegment(value: Quality.sd, label: Text('SD')),
                  const ButtonSegment(value: Quality.hd, label: Text('HD')),
                  if (widget.cam.ultraUrl != null) const ButtonSegment(value: Quality.uhd, label: Text('4MP')),
                ],
                selected: {s.quality},
                onSelectionChanged: (v) => s.setQuality(v.first),
              ),
              const Spacer(),
              IconButton(icon: Icon(muted ? Icons.volume_off : Icons.volume_up), onPressed: () { muted = !muted; s.mute(muted); setState(() {}); }),
              IconButton(icon: const Icon(Icons.photo_camera_outlined), onPressed: s.snapshot),
              IconButton(
                icon: Icon(s.recording ? Icons.stop_circle : Icons.fiber_manual_record,
                    color: s.recording ? Colors.redAccent : AppColors.emerald),
                onPressed: s.toggleRecord),
              IconButton(icon: const Icon(Icons.fullscreen), onPressed: _toggleFull),
            ]),
          ),
        ),
        const _Timeline(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(children: [
            Text('Eventos', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const Spacer(),
            for (final f in ['Todos', 'Humano'])
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: ChoiceChip(label: Text(f), selected: filter == f, onSelected: (_) => setState(() => filter = f)),
              ),
          ]),
        ),
        Expanded(
          child: ListView(children: [
            for (final e in events.where((e) => filter == 'Todos' || e.label.startsWith('Humano')))
              ListTile(
                leading: Container(width: 64, height: 40,
                    decoration: BoxDecoration(color: AppColors.petrol.withOpacity(.2), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.person, color: AppColors.petrol)),
                title: Text(e.label),
                subtitle: Text('${e.time.hour.toString().padLeft(2, '0')}:${e.time.minute.toString().padLeft(2, '0')}'),
                trailing: const Icon(Icons.play_circle_outline, color: AppColors.emerald),
                onTap: () {/* abrir trecho: player.open(urlGravacao, start: e.time) */},
              ),
          ]),
        ),
      ]),
    );
  }
}

/// Linha do tempo 24h (segmentos verdes = gravado). Dados de exemplo.
class _Timeline extends StatefulWidget {
  const _Timeline();
  @override
  State<_Timeline> createState() => _TimelineState();
}

class _TimelineState extends State<_Timeline> {
  double pos = 1.0;
  static const rec = [[0.0, .22], [.30, .58], [.65, 1.0]];
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: LayoutBuilder(builder: (_, c) => GestureDetector(
          onHorizontalDragUpdate: (d) => setState(() => pos = (d.localPosition.dx / c.maxWidth).clamp(0, 1)),
          onTapDown: (d) => setState(() => pos = (d.localPosition.dx / c.maxWidth).clamp(0, 1)),
          child: SizedBox(height: 34, child: CustomPaint(painter: _TlPainter(pos, rec), size: Size(c.maxWidth, 34))),
        )),
      );
}

class _TlPainter extends CustomPainter {
  _TlPainter(this.pos, this.rec);
  final double pos; final List<List<double>> rec;
  @override
  void paint(Canvas c, Size s) {
    final bg = Paint()..color = Colors.grey.withOpacity(.25);
    final g = Paint()..color = AppColors.emerald;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 12, s.width, 10), const Radius.circular(5)), bg);
    for (final r in rec) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r[0] * s.width, 12, r[1] * s.width, 22), const Radius.circular(5)), g);
    }
    c.drawCircle(Offset(pos * s.width, 17), 9, Paint()..color = AppColors.petrol);
  }
  @override
  bool shouldRepaint(_TlPainter o) => o.pos != pos;
}
