import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// حساب محلي ومفضلة محفوظة على الجهاز (المرحلة 4).
/// الحسابات السحابية عبر Firebase تأتي لاحقاً عند إعداد مشروع Firebase.
class UserStore extends ChangeNotifier {
  static final UserStore instance = UserStore._();
  UserStore._();

  String name = '';
  String email = '';
  Set<String> favTeams = {};
  Set<String> favLeagues = {};
  Set<String> favMatches = {};
  Set<String> favPlayers = {}; // id|leagueCode|name
  int accentIndex = 0; // 0 neon, 1 electric, 2 gold
  bool loaded = false;

  bool get hasAccount => name.isNotEmpty;

  Future<void> load() async {
    if (loaded) return;
    final p = await SharedPreferences.getInstance();
    name = p.getString('name') ?? '';
    email = p.getString('email') ?? '';
    favTeams = (p.getStringList('favTeams') ?? const []).toSet();
    favLeagues = (p.getStringList('favLeagues') ?? const []).toSet();
    favMatches = (p.getStringList('favMatches') ?? const []).toSet();
    favPlayers = (p.getStringList('favPlayers') ?? const []).toSet();
    accentIndex = p.getInt('accentIndex') ?? 0;
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('name', name);
    await p.setString('email', email);
    await p.setStringList('favTeams', favTeams.toList());
    await p.setStringList('favLeagues', favLeagues.toList());
    await p.setStringList('favMatches', favMatches.toList());
    await p.setStringList('favPlayers', favPlayers.toList());
    await p.setInt('accentIndex', accentIndex);
    notifyListeners();
  }

  Future<void> setAccount(String n, String e) async {
    name = n.trim();
    email = e.trim();
    await _save();
  }

  Future<void> logout() async {
    name = '';
    email = '';
    await _save();
  }

  Future<void> toggleTeam(String team) async {
    favTeams.contains(team) ? favTeams.remove(team) : favTeams.add(team);
    await _save();
  }

  Future<void> toggleLeague(String code) async {
    favLeagues.contains(code) ? favLeagues.remove(code) : favLeagues.add(code);
    await _save();
  }

  Future<void> toggleMatch(String id) async {
    favMatches.contains(id) ? favMatches.remove(id) : favMatches.add(id);
    await _save();
  }

  bool isFavMatch(String id) => favMatches.contains(id);

  Future<void> togglePlayer(String entry) async {
    favPlayers.contains(entry)
        ? favPlayers.remove(entry)
        : favPlayers.add(entry);
    await _save();
  }

  Future<void> setAccent(int i) async {
    accentIndex = i;
    await _save();
  }

  bool isFavPlayer(String id) =>
      favPlayers.any((e) => e.split('|').first == id);
}

class AppNotification {
  final String title, body;
  final DateTime time;
  bool read;
  AppNotification(this.title, this.body, this.time, {this.read = false});
  String encode() =>
      '${time.toIso8601String()}|${read ? 1 : 0}|$title|$body';
  static AppNotification? decode(String s) {
    final parts = s.split('|');
    if (parts.length < 4) return null;
    return AppNotification(parts[2], parts.sublist(3).join('|'),
        DateTime.tryParse(parts[0]) ?? DateTime.now(),
        read: parts[1] == '1');
  }
}

/// إشعارات داخل التطبيق (المرحلة 5): أهداف/بداية/نهاية مباريات المفضلة.
/// إشعارات الدفع الفورية FCM تأتي مع إعداد Firebase.
class NotificationsStore extends ChangeNotifier {
  static final NotificationsStore instance = NotificationsStore._();
  NotificationsStore._();

  bool goals = true,
      kickoff = true,
      halftime = true,
      fulltime = true,
      redCard = true,
      lineup = true,
      clubNews = false,
      transfers = false,
      news = false;
  Set<String> seenHeadlines = {};
  List<AppNotification> items = [];
  bool loaded = false;

  int get unread => items.where((n) => !n.read).length;

  Future<void> load() async {
    if (loaded) return;
    final p = await SharedPreferences.getInstance();
    goals = p.getBool('nGoals') ?? true;
    kickoff = p.getBool('nKickoff') ?? true;
    halftime = p.getBool('nHalftime') ?? true;
    fulltime = p.getBool('nFulltime') ?? true;
    redCard = p.getBool('nRedCard') ?? true;
    lineup = p.getBool('nLineup') ?? true;
    clubNews = p.getBool('nClubNews') ?? false;
    transfers = p.getBool('nTransfers') ?? false;
    news = p.getBool('nNews') ?? false;
    seenHeadlines = (p.getStringList('seenHeadlines') ?? const []).toSet();
    items = (p.getStringList('notifications') ?? const [])
        .map(AppNotification.decode)
        .whereType<AppNotification>()
        .toList();
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('nGoals', goals);
    await p.setBool('nKickoff', kickoff);
    await p.setBool('nHalftime', halftime);
    await p.setBool('nFulltime', fulltime);
    await p.setBool('nRedCard', redCard);
    await p.setBool('nLineup', lineup);
    await p.setBool('nClubNews', clubNews);
    await p.setBool('nTransfers', transfers);
    await p.setBool('nNews', news);
    await p.setStringList('seenHeadlines', seenHeadlines.take(100).toList());
    await p.setStringList(
        'notifications', items.take(50).map((n) => n.encode()).toList());
    notifyListeners();
  }

