class Place {
  final String id, name;
  Place(this.id, this.name);
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
  factory Place.fromJson(Map j) => Place(j['id'], j['name']);
}

class Cam {
  final String id, placeId, name;
  final String mainUrl;
  final String? subUrl, ultraUrl; // ultraUrl = stream 4MP opcional
  final String? user, pass;
  Cam({required this.id, required this.placeId, required this.name,
      required this.mainUrl, this.subUrl, this.ultraUrl, this.user, this.pass});

  /// Injeta credenciais na URL só no momento de tocar (nunca ficam em log/UI).
  String withAuth(String url) {
    if (user == null || user!.isEmpty) return url;
    final u = Uri.parse(url);
    return u.replace(userInfo: '${Uri.encodeComponent(user!)}:${Uri.encodeComponent(pass ?? '')}').toString();
  }

  Map<String, dynamic> toJson() => {
        'id': id, 'placeId': placeId, 'name': name, 'main': mainUrl,
        'sub': subUrl, 'ultra': ultraUrl, 'user': user, 'pass': pass,
      };
  factory Cam.fromJson(Map j) => Cam(
        id: j['id'], placeId: j['placeId'], name: j['name'], mainUrl: j['main'],
        subUrl: j['sub'], ultraUrl: j['ultra'], user: j['user'], pass: j['pass']);
}

class EventItem {
  final String camName, label;
  final DateTime time;
  EventItem(this.camName, this.label, this.time);
}
