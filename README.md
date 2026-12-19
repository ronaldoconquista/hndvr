# VerdeCam — monitoramento de câmeras (Flutter)

Leve, sem anúncios, azul petróleo + verde esmeralda. Player: libmpv via `media_kit` (RTSP, HLS, HTTP‑FLV, decodificação por hardware).

## Estrutura
```
lib/
  main.dart                  # init MediaKit + Repo + tema claro/escuro
  core/
    theme.dart               # paleta azul/verde, cartões 22px
    models.dart              # Place, Cam (main/sub/4MP + credenciais), EventItem
    repo.dart                # estado + flutter_secure_storage (Keystore/Keychain)
    net_scan.dart            # varredura /24 na porta 554
  player/live_stream.dart    # ★ CORAÇÃO: Player + reconexão + watchdog + snapshot + gravação
  widgets/live_view.dart     # Video + spinner + pílula (● online · KB/s)
  screens/
    shell.dart               # 4 abas; só a aba ativa fica montada (poupa RAM)
    home_screen.dart         # local, +, cards rápidos, lista com vídeo ao vivo e 3 ações
    live_screen.dart         # player, SD/HD/4MP, zoom, tela cheia, timeline, eventos
    mosaic_screen.dart       # 2x2 paginado (máx. 4 players) ou 1xN, sempre substream
    events_screen.dart       # eventos (DEMO)
    settings_screen.dart     # modo escuro, locais, remover câmeras
    add_camera_screen.dart   # manual por URL + scan de rede
```

## Arquitetura do player
`Cam` → `LiveStream` (ChangeNotifier) → `Player(libmpv)` → `Video` (textura GPU).
- **1 LiveStream por tile visível**; `dispose()` ao sair da tela/rolar para fora → RAM baixa.
- **Perfil `low-latency`, `rtsp-transport=tcp`, `cache=no`**, buffer de 4 MB.
- **Reconexão**: erro/fim de stream → backoff 1‑2‑4‑8‑15 s. **Watchdog** a cada 4 s: sem frames por >8 s → reabre.
- **Main/Sub**: lista e mosaico usam SD (substream); player abre em HD; botão SD/HD/4MP reabre a URL correspondente.
- **Gravação**: `stream-record` do mpv copia pacotes sem reencodar (CPU ~0) → .mkv → galeria (`gal`).
- **Segurança**: credenciais só no armazenamento seguro; injetadas na URL apenas ao abrir.

## Rodar
```bash
flutter create --org com.seudominio --project-name verdecam .   # gera android/ ios/ (não sobrescreve lib/)
flutter pub get
flutter run
```
**Android** (`android/app/src/main/AndroidManifest.xml`), dentro de `<manifest>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="28"/>
```
e em `<application ... android:usesCleartextTraffic="true">` (HTTP/RTSP em rede local).
Em `android/app/build.gradle`: `minSdkVersion 24`.

**iOS** (`Info.plist`): `NSPhotoLibraryAddUsageDescription`, `NSLocalNetworkUsageDescription`, e `NSAppTransportSecurity > NSAllowsLocalNetworking = true`.

## Testar com stream local (sem câmera)
1. Servidor RTSP/HLS (MediaMTX):
```bash
docker run --rm -it -p 8554:8554 -p 8888:8888 bluenviron/mediamtx
```
2. Publicar um vídeo em loop (main e sub):
```bash
ffmpeg -re -stream_loop -1 -i teste.mp4 -c:v libx264 -preset veryfast -g 30 -an -f rtsp -rtsp_transport tcp rtsp://localhost:8554/porta
ffmpeg -re -stream_loop -1 -i teste.mp4 -vf scale=640:360 -c:v libx264 -preset veryfast -g 30 -b:v 300k -an -f rtsp -rtsp_transport tcp rtsp://localhost:8554/porta_sub
```
3. No app → **+**:
   - Principal: `rtsp://IP_DO_PC:8554/porta` — Substream: `rtsp://IP_DO_PC:8554/porta_sub`
   - HLS: `http://IP_DO_PC:8888/porta/index.m3u8`
   - Emulador Android: use `10.0.2.2` no lugar de `IP_DO_PC`. Celular físico: mesmo Wi‑Fi do PC.
4. Teste de reconexão: pare o `ffmpeg` por ~10 s e religue — o app volta sozinho.
Câmeras reais (Imou/Dahua): `rtsp://usuario:senha@IP:554/cam/realmonitor?channel=1&subtype=0` (HD) e `subtype=1` (SD). Ative RTSP/ONVIF no app original da câmera.

## O que é demo / próximos passos
- **Eventos e “Detecção/IA”**: dados simulados. Real = ONVIF PullPoint (pacote `onvif`/SOAP) ou webhook do NVR; miniaturas via snapshot no instante do evento.
- **Timeline/playback**: UI pronta; falta ligar à gravação do SD/NVR (ONVIF Profile G ou RTSP playback `starttime=`).
- **PIP nativo**: adicionar pacote `floating` (Android) e `AVPictureInPicture` (iOS).
- **WebRTC**: via MediaMTX (WHEP) com `flutter_webrtc`, se precisar de <500 ms.
- **Notificações push**: FCM/UnifiedPush a partir do NVR/servidor próprio.
- Não pude compilar aqui (sem Flutter/rede no ambiente): pode haver pequenos ajustes de versão no `pub get`.