  Future<void> setSetting(String key, bool value) async {
    switch (key) {
      case 'goals':
        goals = value;
      case 'kickoff':
        kickoff = value;
      case 'halftime':
        halftime = value;
      case 'fulltime':
        fulltime = value;
      case 'redCard':
        redCard = value;
      case 'lineup':
        lineup = value;
      case 'clubNews':
        clubNews = value;
      case 'transfers':
        transfers = value;
      case 'news':
        news = value;
    }
    await _save();
  }

  Future<void> markHeadlineSeen(String headline) async {
    seenHeadlines.add(headline);
    await _save();
  }

  Future<void> add(String title, String body) async {
    items.insert(0, AppNotification(title, body, DateTime.now()));
    await _save();
  }

  Future<void> markAllRead() async {
    for (final n in items) {
      n.read = true;
    }
    await _save();
  }

  Future<void> clear() async {
    items = [];
    await _save();
  }
}

/// أخبار يضيفها المشرف محلياً من لوحة التحكم.
class AdminStore extends ChangeNotifier {
  static final AdminStore instance = AdminStore._();
  AdminStore._();
  List<(String, String)> customNews = []; // (title, body)
  bool loaded = false;

  Future<void> load() async {
    if (loaded) return;
    final p = await SharedPreferences.getInstance();
    customNews = (p.getStringList('customNews') ?? const [])
        .map((e) {
          final i = e.indexOf('|');
          return i < 0 ? (e, '') : (e.substring(0, i), e.substring(i + 1));
        })
        .toList();
    loaded = true;
    notifyListeners();
  }

  Future<void> addNews(String title, String body) async {
    customNews.insert(0, (title.trim(), body.trim()));
    final p = await SharedPreferences.getInstance();
    await p.setStringList(
        'customNews', customNews.map((e) => '${e.$1}|${e.$2}').toList());
    notifyListeners();
  }

  Future<void> removeNews(int index) async {
    customNews.removeAt(index);
    final p = await SharedPreferences.getInstance();
    await p.setStringList(
        'customNews', customNews.map((e) => '${e.$1}|${e.$2}').toList());
    notifyListeners();
  }
}

/// توقعات المباريات وتصويت الجمهور (محلي).
class PredictionsStore extends ChangeNotifier {
  static final PredictionsStore instance = PredictionsStore._();
  PredictionsStore._();
  Map<String, String> picks = {}; // matchId -> home|draw|away
  String pollVote = '';
  String pollDay = '';
  bool loaded = false;

  Future<void> load() async {
    if (loaded) return;
    final p = await SharedPreferences.getInstance();
    picks = {
      for (final e in (p.getStringList('predictions') ?? const []))
        if (e.contains('|')) e.split('|')[0]: e.split('|')[1]
    };
    pollVote = p.getString('pollVote') ?? '';
    pollDay = p.getString('pollDay') ?? '';
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(
        'predictions', picks.entries.map((e) => '${e.key}|${e.value}').toList());
    await p.setString('pollVote', pollVote);
    await p.setString('pollDay', pollDay);
    notifyListeners();
  }

  Future<void> pick(String matchId, String choice) async {
    picks[matchId] = choice;
    await _save();
  }

  String get todayKey {
    final d = DateTime.now();
    return '${d.year}-${d.month}-${d.day}';
  }

  bool get votedToday => pollDay == todayKey && pollVote.isNotEmpty;

  Future<void> vote(String choice) async {
    pollVote = choice;
    pollDay = todayKey;
    await _save();
  }

  /// نقاط التوقعات الصحيحة لمباريات منتهية (3 نقاط لكل توقع صحيح).
  int points(List<dynamic> matches) {
    var pts = 0;
    for (final m in matches) {
      final pick = picks[m.id];
      if (pick == null || !m.isFinished) continue;
      final actual = m.hs > m.as_
          ? 'home'
          : m.hs < m.as_
              ? 'away'
              : 'draw';
      if (pick == actual) pts += 3;
    }
    return pts;
  }
}
