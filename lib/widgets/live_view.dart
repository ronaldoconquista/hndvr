import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../core/theme.dart';
import '../player/live_stream.dart';

class LiveView extends StatelessWidget {
  const LiveView(this.stream, {super.key, this.fit = BoxFit.cover});
  final LiveStream stream;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: stream,
      builder: (_, __) => Stack(fit: StackFit.expand, children: [
        const ColoredBox(color: Colors.black),
        Video(controller: stream.video, controls: NoVideoControls, fit: fit),
        if (!stream.online)
          const Center(child: SizedBox(width: 26, height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.mint))),
      ]),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.s, {super.key});
  final LiveStream s;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: s,
        builder: (_, __) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.circle, size: 9, color: s.online ? AppColors.emerald : Colors.redAccent),
            const SizedBox(width: 6),
            Text(s.online ? '${s.kbps.toStringAsFixed(0)} KB/s' : 'Reconectando…',
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          ]),
        ),
      );
}
