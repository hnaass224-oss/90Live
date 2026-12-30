import 'dart:convert';

import 'package:http/http.dart' as http;

/// نموذج مباراة موحّد للبيانات الحقيقية والتجريبية.
class MatchItem {
  final String leagueAr, leagueEn, homeAr, homeEn, awayAr, awayEn, scorers;
  final int hs, as_, minute;
  final bool isLive;
  final String homeLogo, awayLogo, kickoff, state, leagueCode, id, homeId, awayId;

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
    this.homeId = '',
    this.awayId = '',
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
  LeagueInfo('fifa.world', 'كأس العالم', 'FIFA World Cup', '🌍'),
  LeagueInfo('uefa.euro', 'بطولة أوروبا', 'UEFA Euro', '🏆'),
  LeagueInfo('conmebol.america', 'كوبا أمريكا', 'Copa América', '🌎'),
  LeagueInfo('afc.champions', 'دوري أبطال آسيا', 'AFC Champions League', '🌏'),
  LeagueInfo('caf.champions', 'دوري أبطال أفريقيا', 'CAF Champions League', '🌍'),
  LeagueInfo('uefa.europa', 'الدوري الأوروبي', 'UEFA Europa League', '🟠'),
  // الدوري السوري غير متاح في مصدر البيانات الحالي بعد.
  LeagueInfo('', 'الدوري السوري', 'Syrian Premier League', '🇸🇾'),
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
  'Aston Villa': 'أستون فيلا',
  'Brighton & Hove Albion': 'برايتون',
  'West Ham United': 'وست هام',
  'Everton': 'إيفرتون',
  'Leeds United': 'ليدز يونايتد',
  'Wolverhampton Wanderers': 'وولفرهامبتون',
  'Crystal Palace': 'كريستال بالاس',
  'Fulham': 'فولهام',
  'Brentford': 'برينتفورد',
  'AFC Bournemouth': 'بورنموث',
  'Sevilla': 'إشبيلية',
  'Valencia': 'فالنسيا',
  'Villarreal': 'فياريال',
  'Real Sociedad': 'ريال سوسيداد',
  'Athletic Club': 'أتلتيك بلباو',
  'Inter': 'إنتر ميلان',
  'Lazio': 'لاتسيو',
  'Atalanta': 'أتالانتا',
  'RB Leipzig': 'لايبزيغ',
  'Bayer Leverkusen': 'باير ليفركوزن',
  'Marseille': 'مارسيليا',
  'Monaco': 'موناكو',
  'Lille': 'ليل',
  'Trabzonspor': 'طرابزون سبور',
  'Al Shabab': 'الشباب',
  'Al-Qadsiah': 'القادسية',
  'Al Qadsiah': 'القادسية',
  'Al Ettifaq': 'الاتفاق',
  'Al Fayha': 'الفيحاء',
  'Al Kholood': 'الخلود',
  'Al Hazem': 'الحزم',
  'Al Taawoun': 'التعاون',
  'Al Fateh': 'الفتح',
  'Al Riyadh': 'الرياض',
  'Al Okhdood': 'الأخدود',
  'Damac': 'ضمك',
  'Al Raed': 'الرائد',
  'Al Wehda': 'الوحدة',
  'Al Khaleej': 'الخليج',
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

  /// مباريات يوم محدد (إزاحة بالأيام من اليوم: -1 أمس، 0 اليوم، 1 غداً).
  static Future<List<MatchItem>> fetchMatchesForDate(int offsetDays) async {
    final d = DateTime.now().add(Duration(days: offsetDays));
    final ymd =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    final results = await Future.wait([
      for (final league in kLeagues)
        if (league.code.isNotEmpty) _fetchLeague(league, ymd),
    ]);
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
    String teamId(Map<String, dynamic> c) =>
        '${(c['team'] as Map<String, dynamic>?)?['id'] ?? ''}';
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
      homeId: teamId(home),
      awayId: teamId(away),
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
  static Future<List<(String, String, int, String, String)>> fetchStandings(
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
        return (arabicTeam(name), name, points, logo, '${team['id'] ?? ''}');
      }).toList();
    } catch (_) {
      return const [];
    }
  }
}

// ---------- تفاصيل المباراة ----------
class MatchEventItem {
  final String clock, type, text, team;
  final int period;
  final List<String> participants;
  const MatchEventItem(
      this.clock, this.type, this.text, this.team, this.period, this.participants);
}

