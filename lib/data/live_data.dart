import 'dart:convert';

import 'package:http/http.dart' as http;

/// نموذج مباراة موحّد للبيانات الحقيقية والتجريبية.
class MatchItem {
  final String leagueAr, leagueEn, homeAr, homeEn, awayAr, awayEn, scorers;
  final int hs, as_, minute;
  final bool isLive;
  final String homeLogo, awayLogo, kickoff, state, leagueCode, id;

  const MatchItem(
    this.leagueAr,
    this.leagueEn,
    this.homeAr,
    this.homeEn,
    this.awayAr,
    this.awayEn,
    this.hs,
    this.as_,
    this.minute,
    this.isLive,
    this.scorers, {
    this.homeLogo = '',
    this.awayLogo = '',
    this.kickoff = '',
    this.state = '',
    this.leagueCode = '',
    this.id = '',
  });

  bool get isReal => state.isNotEmpty;
  bool get isFinished => state == 'post';
  bool get isUpcoming => state == 'pre';
}

class LeagueInfo {
  final String code, ar, en, emoji;
  const LeagueInfo(this.code, this.ar, this.en, this.emoji);
}

/// البطولات المدعومة في المرحلة الثانية.
const kLeagues = <LeagueInfo>[
  LeagueInfo('uefa.champions', 'دوري أبطال أوروبا', 'UEFA Champions League', '⭐'),
  LeagueInfo('eng.1', 'الدوري الإنجليزي', 'Premier League', '🦁'),
  LeagueInfo('esp.1', 'الدوري الإسباني', 'LaLiga', '🇪🇸'),
  LeagueInfo('ita.1', 'الدوري الإيطالي', 'Serie A', '🇮🇹'),
  LeagueInfo('ger.1', 'الدوري الألماني', 'Bundesliga', '🇩🇪'),
  LeagueInfo('fra.1', 'الدوري الفرنسي', 'Ligue 1', '🇫🇷'),
  LeagueInfo('tur.1', 'الدوري التركي', 'Turkish Super Lig', '🇹🇷'),
  LeagueInfo('ksa.1', 'الدوري السعودي', 'Saudi Pro League', '🇸🇦'),
];

/// أسماء عربية لأشهر الفرق؛ غيرها يظهر بالإنجليزية كما يرد من المصدر.
const kArabicTeams = <String, String>{
  'Real Madrid': 'ريال مدريد',
  'Barcelona': 'برشلونة',
  'Atlético Madrid': 'أتلتيكو مدريد',
  'Atletico Madrid': 'أتلتيكو مدريد',
  'Manchester City': 'مانشستر سيتي',
  'Manchester United': 'مانشستر يونايتد',
  'Liverpool': 'ليفربول',
  'Arsenal': 'أرسنال',
  'Chelsea': 'تشيلسي',
  'Tottenham Hotspur': 'توتنهام',
  'Newcastle United': 'نيوكاسل',
  'Bayern Munich': 'بايرن ميونخ',
  'Borussia Dortmund': 'بوروسيا دورتموند',
  'Paris Saint-Germain': 'باريس سان جيرمان',
  'Inter Milan': 'إنتر ميلان',
  'AC Milan': 'ميلان',
  'Juventus': 'يوفنتوس',
  'Napoli': 'نابولي',
  'Roma': 'روما',
  'Galatasaray': 'غلطة سراي',
  'Fenerbahçe': 'فنربخشة',
  'Fenerbahce': 'فنربخشة',
  'Besiktas': 'بشكتاش',
  'Beşiktaş': 'بشكتاش',
  'Al-Hilal': 'الهلال',
  'Al-Nassr': 'النصر',
  'Al-Ittihad': 'الاتحاد',
  'Al-Ahli': 'الأهلي',
};

String arabicTeam(String en) => kArabicTeams[en] ?? en;

/// مصدر النتائج الحقيقية: واجهة ESPN العامة (بدون مفتاح).
/// عند فشل الجلب ترجع القوائم فارغة ويعرض التطبيق البيانات التجريبية.
class LiveData {
  static const _base = 'https://site.api.espn.com/apis/site/v2/sports/soccer';
  static const _standingsBase = 'https://site.api.espn.com/apis/v2/sports/soccer';

  static Future<List<MatchItem>>? _cache;
  static DateTime? _cacheAt;

  /// مباريات اليوم والغد لكل البطولات، مع كاش دقيقة واحدة.
  static Future<List<MatchItem>> fetchMatches({bool force = false}) {
    final fresh = _cacheAt != null &&
        DateTime.now().difference(_cacheAt!) < const Duration(minutes: 1);
    if (!force && fresh && _cache != null) return _cache!;
    _cacheAt = DateTime.now();
    return _cache = _fetchAll();
  }

