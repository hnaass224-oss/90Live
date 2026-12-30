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
}