class RosterPlayer {
  final String name, jersey, position, image, id;
  final Map<String, double> stats;
  const RosterPlayer(this.name, this.jersey, this.position,
      {this.image = '', this.stats = const {}, this.id = ''});

  /// تقييم تقريبي محسوب من إحصائيات اللاعب في المباراة.
  double get rating {
    if (stats.isEmpty) return 0;
    double v(String k) => stats[k] ?? 0;
    var r = 6.0 +
        v('totalGoals') * 1.2 +
        v('goalAssists') * 0.8 +
        v('saves') * 0.15 +
        v('shotsOnTarget') * 0.2 -
        v('yellowCards') * 0.3 -
        v('redCards') * 1.0 -
        v('foulsCommitted') * 0.05;
    return r.clamp(4.0, 10.0);
  }
}

class H2hMatch {
  final String date, home, away, score;
  const H2hMatch(this.date, this.home, this.away, this.score);
}

class StandingRow {
  final int rank;
  final String team, points, played;
  const StandingRow(this.rank, this.team, this.points, this.played);
}

class RosterTeam {
  final String name, formation;
  final List<RosterPlayer> starters, bench;
  const RosterTeam(this.name, this.formation, this.starters, this.bench);
}

class MatchDetailsData {
  final List<MatchEventItem> events;
  final Map<String, String> homeStats, awayStats;
  final List<RosterTeam> rosters;
  final List<String> homeLines, awayLines;
  final String h2hSummary;
  final List<H2hMatch> h2h;
  final List<StandingRow> standings;
  final List<NewsArticle> relatedNews;
  final List<(String, String)> commentary;
  const MatchDetailsData(this.events, this.homeStats, this.awayStats,
      this.rosters, this.homeLines, this.awayLines,
      {this.h2hSummary = '',
      this.h2h = const [],
      this.standings = const [],
      this.relatedNews = const [],
      this.commentary = const []});
  bool get isEmpty => events.isEmpty && rosters.isEmpty && homeStats.isEmpty;
}

class NewsArticle {
  final String headline, description, image, link, leagueAr, leagueEn, sport, type;
  final List<String> categories;
  final DateTime? published;
  const NewsArticle(this.headline, this.description, this.image, this.link,
      this.leagueAr, this.leagueEn, this.published,
      {this.sport = 'soccer', this.type = '', this.categories = const []});

  String get _h => headline.toLowerCase();
  bool get isTransfer =>
      _h.contains('transfer') || _h.contains('sign') || _h.contains('deal') ||
      _h.contains('move') || _h.contains('loan') || _h.contains('join');
  bool get isOtherSport => sport != 'soccer';
  bool get isAnalysis =>
      type.toLowerCase().contains('analysis') ||
      type.toLowerCase().contains('column') ||
      _h.contains('analysis') || _h.contains('rankings') ||
      _h.contains('power rankings') || _h.contains('predicted') ||
      _h.contains('preview') || _h.contains('talking points');
  bool get isNational =>
      _h.contains('national team') || _h.contains('world cup') ||
      _h.contains('euro 20') || _h.contains('copa america') ||
      categories.any((c) => c.toLowerCase().contains('national'));
  bool get isTournament =>
      leagueEn.contains('Champions') ||
      _h.contains('champions league') || _h.contains('premier league') ||
      _h.contains('la liga') || _h.contains('cup') || _h.contains('title race');
  static const _clubs = [
    'united', 'city', 'real madrid', 'barcelona', 'liverpool', 'arsenal',
    'chelsea', 'tottenham', 'bayern', 'psg', 'paris', 'inter', 'milan',
    'juventus', 'atletico', 'dortmund', 'newcastle', 'aston villa',
  ];
  bool get isClub =>
      _clubs.any((c) => _h.contains(c)) ||
      categories.any((c) => _clubs.any((k) => c.toLowerCase().contains(k)));
  bool get isPlayer => !isTransfer && categories.length >= 4;
}