  static Future<List<MatchItem>> _fetchAll() async {
    final now = DateTime.now();
    String ymd(DateTime d) =>
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    final dates = [ymd(now), ymd(now.add(const Duration(days: 1)))];
    final jobs = <Future<List<MatchItem>>>[
      for (final league in kLeagues)
        for (final date in dates) _fetchLeague(league, date),
    ];
    final results = await Future.wait(jobs);
    final seen = <String>{};
    final all = results
        .expand((e) => e)
        .where((m) => m.id.isEmpty || seen.add(m.id))
        .toList();
    int rank(MatchItem m) => m.isLive ? 0 : (m.isUpcoming ? 1 : 2);
    all.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.kickoff.compareTo(b.kickoff);
    });
    return all;
  }

  static Future<List<MatchItem>> _fetchLeague(
      LeagueInfo league, String date) async {
    try {
      final res = await http
          .get(Uri.parse('$_base/${league.code}/scoreboard?dates=$date'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return const [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final events = (data['events'] as List?) ?? const [];
      return events.map((e) => _parseEvent(league, e as Map<String, dynamic>)).toList();
    } catch (_) {
      return const [];
    }
  }

  static MatchItem _parseEvent(LeagueInfo league, Map<String, dynamic> e) {
    final comp = ((e['competitions'] as List?)?.first ?? const {}) as Map<String, dynamic>;
    final competitors = ((comp['competitors'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();
    Map<String, dynamic> side(String ha) => competitors.firstWhere(
          (c) => c['homeAway'] == ha,
          orElse: () => competitors.isEmpty ? const {} : competitors.first,
        );
    final home = side('home');
    final away = side('away');
    String teamName(Map<String, dynamic> c) =>
        ((c['team'] as Map<String, dynamic>?)?['displayName'] as String?) ?? '';
    String teamLogo(Map<String, dynamic> c) =>
        ((c['team'] as Map<String, dynamic>?)?['logo'] as String?) ?? '';
    int score(Map<String, dynamic> c) =>
        int.tryParse('${c['score'] ?? 0}') ?? 0;

    final status = (e['status'] as Map<String, dynamic>?) ?? const {};
    final type = (status['type'] as Map<String, dynamic>?) ?? const {};
    final state = (type['state'] as String?) ?? '';
    final clock = (status['displayClock'] as String?) ?? '';
    final minute = int.tryParse(clock.replaceAll(RegExp(r"[^0-9]"), '')) ?? 0;

    final date = DateTime.tryParse((e['date'] as String?) ?? '')?.toLocal();
    final kickoff = date == null
        ? ''
        : '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    final scorers = _scorers(comp);
    final homeEn = teamName(home);
    final awayEn = teamName(away);
    return MatchItem(
      league.ar,
      league.en,
      arabicTeam(homeEn),
      homeEn,
      arabicTeam(awayEn),
      awayEn,
      score(home),
      score(away),
      minute,
      state == 'in',
      scorers.isNotEmpty ? scorers : kickoff,
      homeLogo: teamLogo(home),
      awayLogo: teamLogo(away),
      kickoff: kickoff,
      state: state,
      leagueCode: league.code,
      id: '${e['id'] ?? ''}',
    );
  }

  static String _scorers(Map<String, dynamic> comp) {
    final details = (comp['details'] as List?) ?? const [];
    final goals = <String>[];
    for (final d in details.cast<Map<String, dynamic>>()) {
      final type = ((d['type'] as Map<String, dynamic>?)?['text'] as String?) ?? '';
      if (!type.toLowerCase().contains('goal')) continue;
      final clock =
          ((d['clock'] as Map<String, dynamic>?)?['displayValue'] as String?) ?? '';
      final athletes = (d['athletesInvolved'] as List?) ?? const [];
      final name = athletes.isEmpty
          ? ''
          : (((athletes.first as Map<String, dynamic>)['displayName']) as String?) ?? '';
      if (name.isNotEmpty) goals.add("$name $clock");
    }
    return goals.join(' • ');
  }

  /// ترتيب دوري: (الاسم بالعربية، الاسم بالإنجليزية، النقاط، الشعار)
  static Future<List<(String, String, int, String)>> fetchStandings(
      String leagueCode) async {
    try {
      final res = await http
          .get(Uri.parse('$_standingsBase/$leagueCode/standings'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return const [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final children = (data['children'] as List?) ?? const [];
      if (children.isEmpty) return const [];
      final entries = (((children.first as Map<String, dynamic>)['standings']
                  as Map<String, dynamic>?)?['entries'] as List?) ??
          const [];
      return entries.cast<Map<String, dynamic>>().map((entry) {
        final team = (entry['team'] as Map<String, dynamic>?) ?? const {};
        final name = (team['displayName'] as String?) ?? '';
        final logos = (team['logos'] as List?) ?? const [];
        final logo = logos.isEmpty
            ? ''
            : (((logos.first as Map<String, dynamic>)['href']) as String?) ?? '';
        var points = 0;
        for (final s in ((entry['stats'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()) {
          if (s['name'] == 'points') {
            points = ((s['value'] as num?) ?? 0).toInt();
          }
        }
        return (arabicTeam(name), name, points, logo);
      }).toList();
    } catch (_) {
      return const [];
    }
  }
}
