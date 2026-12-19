import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'models.dart';

/// Repositório único e leve (ChangeNotifier). Tudo fica no Keystore/Keychain.
class Repo extends ChangeNotifier {
  Repo._();
  static final i = Repo._();
  final _s = const FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));

  List<Place> places = [Place('casa', 'Minha casa')];
  List<Cam> cams = [];
  String placeId = 'casa';
  ThemeMode mode = ThemeMode.light;

  List<Cam> get camsHere => cams.where((c) => c.placeId == placeId).toList();

  Future<void> load() async {
    final c = await _s.read(key: 'cams');
    final p = await _s.read(key: 'places');
    final m = await _s.read(key: 'mode');
    if (c != null) cams = (jsonDecode(c) as List).map((e) => Cam.fromJson(e)).toList();
    if (p != null) places = (jsonDecode(p) as List).map((e) => Place.fromJson(e)).toList();
    if (m == 'dark') mode = ThemeMode.dark;
    placeId = places.first.id;
  }

  Future<void> _save() async {
    await _s.write(key: 'cams', value: jsonEncode(cams.map((e) => e.toJson()).toList()));
    await _s.write(key: 'places', value: jsonEncode(places.map((e) => e.toJson()).toList()));
    await _s.write(key: 'mode', value: mode == ThemeMode.dark ? 'dark' : 'light');
  }

  void setPlace(String id) { placeId = id; notifyListeners(); }
  Future<void> addCam(Cam c) async { cams.add(c); notifyListeners(); await _save(); }
  Future<void> removeCam(String id) async { cams.removeWhere((c) => c.id == id); notifyListeners(); await _save(); }
  Future<void> addPlace(String name) async {
    places.add(Place(DateTime.now().millisecondsSinceEpoch.toString(), name));
    notifyListeners(); await _save();
  }
  Future<void> setDark(bool v) async { mode = v ? ThemeMode.dark : ThemeMode.light; notifyListeners(); await _save(); }
}