extension LiveDataDetails on LiveData {
  static Future<MatchDetailsData?> fetchMatchDetails(
      String leagueCode, String eventId) async {
    if (leagueCode.isEmpty || eventId.isEmpty) return null;
    try {
      final res = await http
          .get(Uri.parse(
              'https://site.api.espn.com/apis/site/v2/sports/soccer/$leagueCode/summary?event=$eventId'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      final d = jsonDecode(res.body) as Map<String, dynamic>;

      final events = ((d['keyEvents'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map((e) => MatchEventItem(
                ((e['clock'] as Map<String, dynamic>?)?['displayValue']
                        as String?) ??
                    '',
                ((e['type'] as Map<String, dynamic>?)?['text'] as String?) ??
                    '',
                (e['text'] as String?) ?? '',
                ((e['team'] as Map<String, dynamic>?)?['displayName']
                        as String?) ??
                    '',
                ((e['period'] as Map<String, dynamic>?)?['number'] as int?) ??
                    0,
                ((e['participants'] as List?) ?? const [])
                    .cast<Map<String, dynamic>>()
                    .map((p) =>
                        ((p['athlete'] as Map<String, dynamic>?)?['displayName']
                                as String?) ??
                            '')
                    .where((n) => n.isNotEmpty)
                    .toList(),
              ))
          .toList();

      Map<String, String> statsOf(String homeAway) {
        final teams = (((d['boxscore'] as Map<String, dynamic>?)?['teams']
                as List?) ??
            const [])
            .cast<Map<String, dynamic>>();
        for (final t in teams) {
          if (t['homeAway'] == homeAway) {
            return {
              for (final s in ((t['statistics'] as List?) ?? const [])
                  .cast<Map<String, dynamic>>())
                '${s['name']}': '${s['displayValue'] ?? ''}'
            };
          }
        }
        return const {};
      }

      final rosters = ((d['rosters'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map((r) {
        RosterPlayer player(Map<String, dynamic> x) {
          final athlete = x['athlete'] as Map<String, dynamic>?;
          final jerseys = (athlete?['jerseyImages'] as List?) ?? const [];
          return RosterPlayer(
            (athlete?['displayName'] as String?) ?? '',
            '${x['jersey'] ?? ''}',
            ((x['position'] as Map<String, dynamic>?)?['abbreviation']
                    as String?) ??
                '',
            image: jerseys.isEmpty
                ? ''
                : (((jerseys.first as Map<String, dynamic>)['href'])
                        as String?) ??
                    '',
            id: '${athlete?['id'] ?? ''}',
            stats: {
              for (final st in ((x['stats'] as List?) ?? const [])
                  .cast<Map<String, dynamic>>())
                '${st['name']}': (st['value'] as num?)?.toDouble() ?? 0
            },
          );
        }
        final all = ((r['roster'] as List?) ?? const [])
            .cast<Map<String, dynamic>>();
        return RosterTeam(
          ((r['team'] as Map<String, dynamic>?)?['displayName'] as String?) ??
              '',
          (r['formation'] as String?) ?? '',
          all.where((x) => x['starter'] == true).map(player).toList(),
          all.where((x) => x['starter'] != true).map(player).toList(),
        );
      }).toList();

      List<String> linesOf(String homeAway) {
        final comps = (((d['header'] as Map<String, dynamic>?)?['competitions']
                as List?) ??
            const []);
        if (comps.isEmpty) return const [];
        final competitors =
            (((comps.first as Map<String, dynamic>)['competitors'] as List?) ??
                    const [])
                .cast<Map<String, dynamic>>();
        for (final c in competitors) {
          if (c['homeAway'] == homeAway) {
            return ((c['linescores'] as List?) ?? const [])
                .cast<Map<String, dynamic>>()
                .map((l) => '${l['displayValue'] ?? ''}')
                .toList();
          }
        }
        return const [];
      }

      // المواجهات السابقة
      var h2hSummary = '';
      final h2h = <H2hMatch>[];
      final series = (d['seasonseries'] as List?) ?? const [];
      if (series.isNotEmpty) {
        final s0 = series.first as Map<String, dynamic>;
        h2hSummary = (s0['summary'] as String?) ?? '';
        for (final ev in ((s0['events'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()) {
          final comps = ((ev['competitors'] as List?) ?? const [])
              .cast<Map<String, dynamic>>();
          String nameOf(String ha) {
            for (final c in comps) {
              if (c['homeAway'] == ha) {
                return ((c['team'] as Map<String, dynamic>?)?['displayName']
                        as String?) ??
                    '';
              }
            }
            return '';
          }

          String scoreOf(String ha) {
            for (final c in comps) {
              if (c['homeAway'] == ha) return '${c['score'] ?? ''}';
            }
            return '';
          }

          h2h.add(H2hMatch(
            ((ev['date'] as String?) ?? '').split('T').first,
            nameOf('home'),
            nameOf('away'),
            '${scoreOf('home')} - ${scoreOf('away')}',
          ));
        }
      }

      // ترتيب الدوري
      final standings = <StandingRow>[];
      final groups = (((d['standings'] as Map<String, dynamic>?)?['groups']
              as List?) ??
          const []);
      if (groups.isNotEmpty) {
        final entries = ((((groups.first as Map<String, dynamic>)['standings']
                    as Map<String, dynamic>?)?['entries'] as List?) ??
                const [])
            .cast<Map<String, dynamic>>();
        for (var i = 0; i < entries.length; i++) {
          final e = entries[i];
          String stat(String n) {
            for (final st in ((e['stats'] as List?) ?? const [])
                .cast<Map<String, dynamic>>()) {
              if (st['name'] == n) return '${st['displayValue'] ?? ''}';
            }
            return '';
          }

          standings.add(StandingRow(
              i + 1, (e['team'] as String?) ?? '', stat('points'),
              stat('gamesPlayed')));
        }
      }

      // أخبار متعلقة
      final related = (((d['news'] as Map<String, dynamic>?)?['articles']
                  as List?) ??
              const [])
          .cast<Map<String, dynamic>>()
          .map((a) {
        final images = (a['images'] as List?) ?? const [];
        return NewsArticle(
          (a['headline'] as String?) ?? '',
          (a['description'] as String?) ?? '',
          images.isEmpty
              ? ''
              : (((images.first as Map<String, dynamic>)['url']) as String?) ??
                  '',
          (((a['links'] as Map<String, dynamic>?)?['web']
                  as Map<String, dynamic>?)?['href'] as String?) ??
              '',
          'أخبار المباراة',
          'Match news',
          DateTime.tryParse((a['published'] as String?) ?? ''),
        );
      }).where((a) => a.headline.isNotEmpty).toList();

      return MatchDetailsData(
        events,
        statsOf('home'),
        statsOf('away'),
        rosters,
        linesOf('home'),
        linesOf('away'),
        h2hSummary: h2hSummary,
        h2h: h2h,
        standings: standings,
        relatedNews: related,
        commentary: ((d['commentary'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
            .map((c) => (
                  ((c['time'] as Map<String, dynamic>?)?['displayValue']
                          as String?) ??
                      '',
                  (c['text'] as String?) ?? '',
                ))
            .where((c) => c.$2.isNotEmpty)
            .toList()
            .reversed
            .toList(),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<List<NewsArticle>>? _newsCache;
  static DateTime? _newsAt;

  static Future<List<NewsArticle>> fetchNews({bool force = false}) {
    final fresh = _newsAt != null &&
        DateTime.now().difference(_newsAt!) < const Duration(minutes: 5);
    if (!force && fresh && _newsCache != null) return _newsCache!;
    _newsAt = DateTime.now();
    return _newsCache = _fetchNewsAll();
  }

  static Future<List<NewsArticle>> _fetchNewsAll() async {
    const sources = [
      ('soccer/eng.1', 'الدوري الإنجليزي', 'Premier League', 'soccer'),
      ('soccer/esp.1', 'الدوري الإسباني', 'LaLiga', 'soccer'),
      ('soccer/uefa.champions', 'دوري أبطال أوروبا', 'Champions League', 'soccer'),
      ('basketball/nba', 'كرة السلة NBA', 'NBA', 'basketball'),
      ('tennis/atp', 'التنس', 'Tennis', 'tennis'),
    ];
    final results = await Future.wait(sources.map((l) async {
      try {
        final res = await http
            .get(Uri.parse(
                'https://site.api.espn.com/apis/site/v2/sports/${l.$1}/news?limit=12'))
            .timeout(const Duration(seconds: 15));
        if (res.statusCode != 200) return const <NewsArticle>[];
        final d = jsonDecode(res.body) as Map<String, dynamic>;
        return ((d['articles'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
            .map((a) {
          final images = (a['images'] as List?) ?? const [];
          return NewsArticle(
            (a['headline'] as String?) ?? '',
            (a['description'] as String?) ?? '',
            images.isEmpty
                ? ''
                : (((images.first as Map<String, dynamic>)['url']) as String?) ??
                    '',
            (((a['links'] as Map<String, dynamic>?)?['web']
                    as Map<String, dynamic>?)?['href'] as String?) ??
                '',
            l.$2,
            l.$3,
            DateTime.tryParse((a['published'] as String?) ?? ''),
            sport: l.$4,
            type: (a['type'] as String?) ?? '',
            categories: ((a['categories'] as List?) ?? const [])
                .cast<Map<String, dynamic>>()
                .map((c) => (c['description'] as String?) ?? '')
                .where((c) => c.isNotEmpty)
                .toList(),
          );
        }).where((a) => a.headline.isNotEmpty).toList();
      } catch (_) {
        return const <NewsArticle>[];
      }
    }));
    final seen = <String>{};
    final all = results
        .expand((e) => e)
        .where((a) => seen.add(a.headline))
        .toList()
      ..sort((a, b) => (b.published ?? DateTime(2000))
          .compareTo(a.published ?? DateTime(2000)));
    return all;
  }
}


class LeaderItem {
  final String name, team, value, detail, id;
  const LeaderItem(this.name, this.team, this.value, this.detail, {this.id = ''});
}

extension LiveDataTournament on LiveData {
  /// الهدافون وصناع الأهداف: (goals, assists)
  static Future<(List<LeaderItem>, List<LeaderItem>)> fetchLeaders(
      String leagueCode) async {
    if (leagueCode.isEmpty) return (const <LeaderItem>[], const <LeaderItem>[]);
    try {
      final res = await http
          .get(Uri.parse(
              'https://site.api.espn.com/apis/site/v2/sports/soccer/$leagueCode/statistics'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return (const <LeaderItem>[], const <LeaderItem>[]);
      final d = jsonDecode(res.body) as Map<String, dynamic>;
      List<LeaderItem> cat(String name) {
        for (final c in ((d['stats'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()) {
          if (c['name'] == name) {
            return ((c['leaders'] as List?) ?? const [])
                .cast<Map<String, dynamic>>()
                .map((l) => LeaderItem(
                      ((l['athlete'] as Map<String, dynamic>?)?['displayName']
                              as String?) ??
                          '',
                      ((l['athlete'] as Map<String, dynamic>?)?['team']
                              as Map<String, dynamic>?)?['displayName']
                              as String? ??
                          '',
                      '${(l['value'] as num?)?.toInt() ?? ''}',
                      (l['displayValue'] as String?) ?? '',
                      id: '${(l['athlete'] as Map<String, dynamic>?)?['id'] ?? ''}',
                    ))
                .toList();
          }
        }
        return const [];
      }

      return (cat('goalsLeaders'), cat('assistsLeaders'));
    } catch (_) {
      return (const <LeaderItem>[], const <LeaderItem>[]);
    }
  }

  static Future<List<NewsArticle>> fetchLeagueNews(
      LeagueInfo league) async {
    if (league.code.isEmpty) return const [];
    try {
      final res = await http
          .get(Uri.parse(
              'https://site.api.espn.com/apis/site/v2/sports/soccer/${league.code}/news?limit=15'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return const [];
      final d = jsonDecode(res.body) as Map<String, dynamic>;
      return ((d['articles'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map((a) {
        final images = (a['images'] as List?) ?? const [];
        return NewsArticle(
          (a['headline'] as String?) ?? '',
          (a['description'] as String?) ?? '',
          images.isEmpty
              ? ''
              : (((images.first as Map<String, dynamic>)['url']) as String?) ??
                  '',
          (((a['links'] as Map<String, dynamic>?)?['web']
                  as Map<String, dynamic>?)?['href'] as String?) ??
              '',
          league.ar,
          league.en,
          DateTime.tryParse((a['published'] as String?) ?? ''),
        );
      }).where((a) => a.headline.isNotEmpty).toList();
    } catch (_) {
      return const [];
    }
  }
}

// ---------- صفحة النادي وصفحة اللاعب ----------
class ClubPlayer {
  final String id, name, jersey, position;
  final int age;
  const ClubPlayer(this.id, this.name, this.jersey, this.position, this.age);
}

class ClubData {
  final String name, logo, standingSummary, recordSummary;
  final Map<String, double> seasonStats;
  final List<ClubPlayer> squad;
  final List<MatchItem> fixtures;
  const ClubData(this.name, this.logo, this.standingSummary,
      this.recordSummary, this.seasonStats, this.squad, this.fixtures);
}

class PlayerData {
  final String name, age, citizenship, flag, club, position, jersey, height;
  final Map<String, String> stats;
  final List<(String, String, String)> career; // club, logo, seasons
  const PlayerData(this.name, this.age, this.citizenship, this.flag, this.club,
      this.position, this.jersey, this.height, this.stats, this.career);

  double get rating {
    double v(String k) =>
        double.tryParse((stats[k] ?? '').split(' ').first) ?? 0;
    final apps = v('starts-subIns');
    if (apps == 0) return 0;
    var r = 6.2 +
        (v('totalGoals') / apps) * 1.6 +
        (v('goalAssists') / apps) * 1.0 +
        (v('shotsOnTarget') / apps) * 0.25 -
        (v('yellowCards') / apps) * 0.4;
    return r.clamp(5.0, 10.0);
  }
}

extension LiveDataClubPlayer on LiveData {
  static Future<ClubData?> fetchClub(String leagueCode, String teamId) async {
    if (leagueCode.isEmpty || teamId.isEmpty) return null;
    // ملاحظة: نقطة teams/{id} لا ترسل CORS فتُحظر في الويب؛
    // نأخذ بيانات النادي من roster والترتيب من standings.
    final base =
        'https://site.api.espn.com/apis/site/v2/sports/soccer/$leagueCode/teams/$teamId';
    try {
      final results = await Future.wait([
        http.get(Uri.parse('$base/roster')).timeout(const Duration(seconds: 15)),
        http
            .get(Uri.parse('$base/schedule'))
            .timeout(const Duration(seconds: 15)),
        http
            .get(Uri.parse(
                'https://site.api.espn.com/apis/v2/sports/soccer/$leagueCode/standings'))
            .timeout(const Duration(seconds: 15)),
      ]);
      if (results[0].statusCode != 200) return null;
      final rosterData = jsonDecode(results[0].body) as Map<String, dynamic>;
      final team =
          (rosterData['team'] as Map<String, dynamic>?) ?? const {};
      final squad = ((rosterData['athletes'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map((a) => ClubPlayer(
                '${a['id'] ?? ''}',
                (a['displayName'] as String?) ?? '',
                '${a['jersey'] ?? ''}',
                ((a['position'] as Map<String, dynamic>?)?['name']
                        as String?) ??
                    '',
                (a['age'] as int?) ?? 0,
              ))
          .where((pl) => pl.name.isNotEmpty)
          .toList();

      final seasonStats = <String, double>{};
      if (results[2].statusCode == 200) {
        final d = jsonDecode(results[2].body) as Map<String, dynamic>;
        final children = (d['children'] as List?) ?? const [];
        if (children.isNotEmpty) {
          final entries = (((children.first as Map<String, dynamic>)['standings']
                      as Map<String, dynamic>?)?['entries'] as List?) ??
              const [];
          final list = entries.cast<Map<String, dynamic>>();
          for (var i = 0; i < list.length; i++) {
            final entry = list[i];
            final et = (entry['team'] as Map<String, dynamic>?) ?? const {};
            if ('${et['id']}' == teamId) {
              seasonStats['rank'] = (i + 1).toDouble();
              for (final st in ((entry['stats'] as List?) ?? const [])
                  .cast<Map<String, dynamic>>()) {
                seasonStats['${st['name']}'] =
                    (st['value'] as num?)?.toDouble() ?? 0;
              }
              break;
            }
          }
        }
      }

      var fixtures = const <MatchItem>[];
      if (results[1].statusCode == 200) {
        final d = jsonDecode(results[1].body) as Map<String, dynamic>;
        final league = kLeagues.firstWhere((l) => l.code == leagueCode,
            orElse: () => LeagueInfo(leagueCode, leagueCode, leagueCode, '⚽'));
        fixtures = ((d['events'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
            .map((e) => LiveData._parseEvent(league, e))
            .toList();
      }
      return ClubData(
        (team['displayName'] as String?) ?? '',
        (team['logo'] as String?) ?? '',
        (team['standingSummary'] as String?) ?? '',
        (team['recordSummary'] as String?) ?? '',
        seasonStats,
        squad,
        fixtures,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<PlayerData?> fetchPlayer(
      String leagueCode, String athleteId) async {
    if (leagueCode.isEmpty || athleteId.isEmpty) return null;
    final base =
        'https://site.web.api.espn.com/apis/common/v3/sports/soccer/$leagueCode/athletes/$athleteId';
    try {
      final results = await Future.wait([
        http.get(Uri.parse(base)).timeout(const Duration(seconds: 15)),
        http.get(Uri.parse('$base/bio')).timeout(const Duration(seconds: 15)),
      ]);
      if (results[0].statusCode != 200) return null;
      final a = (jsonDecode(results[0].body)
          as Map<String, dynamic>)['athlete'] as Map<String, dynamic>? ??
          const {};
      final stats = <String, String>{};
      final summary = a['statsSummary'] as Map<String, dynamic>?;
      for (final st in ((summary?['statistics'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()) {
        stats['${st['name']}'] = '${st['displayValue'] ?? ''}';
      }
      var career = const <(String, String, String)>[];
      if (results[1].statusCode == 200) {
        final d = jsonDecode(results[1].body) as Map<String, dynamic>;
        career = ((d['teamHistory'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
            .map((t) => (
                  (t['displayName'] as String?) ?? '',
                  (t['logo'] as String?) ?? '',
                  (t['seasons'] as String?) ?? '',
                ))
            .toList();
      }
      return PlayerData(
        (a['displayName'] as String?) ?? '',
        '${a['age'] ?? ''}',
        (a['citizenship'] as String?) ?? '',
        ((a['flag'] as Map<String, dynamic>?)?['href'] as String?) ?? '',
        ((a['team'] as Map<String, dynamic>?)?['displayName'] as String?) ??
            '',
        ((a['position'] as Map<String, dynamic>?)?['name'] as String?) ?? '',
        '${a['jersey'] ?? ''}',
        (a['displayHeight'] as String?) ?? '',
        stats,
        career,
      );
    } catch (_) {
      return null;
    }
  }
}

class VideoItem {
  final String headline, thumbnail, url;
  final int durationSec;
  const VideoItem(this.headline, this.thumbnail, this.url, this.durationSec);
  String get durationLabel =>
      '${durationSec ~/ 60}:${(durationSec % 60).toString().padLeft(2, '0')}';

  /// تصنيف الفيديو من عنوانه.
  String get category {
    final h = headline.toLowerCase();
    if (h.contains('highlight') || h.contains('recap') || h.contains('summary')) {
      return 'summary';
    }
    if (h.contains('goal')) return 'goals';
    if (h.contains('press conference') || h.contains('manager') ||
        h.contains('coach')) {
      return 'press';
    }
    if (h.contains('interview') || h.contains('speaks') || h.contains('reacts')) {
      return 'interview';
    }
    if (h.contains('best') || h.contains('top ') || h.contains('moments')) {
      return 'best';
    }
    return 'analysis';
  }
}

extension LiveDataVideos on LiveData {
  static Future<List<VideoItem>>? _videosCache;

  /// فيديوهات حقيقية من ملخصات مباريات اليوم والغد.
  static Future<List<VideoItem>> fetchVideos() {
    return _videosCache ??= _fetchVideos();
  }

  static Future<List<VideoItem>> _fetchVideos() async {
    final matches = await LiveData.fetchMatches();
    final targets = matches.where((m) => m.isReal).take(14).toList();
    final results = await Future.wait(targets.map((m) async {
      try {
        final res = await http
            .get(Uri.parse(
                'https://site.api.espn.com/apis/site/v2/sports/soccer/${m.leagueCode}/summary?event=${m.id}'))
            .timeout(const Duration(seconds: 15));
        if (res.statusCode != 200) return const <VideoItem>[];
        final d = jsonDecode(res.body) as Map<String, dynamic>;
        return ((d['videos'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
            .map((v) => VideoItem(
                  (v['headline'] as String?) ?? '',
                  (v['thumbnail'] as String?) ?? '',
                  'https://www.espn.com/video/clip/_/id/${v['id']}',
                  (v['duration'] as int?) ?? 0,
                ))
            .where((v) => v.headline.isNotEmpty)
            .toList();
      } catch (_) {
        return const <VideoItem>[];
      }
    }));
    final seen = <String>{};
    return results.expand((e) => e).where((v) => seen.add(v.url)).toList();
  }
}


/// خادم 90Live على Render (مجاني) — أخبار وإعلانات من لوحة الإدارة لاحقاً.
class ServerApi {
  static const base = 'https://nine0live-server.onrender.com';
  static Future<List<Map<String, dynamic>>> fetchServerNews() async {
    try {
      final r = await http
          .get(Uri.parse('$base/news'))
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return const [];
      final list = jsonDecode(utf8.decode(r.bodyBytes)) as List;
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return const [];
    }
  }
}
