import 'dart:async';
import 'dart:io';

/// Varre a /24 local procurando hosts com a porta RTSP (554) aberta.
/// Leve: sockets paralelos em lotes, timeout curto.
Stream<String> scanRtsp({int port = 554}) async* {
  final ifaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
  String? base;
  for (final i in ifaces) {
    for (final a in i.addresses) {
      if (!a.isLoopback) { base = a.address.substring(0, a.address.lastIndexOf('.') + 1); break; }
    }
    if (base != null) break;
  }
  if (base == null) return;
  for (var start = 1; start < 255; start += 40) {
    final batch = <Future<String?>>[];
    for (var h = start; h < start + 40 && h < 255; h++) {
      final ip = '$base$h';
      batch.add(Socket.connect(ip, port, timeout: const Duration(milliseconds: 350))
          .then<String?>((s) { s.destroy(); return ip; }).catchError((_) => null));
    }
    for (final r in await Future.wait(batch)) { if (r != null) yield r; }
  }
}
