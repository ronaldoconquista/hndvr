import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path_provider/path_provider.dart';
import '../core/models.dart';

enum Quality { sd, hd, uhd }

/// Camada única de vídeo: 1 Player libmpv por câmera visível.
/// Responsável por: abrir stream, reconexão com backoff, watchdog,
/// troca main/sub, snapshot, gravação (stream-record) e taxa KB/s.
class LiveStream extends ChangeNotifier {
  LiveStream(this.cam, {Quality q = Quality.sd}) : quality = q {
    player = Player(configuration: const PlayerConfiguration(
      bufferSize: 4 * 1024 * 1024, logLevel: MPVLogLevel.error));
    video = VideoController(player);
    _setup();
  }

  final Cam cam;
  late final Player player;
  late final VideoController video;
  Quality quality;
  bool online = false, recording = false, disposed = false;
  double kbps = 0;
  String? _recPath;
  int _attempt = 0;
  DateTime _lastFrame = DateTime.now();
  Timer? _retry, _watch, _stats;
  final _subs = <StreamSubscription>[];

  NativePlayer get _n => player.platform as NativePlayer;

  String urlFor(Quality q) {
    switch (q) {
      case Quality.sd: return cam.subUrl ?? cam.mainUrl;
      case Quality.hd: return cam.mainUrl;
      case Quality.uhd: return cam.ultraUrl ?? cam.mainUrl;
    }
  }

  Future<void> _setup() async {
    // Baixa latência + RTSP sobre TCP (estável em Wi‑Fi/4G) + sem cache.
    await _n.setProperty('profile', 'low-latency');
    await _n.setProperty('rtsp-transport', 'tcp');
    await _n.setProperty('cache', 'no');
    await _n.setProperty('untimed', 'yes');
    await _n.setProperty('network-timeout', '8');
    await _n.setProperty('hwdec', 'auto-safe');

    _subs.add(player.stream.position.listen((_) {
      _lastFrame = DateTime.now();
      if (!online) { online = true; _attempt = 0; notifyListeners(); }
    }));
    _subs.add(player.stream.error.listen((_) => _reconnect()));
    _subs.add(player.stream.completed.listen((c) { if (c) _reconnect(); }));

    // Watchdog: se parar de chegar frames por 8s, reabre.
    _watch = Timer.periodic(const Duration(seconds: 4), (_) {
      if (online && DateTime.now().difference(_lastFrame).inSeconds > 8) _reconnect();
    });
    // Taxa de dados em KB/s.
    _stats = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (!online) return;
      try {
        final v = double.tryParse(await _n.getProperty('video-bitrate')) ?? 0;
        kbps = v / 8 / 1024;
        notifyListeners();
      } catch (_) {}
    });
    await open();
  }

  Future<void> open() async {
    if (disposed) return;
    await player.open(Media(cam.withAuth(urlFor(quality))), play: true);
  }

  void _reconnect() {
    if (disposed || _retry != null) return;
    online = false; kbps = 0; notifyListeners();
    final delay = Duration(seconds: [1, 2, 4, 8, 15][_attempt.clamp(0, 4)]);
    _attempt++;
    _retry = Timer(delay, () { _retry = null; open(); });
  }

  Future<void> setQuality(Quality q) async {
    if (q == quality) return;
    quality = q; online = false; notifyListeners();
    await open();
  }

  Future<bool> snapshot() async {
    final bytes = await player.screenshot(format: 'image/jpeg');
    if (bytes == null) return false;
    if (!await Gal.hasAccess()) await Gal.requestAccess();
    await Gal.putImageBytes(bytes, name: 'cam_${DateTime.now().millisecondsSinceEpoch}');
    return true;
  }

  /// Gravação local sem reencodar: mpv copia os pacotes para o arquivo.
  Future<void> toggleRecord() async {
    if (!recording) {
      final dir = await getTemporaryDirectory();
      _recPath = '${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}.mkv';
      await _n.setProperty('stream-record', _recPath!);
      recording = true;
    } else {
      await _n.setProperty('stream-record', '');
      recording = false;
      if (_recPath != null) {
        if (!await Gal.hasAccess()) await Gal.requestAccess();
        await Gal.putVideo(_recPath!);
      }
    }
    notifyListeners();
  }

  void mute(bool m) => player.setVolume(m ? 0 : 100);

  @override
  void dispose() {
    disposed = true;
    _retry?.cancel(); _watch?.cancel(); _stats?.cancel();
    for (final s in _subs) { s.cancel(); }
    if (recording) { _n.setProperty('stream-record', ''); }
    player.dispose();
    super.dispose();
  }
}
