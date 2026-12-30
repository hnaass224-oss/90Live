import 'dart:async';

import 'package:flutter/material.dart';

import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/live_data.dart';
import 'data/user_store.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  UserStore.instance.load();
  NotificationsStore.instance.load();
  AdminStore.instance.load();
  PredictionsStore.instance.load();
  runApp(const NinetyLiveApp());
}

// ---------- الهوية البصرية ----------
const kBlack = Color(0xFF050705);
const kNavy = Color(0xFF0A0F0A);
const kNavyCard = Color(0xFF121812);
const kNeon = Color(0xFFB6FF00); // ليموني نيون
const kElectric = Color(0xFF00C2FF); // أزرق كهربائي
const kGold = Color(0xFFFFC531);

const kStadiumImg =
    'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=1600&q=80&auto=format&fit=crop';
const kBallImg =
    'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?w=1200&q=80&auto=format&fit=crop';
const kPlayerImg =
    'https://images.unsplash.com/photo-1560272564-c83b66b1ad12?w=1200&q=80&auto=format&fit=crop';
const kFansImg =
    'https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?w=1200&q=80&auto=format&fit=crop';

// ---------- الترجمة ----------
class S {
  final bool ar;
  const S(this.ar);
  String get appName => '90Live';
  String get tagline => ar ? 'نتائج مباشرة .. أخبار حصرية .. تغطية شاملة' : 'Live scores .. Exclusive news .. Full coverage';
  String get home => ar ? 'الرئيسية' : 'Home';
  String get matches => ar ? 'المباريات' : 'Matches';
  String get news => ar ? 'الأخبار' : 'News';
  String get tournaments => ar ? 'البطولات' : 'Tournaments';
  String get videos => ar ? 'الفيديوهات' : 'Videos';
  String get todayMatches => ar ? 'مباريات اليوم' : "Today's matches";
  String get topNews => ar ? 'أهم الأخبار' : 'Top news';
  String get live => ar ? 'مباشر' : 'LIVE';
  String get matchDetails => ar ? 'تفاصيل المباراة' : 'Match details';
  String get events => ar ? 'الأحداث' : 'Events';
  String get stats => ar ? 'الإحصائيات' : 'Stats';
  String get lineup => ar ? 'التشكيلة' : 'Lineup';
  String get possession => ar ? 'الاستحواذ' : 'Possession';
  String get standings => ar ? 'الترتيب' : 'Standings';
  String get points => ar ? 'النقاط' : 'Pts';
  String get team => ar ? 'الفريق' : 'Team';
  String get allNews => ar ? 'كل الأخبار' : 'All news';
  String get football => ar ? 'كرة القدم' : 'Football';
  String get transfers => ar ? 'الانتقالات' : 'Transfers';
  String get europe => ar ? 'أوروبا' : 'Europe';
  String get world => ar ? 'العالمية' : 'World';
  String get arab => ar ? 'العربية' : 'Arab';
  String get allTournaments => ar ? 'جميع البطولات' : 'All tournaments';
  String get breaking => ar ? 'عاجل' : 'Breaking';
  String get liveNow => ar ? 'المباريات المباشرة الآن' : 'Live now';
  String get noLive => ar ? 'لا توجد مباريات مباشرة الآن' : 'No live matches right now';
  String get todayTomorrow => ar ? 'مباريات اليوم والغد' : 'Today & tomorrow';
  String get topTournaments => ar ? 'أهم البطولات' : 'Top tournaments';
  String get latestNews => ar ? 'آخر الأخبار الرياضية' : 'Latest sports news';
  String get mostWatched => ar ? 'المباريات الأكثر مشاهدة' : 'Most watched';
  String get selectedVideos => ar ? 'فيديوهات وأهداف مختارة' : 'Selected videos & goals';
  String get topLeaguesTable => ar ? 'جدول ترتيب أهم الدوريات' : 'Top leagues table';
  String get finished => ar ? 'انتهت' : 'FT';
  String get notifications => ar ? 'الإشعارات' : 'Notifications';
  String get search => ar ? 'البحث' : 'Search';
  String get demoNote => ar
      ? 'تعذّر جلب النتائج الحقيقية — تُعرض بيانات تجريبية'
      : 'Could not load live scores — showing demo data';
}

// ---------- البيانات التجريبية ----------
const kMatches = <MatchItem>[
  MatchItem('دوري أبطال أوروبا', 'Champions League', 'ريال مدريد', 'Real Madrid',
      'مانشستر سيتي', 'Man City', 2, 1, 82, true, "فينيسيوس 76' • هالاند 52'"),
  MatchItem('الدوري الألماني', 'Bundesliga', 'بيشاكتاش', 'Besiktas', 'بايرن ميونخ',
      'Bayern Munich', 0, 0, 2, true, '15:00'),
  MatchItem('الدوري الإنجليزي', 'Premier League', 'ليفربول', 'Liverpool', 'أرسنال',
      'Arsenal', 1, 1, 64, true, "صلاح 31' • ساكا 58'"),
  MatchItem('الدوري الإسباني', 'LaLiga', 'برشلونة', 'Barcelona', 'أتلتيكو مدريد',
      'Atletico Madrid', 0, 0, 0, false, '22:00'),
];

class NewsItem {
  final String titleAr, titleEn, timeAr, timeEn, img;
  const NewsItem(this.titleAr, this.titleEn, this.timeAr, this.timeEn, this.img);
}

const kNews = <NewsItem>[
  NewsItem('الريال يواصل الصدارة بفوز مثير على السيتي', 'Real Madrid stay top after thrilling win over City',
      'قبل ساعة', '1h ago', kStadiumImg),
  NewsItem('صلاح يتألق ويقود ليفربول للفوز في الدوري', 'Salah shines as Liverpool win in the league',
      'قبل ساعتين', '2h ago', kPlayerImg),
  NewsItem('قرعة نارية لدوري أبطال أوروبا', 'Blockbuster Champions League draw',
      'قبل 3 ساعات', '3h ago', kBallImg),
  NewsItem('مبابي يقترب من ريال مدريد', 'Mbappe close to Real Madrid',
      'قبل ساعتين', '2h ago', kFansImg),
];


const kStandings = <(String, String, int)>[
  ('ليفربول', 'Liverpool', 45),
  ('أرسنال', 'Arsenal', 44),
  ('توتنهام', 'Tottenham', 40),
  ('تشيلسي', 'Chelsea', 37),
  ('مانشستر سيتي', 'Man City', 36),
  ('نيوكاسل', 'Newcastle', 35),
];

// ---------- التطبيق ----------
class NinetyLiveApp extends StatefulWidget {
  const NinetyLiveApp({super.key});
  @override
  State<NinetyLiveApp> createState() => _NinetyLiveAppState();
}

class _NinetyLiveAppState extends State<NinetyLiveApp> {
  bool _ar = true;
  ThemeMode _mode = ThemeMode.dark;

  ThemeData _theme(Brightness b) {
    final dark = b == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: kNeon,
      brightness: b,
      primary: kNeon,
      secondary: kElectric,
      surface: dark ? kNavyCard : Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? kBlack : const Color(0xFFF2F6FF),
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? kNavy : Colors.white,
        foregroundColor: dark ? Colors.white : kNavy,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: dark ? kNavyCard : Colors.white,
        elevation: dark ? 0 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: dark ? kNeon.withValues(alpha: .18) : Colors.transparent),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? kNavy : Colors.white,
        indicatorColor: kNeon,
        labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 12)),
      ),
      chipTheme: ChipThemeData(
        selectedColor: kNeon,
        backgroundColor: dark ? kNavyCard : const Color(0xFFE3ECFF),
        labelStyle: TextStyle(color: dark ? Colors.white : kNavy),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S(_ar);
    return MaterialApp(
      title: '90Live',
      debugShowCheckedModeBanner: false,
      locale: Locale(_ar ? 'ar' : 'en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _mode,
      builder: (context, child) => ListenableBuilder(
        listenable: UserStore.instance,
        builder: (context, _) {
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(
                  UserStore.instance.tvMode ? 1.35 : 1.0),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
      home: HomeShell(
        s: s,
        onToggleLang: () => setState(() => _ar = !_ar),
        onToggleTheme: () =>
            setState(() => _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark),
        isDark: _mode == ThemeMode.dark,
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final S s;
  final VoidCallback onToggleLang, onToggleTheme;
  final bool isDark;
  const HomeShell({
    super.key,
    required this.s,
    required this.onToggleLang,
    required this.onToggleTheme,
    required this.isDark,
  });
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  Timer? _alertTimer;
  Map<String, MatchItem> _prev = {};

  @override
  void initState() {
    super.initState();
    _welcome();
    _checkAlerts();
    _alertTimer =
        Timer.periodic(const Duration(minutes: 1), (_) => _checkAlerts());
  }

  @override

  Future<void> _welcome() async {
    final p = await SharedPreferences.getInstance();
    if (p.getBool('welcomed') ?? false) return;
    await p.setBool('welcomed', true);
    if (!mounted) return;
    final s = widget.s;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kNavyCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text('👑 90Live',
            style: TextStyle(color: kNeon, fontWeight: FontWeight.w900)),
        content: Text(s.ar
            ? 'أهلاً بك في 90Live!\n\n⚽ نتائج مباشرة لحظة بلحظة\n📰 أخبار وصور وفيديوهات\n🏆 بطولات وترتيب وهدافون\n⭐ اختر فرقك المفضلة وفعّل إشعارات الأهداف'
            : 'Welcome to 90Live!\n\n⚽ Live scores moment by moment\n📰 News, photos and videos\n🏆 Tournaments, tables and scorers\n⭐ Pick favourite teams and enable goal alerts'),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: kNeon, foregroundColor: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.ar ? 'ابدأ الآن 🚀' : 'Get started 🚀'),
          ),
        ],
      ),
    );
  }

  void dispose() {
    _alertTimer?.cancel();
    super.dispose();
  }

  bool _isFav(MatchItem m) {
    final u = UserStore.instance;
    return u.favMatches.contains(m.id) ||
        u.favTeams.contains(m.homeAr) ||
        u.favTeams.contains(m.awayAr) ||
        u.favLeagues.contains(m.leagueCode);
  }

  final Set<String> _seenEvents = {};
  final Set<String> _lineupNotified = {};

  Future<void> _notify(String headline, String body) async {
    final s = widget.s;
    final title = s.ar ? '90Live إشعار مباشر' : '90Live live alert';
    await NotificationsStore.instance.add(title, '$headline\n$body');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$headline  $body')),
      );
    }
  }

  Future<void> _checkAlerts() async {
    final matches = await LiveData.fetchMatches(force: _prev.isNotEmpty);
    final s = widget.s;
    final store = NotificationsStore.instance;
    for (final m in matches) {
      if (!_isFav(m)) continue;
      final prev = _prev[m.id];
      final score = '${m.hs} - ${m.as_}';
      final label =
          '${s.ar ? m.homeAr : m.homeEn} $score ${s.ar ? m.awayAr : m.awayEn}';
      if (prev != null) {
        if (store.goals && (m.hs != prev.hs || m.as_ != prev.as_)) {
          await _notify(
              s.ar ? '$score تم تسجيل هدف! ⚽' : '$score Goal! ⚽',
              s.ar
                  ? 'هدف لصالح الفريق الذي تتابعه. $label'
                  : 'A goal in a match you follow. $label');
        } else if (store.kickoff && prev.isUpcoming && m.isLive) {
          await _notify(s.ar ? '🏁 بدأت المباراة' : '🏁 Kickoff', label);
        } else if (store.fulltime && prev.isLive && m.isFinished) {
          await _notify(
              s.ar ? '⏱ انتهت المباراة $score' : '⏱ Full time $score', label);
        }
      }
      // أحداث تفصيلية: نهاية الشوط الأول، بطاقة حمراء، التشكيلة
      if ((store.halftime || store.redCard || store.lineup) &&
          (m.isLive || m.isUpcoming)) {
        final d = await LiveDataDetails.fetchMatchDetails(m.leagueCode, m.id);
        if (d != null) {
          for (final e in d.events) {
            final key = '${m.id}|${e.clock}|${e.type}|${e.participants}';
            if (_seenEvents.contains(key)) continue;
            final firstCheck = _prev.isEmpty;
            _seenEvents.add(key);
            if (firstCheck) continue;
            final type = e.type.toLowerCase();
            if (store.halftime && type.contains('halftime')) {
              await _notify(
                  s.ar
                      ? '⏱ نهاية الشوط الأول $score'
                      : '⏱ Half time $score',
                  label);
            } else if (store.redCard && type.contains('red')) {
              await _notify(
                  s.ar ? '🟥 بطاقة حمراء!' : '🟥 Red card!',
                  '${e.participants.join(' ')} • $label');
            }
          }
          if (store.lineup &&
              m.isUpcoming &&
              d.rosters.any((r) => r.starters.isNotEmpty) &&
              !_lineupNotified.contains(m.id)) {
            final firstCheck = _prev.isEmpty;
            _lineupNotified.add(m.id);
            if (!firstCheck) {
              await _notify(
                  s.ar ? '📋 صدرت تشكيلة الفريق' : '📋 Lineup announced',
                  label);
            }
          }
        }
      }
    }
    _prev = {for (final m in matches) m.id: m};

    // أخبار النادي المفضل والانتقالات
    if (store.clubNews || store.transfers) {
      final articles = await LiveDataDetails.fetchNews();
      final favs = UserStore.instance.favTeams;
      for (final a in articles.take(10)) {
        if (store.seenHeadlines.contains(a.headline)) continue;
        final isClub = favs.any((team) =>
            a.headline.contains(team) ||
            a.categories.any((c) => arabicTeam(c) == team));
        final firstCheck = store.seenHeadlines.isEmpty;
        await store.markHeadlineSeen(a.headline);
        if (firstCheck) continue;
        if (store.clubNews && isClub) {
          await _notify(
              s.ar ? '📰 خبر عن ناديك المفضل' : '📰 Your club news',
              a.headline);
        } else if (store.transfers && a.isTransfer) {
          await _notify(
              s.ar ? '🔁 خبر انتقالات' : '🔁 Transfer news', a.headline);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final pages = [
      HomePage(s: s),
      MatchesPage(s: s),
      NewsPage(s: s),
      TournamentsPage(s: s),
      FavouritesPage(s: s),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('👑 ', style: TextStyle(fontSize: 18)),
            Text(s.appName,
                style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .5)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.search,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SearchPage(s: s)),
            ),
            icon: const Icon(Icons.search),
          ),
          ListenableBuilder(
            listenable: NotificationsStore.instance,
            builder: (context, _) => IconButton(
              tooltip: s.notifications,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => NotificationsPage(s: s)),
              ),
              icon: Badge(
                backgroundColor: Colors.red,
                isLabelVisible: NotificationsStore.instance.unread > 0,
                label: Text('${NotificationsStore.instance.unread}'),
                child: const Icon(Icons.notifications_outlined),
              ),
            ),
          ),
          IconButton(
            tooltip: s.ar ? 'حسابي والمفضلة' : 'Account & favourites',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AccountPage(s: s)),
            ),
          ),
          IconButton(
            tooltip: s.ar ? 'الإعدادات' : 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => SettingsPage(
                      s: s,
                      onToggleLang: widget.onToggleLang,
                      onToggleTheme: widget.onToggleTheme,
                      isDark: widget.isDark)),
            ),
          ),
          IconButton(
            tooltip: s.ar ? 'English' : 'العربية',
            onPressed: widget.onToggleLang,
            icon: const Icon(Icons.language),
          ),
          IconButton(
            tooltip: widget.isDark ? 'Light' : 'Dark',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, .03), end: Offset.zero).animate(anim),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: UserStore.instance,
        builder: (context, _) => NavigationBar(
        indicatorColor: [kNeon, kElectric, kGold]
            [UserStore.instance.accentIndex.clamp(0, 2)]
            .withValues(alpha: .35),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: s.home),
          NavigationDestination(icon: const Icon(Icons.sports_soccer_outlined), selectedIcon: const Icon(Icons.sports_soccer), label: s.matches),
          NavigationDestination(icon: const Icon(Icons.newspaper_outlined), selectedIcon: const Icon(Icons.newspaper), label: s.news),
          NavigationDestination(icon: const Icon(Icons.emoji_events_outlined), selectedIcon: const Icon(Icons.emoji_events), label: s.tournaments),
          NavigationDestination(icon: const Icon(Icons.star_border), selectedIcon: const Icon(Icons.star), label: s.ar ? 'المفضلة' : 'Favourites'),
        ],
        ),
      ),
    );
  }
}

// ---------- عناصر مشتركة ----------
class NetImage extends StatelessWidget {
  final String url;
  final double height;
  const NetImage(this.url, {super.key, this.height = 170});
  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (c, child, p) => p == null
          ? child
          : Container(
              height: height,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [kNavy, kElectric]),
              ),
              child: const Center(child: CircularProgressIndicator(color: kNeon)),
            ),
      errorBuilder: (c, e, st) => Container(
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [kNavy, Color(0xFF123A7A), kElectric]),
        ),
        child: const Center(
          child: Text('⚽ 90Live',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
        ),
      ),
    );
  }
}

Widget responsive(BuildContext context, Widget child) {
  return LayoutBuilder(builder: (context, c) {
    final limit = UserStore.instance.tvMode ? 1400.0 : 900.0;
    final maxW = c.maxWidth > limit ? limit : c.maxWidth;
    return Center(child: SizedBox(width: maxW, child: child));
  });
}

void openMatch(BuildContext context, S s, MatchItem m) {
  Navigator.of(context).push(PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (_, _, _) => MatchDetailsPage(s: s, match: m),
    transitionsBuilder: (_, anim, _, child) => FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, .06), end: Offset.zero)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  ));
}

/// تشكيلة على ملعب — مستوحاة من صور التصميم
class PitchView extends StatelessWidget {
  final RosterTeam team;
  const PitchView({super.key, required this.team});
  @override
  Widget build(BuildContext context) {
    final rows = <List<RosterPlayer>>[];
    final parts = team.formation
        .split('-')
        .map((e) => int.tryParse(e.trim()) ?? 0)
        .where((e) => e > 0)
        .toList();
    var idx = 0;
    List<RosterPlayer> take(int n) {
      final r = team.starters.skip(idx).take(n).toList();
      idx += r.length;
      return r;
    }
    if (team.starters.isNotEmpty) rows.add(take(1));
    if (parts.isEmpty) {
      while (idx < team.starters.length) {
        rows.add(take(4));
      }
    } else {
      for (final n in parts) {
        rows.add(take(n));
      }
      if (idx < team.starters.length) rows.add(take(11));
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF14532D), Color(0xFF166534), Color(0xFF14532D)],
        ),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          for (final row in rows.reversed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final pl in row)
                    SizedBox(
                      width: 64,
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: kBlack,
                            foregroundColor: kNeon,
                            child: Text(pl.jersey,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 13)),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            pl.name.split(' ').last,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                shadows: [Shadow(blurRadius: 4)]),
                          ),
                          if (pl.rating > 0)
                            Text('⭐${pl.rating.toStringAsFixed(1)}',
                                style: const TextStyle(
                                    color: kGold, fontSize: 10)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class MatchCard extends StatelessWidget {
  final S s;
  final MatchItem m;
  const MatchCard({super.key, required this.s, required this.m});

  Widget _team(String name, String logo) => Column(
        children: [
          if (logo.isNotEmpty)
            Image.network(logo,
                width: 40,
                height: 40,
                errorBuilder: (_, _, _) => const Text('⚽',
                    style: TextStyle(fontSize: 30))),
          const SizedBox(height: 6),
          Text(name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ],
      );
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => openMatch(context, s, m),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.ar ? m.leagueAr : m.leagueEn,
                      style: const TextStyle(color: kElectric, fontWeight: FontWeight.w700)),
                  if (m.isFinished)
                    Text(s.finished,
                        style: TextStyle(
                            color: Theme.of(context).hintColor,
                            fontWeight: FontWeight.w800))
                  else if (m.isUpcoming)
                    Text(m.kickoff,
                        style: const TextStyle(
                            color: kGold, fontWeight: FontWeight.w900))
                  else if (m.isLive)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                          color: Colors.red, borderRadius: BorderRadius.circular(999)),
                      child: Text('● ${s.live} ${m.minute}\'',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _team(s.ar ? m.homeAr : m.homeEn, m.homeLogo)),
                  Text(m.isUpcoming ? 'VS' : '${m.hs} - ${m.as_}',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: kNeon)),
                  Expanded(child: _team(s.ar ? m.awayAr : m.awayEn, m.awayLogo)),
                ],
              ),
              const SizedBox(height: 8),
              Text(m.scorers, style: TextStyle(color: Theme.of(context).hintColor)),
              if (m.isReal && m.id.isNotEmpty)
                ListenableBuilder(
                  listenable: PredictionsStore.instance,
                  builder: (context, _) {
                    final pick = PredictionsStore.instance.picks[m.id];
                    final actual = m.hs > m.as_
                        ? 'home'
                        : m.hs < m.as_
                            ? 'away'
                            : 'draw';
                    if (m.isFinished && pick != null) {
                      final correct = pick == actual;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                            correct
                                ? (s.ar
                                    ? '🎯 توقعك صحيح! +3 نقاط'
                                    : '🎯 Correct prediction! +3 pts')
                                : (s.ar
                                    ? 'توقعك لم يصب هذه المرة'
                                    : 'Your prediction missed'),
                            style: TextStyle(
                                color: correct ? kNeon : kGold,
                                fontWeight: FontWeight.w800)),
                      );
                    }
                    if (!m.isUpcoming) return const SizedBox.shrink();
                    Widget chip(String choice, String label) => ChoiceChip(
                          label: Text(label),
                          selected: pick == choice,
                          onSelected: (_) =>
                              PredictionsStore.instance.pick(m.id, choice),
                        );
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Wrap(
                        spacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          Text(s.ar ? 'توقعك:' : 'Your prediction:',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800)),
                          chip('home', s.ar ? m.homeAr : m.homeEn),
                          chip('draw', s.ar ? 'تعادل' : 'Draw'),
                          chip('away', s.ar ? m.awayAr : m.awayEn),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
        child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      );
}

// ---------- الصفحات ----------
class HomePage extends StatefulWidget {
  final S s;
  const HomePage({super.key, required this.s});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<MatchItem>> _future;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _future = LiveData.fetchMatches();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _future = LiveData.fetchMatches(force: true));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return responsive(
      context,
      RefreshIndicator(
        color: kNeon,
        onRefresh: () async =>
            setState(() => _future = LiveData.fetchMatches(force: true)),
        child: FutureBuilder<List<MatchItem>>(
          future: _future,
          builder: (context, snap) {
            final real = snap.data ?? const <MatchItem>[];
            final loading = snap.connectionState == ConnectionState.waiting;
            final matches = real.isNotEmpty ? real : kMatches;
            final live = matches.where((m) => m.isLive).toList();
            final pinned = matches
                .where((m) => AdminStore.instance.pinnedMatches.contains(m.id))
                .toList();
            final featured = matches
                .where((m) => m.leagueCode != 'tur.1' && m.leagueCode != 'ksa.1')
                .take(6)
                .toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // الأخبار العاجلة
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFB00020), Color(0xFF5E000F)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.flash_on, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(s.breaking,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w900)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FutureBuilder<List<NewsArticle>>(
                          future: LiveDataDetails.fetchNews(),
                          builder: (context, ns) {
                            final headline = (ns.data?.isNotEmpty ?? false)
                                ? ns.data!.first.headline
                                : (s.ar
                                    ? kNews.first.titleAr
                                    : kNews.first.titleEn);
                            return Text(
                              headline,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // واجهة رئيسية
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      const NetImage(kStadiumImg, height: 170),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                kBlack.withValues(alpha: .88)
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 14,
                        right: 16,
                        left: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('👑 90Live',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900)),
                            Text(s.tagline,
                                style: const TextStyle(
                                    color: kNeon, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // المباريات المباشرة الآن
                SectionTitle('🔴 ${s.liveNow}'),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator(color: kNeon)),
                  )
                else if (live.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(s.noLive, textAlign: TextAlign.center),
                    ),
                  )
                else
                  for (final m in live) ...[
                    MatchCard(s: s, m: m),
                    const SizedBox(height: 12),
                  ],
                // مباريات اليوم والغد
                SectionTitle(s.todayTomorrow),
                if (!loading)
                  for (final m in matches.take(6)) ...[
                    MatchCard(s: s, m: m),
                    const SizedBox(height: 12),
                  ],
                // أهم البطولات
                SectionTitle(s.topTournaments),
                SizedBox(
                  height: 104,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kLeagues.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final l = kLeagues[i];
                      return SizedBox(
                        width: 118,
                        child: Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    TournamentPage(s: s, league: l),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(l.emoji,
                                      style: const TextStyle(fontSize: 30)),
                                  const SizedBox(height: 6),
                                  Text(s.ar ? l.ar : l.en,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // المباريات الأكثر مشاهدة
                ListenableBuilder(
                  listenable: AdminStore.instance,
                  builder: (context, _) {
                    final store = AdminStore.instance;
                    if (!store.adsEnabled || store.ads.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    final ad = store.ads.first;
                    return Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Card(
                        color: kGold.withValues(alpha: .16),
                        child: ListTile(
                          leading: const Icon(Icons.campaign, color: kGold),
                          title: Text(ad.$1,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text(s.ar ? 'إعلان' : 'Ad'),
                          onTap: ad.$2.isEmpty
                              ? null
                              : () => launchUrl(Uri.parse(ad.$2),
                                  mode: LaunchMode.externalApplication),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                FanPollCard(s: s, matches: matches),
                if (pinned.isNotEmpty) ...[
                  SectionTitle(s.ar ? '📌 مباريات مثبتة' : '📌 Pinned matches'),
                  for (final m in pinned) ...[
                    MatchCard(s: s, m: m),
                    const SizedBox(height: 10),
                  ],
                ],
                SectionTitle('👁 ${s.mostWatched}'),
                SizedBox(
                  height: 150,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: featured.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) => SizedBox(
                      width: 300,
                      child: MatchCard(s: s, m: featured[i]),
                    ),
                  ),
                ),
                // آخر الأخبار مع الصور
                SectionTitle(s.latestNews),
                FutureBuilder<List<NewsArticle>>(
                  future: LiveDataDetails.fetchNews(),
                  builder: (context, ns) {
                    final articles = ns.data ?? const <NewsArticle>[];
                    if (articles.isEmpty) {
                      return Column(
                        children: [
                          for (final n in kNews.take(3)) ...[
                            NewsCard(s: s, n: n),
                            const SizedBox(height: 12),
                          ],
                        ],
                      );
                    }
                    return Column(
                      children: [
                        for (final a in articles.take(3)) ...[
                          RealNewsCard(s: s, a: a),
                          const SizedBox(height: 12),
                        ],
                      ],
                    );
                  },
                ),
                // فيديوهات وأهداف مختارة
                SectionTitle(s.selectedVideos),
                SizedBox(
                  height: 190,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final v = [
                        (s.ar ? 'أهداف مختارة من الجولة' : 'Selected goals', kStadiumImg),
                        (s.ar ? 'أفضل لقطات المباريات' : 'Best match moments', kBallImg),
                        (s.ar ? 'كواليس التدريبات' : 'Training behind the scenes', kPlayerImg),
                      ][i];
                      return SizedBox(
                        width: 280,
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  NetImage(v.$2, height: 118),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: kNeon.withValues(alpha: .92),
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(10),
                                    child: const Icon(Icons.play_arrow,
                                        color: kBlack, size: 26),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(v.$1,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // جدول ترتيب أهم الدوريات
                SectionTitle(s.topLeaguesTable),
                const MiniStandings(),
                if (!loading && real.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(s.demoNote,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Theme.of(context).hintColor, fontSize: 12)),
                  ),
                const SizedBox(height: 12),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// جدول ترتيب مصغّر مع اختيار الدوري.
class MiniStandings extends StatefulWidget {
  const MiniStandings({super.key});
  @override
  State<MiniStandings> createState() => _MiniStandingsState();
}

class _MiniStandingsState extends State<MiniStandings> {
  String _code = 'eng.1';
  late Future<List<(String, String, int, String, String)>> _future =
      LiveData.fetchStandings(_code);

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final l in kLeagues.take(6)) ...[
                ChoiceChip(
                  label: Text(ar ? l.ar : l.en),
                  selected: _code == l.code,
                  onSelected: (_) => setState(() {
                    _code = l.code;
                    _future = LiveData.fetchStandings(_code);
                  }),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<(String, String, int, String, String)>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator(color: kNeon)),
              );
            }
            final rows = (snap.data ?? const []).take(6).toList();
            if (rows.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(ar ? 'الترتيب غير متاح حالياً' : 'Standings unavailable',
                      textAlign: TextAlign.center),
                ),
              );
            }
            return Card(
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++)
                    ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 15,
                        backgroundColor: i < 3 ? kGold : kNavyCard,
                        foregroundColor: i < 3 ? kBlack : Colors.white,
                        child: Text('${i + 1}',
                            style: const TextStyle(fontSize: 12)),
                      ),
                      title: Row(
                        children: [
                          if (rows[i].$4.isNotEmpty) ...[
                            Image.network(rows[i].$4,
                                width: 24,
                                height: 24,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox(width: 24)),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: Text(ar ? rows[i].$1 : rows[i].$2,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                      trailing: Text('${rows[i].$3}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, color: kNeon)),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class MatchesPage extends StatefulWidget {
  final S s;
  const MatchesPage({super.key, required this.s});
  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  late Future<List<MatchItem>> _future;
  Timer? _timer;
  int _offset = 0; // -1 أمس، 0 اليوم، 1 غداً

  void _setOffset(int o) {
    setState(() {
      _offset = o;
      _future = o == 0
          ? LiveData.fetchMatches(force: true)
          : LiveData.fetchMatchesForDate(o);
    });
  }

  @override
  void initState() {
    super.initState();
    _future = LiveData.fetchMatches();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _future = LiveData.fetchMatches(force: true));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return responsive(
      context,
      RefreshIndicator(
        color: kNeon,
        onRefresh: () async => _setOffset(_offset),
        child: FutureBuilder<List<MatchItem>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: kNeon));
            }
            final real = snap.data ?? const <MatchItem>[];
            final matches = real.isNotEmpty ? real : kMatches;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionTitle(s.matches),
                SizedBox(
                  height: 76,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (var o = -3; o <= 3; o++)
                        Builder(builder: (context) {
                          final d = DateTime.now().add(Duration(days: o));
                          final sel = _offset == o;
                          const daysAr = ['الاثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت','الأحد'];
                          const daysEn = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
                          return GestureDetector(
                            onTap: () => _setOffset(o),
                            child: Container(
                              width: 58,
                              margin: const EdgeInsetsDirectional.only(end: 8),
                              decoration: BoxDecoration(
                                color: sel ? kNeon : kNavyCard,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: kNeon.withValues(alpha: .25)),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                      o == 0
                                          ? (s.ar ? 'اليوم' : 'Today')
                                          : (s.ar
                                              ? daysAr[d.weekday - 1]
                                              : daysEn[d.weekday - 1]),
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: sel
                                              ? Colors.black
                                              : Colors.white70)),
                                  Text('${d.day}',
                                      style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: sel
                                              ? Colors.black
                                              : Colors.white)),
                                  Text('${d.month}/${d.year}',
                                      style: TextStyle(
                                          fontSize: 9,
                                          color: sel
                                              ? Colors.black54
                                              : Colors.white38)),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (matches.isEmpty)
                  Text(s.ar ? 'لا مباريات في هذا اليوم.' : 'No matches this day.'),
                for (final m in matches) ...[
                  MatchCard(s: s, m: m),
                  const SizedBox(height: 12),
                ],
                if (real.isEmpty)
                  Text(s.demoNote,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).hintColor)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class NewsCard extends StatelessWidget {
  final S s;
  final NewsItem n;
  const NewsCard({super.key, required this.s, required this.n});
  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NetImage(n.img, height: 170),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.ar ? n.titleAr : n.titleEn,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(s.ar ? n.timeAr : n.timeEn,
                    style: TextStyle(color: Theme.of(context).hintColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String timeAgo(S s, DateTime? dt) {
  if (dt == null) return '';
  final diff = DateTime.now().difference(dt.toLocal());
  if (diff.inMinutes < 60) {
    return s.ar ? 'قبل ${diff.inMinutes} دقيقة' : '${diff.inMinutes}m ago';
  }
  if (diff.inHours < 24) {
    return s.ar ? 'قبل ${diff.inHours} ساعة' : '${diff.inHours}h ago';
  }
  return s.ar ? 'قبل ${diff.inDays} يوم' : '${diff.inDays}d ago';
}

class RealNewsCard extends StatelessWidget {
  final S s;
  final NewsArticle a;
  const RealNewsCard({super.key, required this.s, required this.a});
  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => NewsDetailPage(s: s, a: a)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (a.image.isNotEmpty) NetImage(a.image, height: 180),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: kElectric.withValues(alpha: .18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(s.ar ? a.leagueAr : a.leagueEn,
                            style: const TextStyle(
                                color: kElectric,
                                fontSize: 11,
                                fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 8),
                      Text(timeAgo(s, a.published),
                          style:
                              TextStyle(color: Theme.of(context).hintColor)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(a.headline,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800)),
                  if (a.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(a.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Theme.of(context).hintColor)),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.source_outlined, size: 15, color: kElectric),
                      const SizedBox(width: 4),
                      Text('ESPN',
                          style: TextStyle(
                              color: Theme.of(context).hintColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(width: 10),
                      const Icon(Icons.calendar_today_outlined,
                          size: 14, color: kElectric),
                      const SizedBox(width: 4),
                      Text(
                          a.published == null
                              ? ''
                              : '${a.published!.toLocal().day}/${a.published!.toLocal().month}/${a.published!.toLocal().year}',
                          style: TextStyle(
                              color: Theme.of(context).hintColor, fontSize: 12)),
                      const Spacer(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.share_outlined,
                            size: 19, color: kNeon),
                        onPressed: () => Share.share('${a.headline}\n${a.link}'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NewsDetailPage extends StatelessWidget {
  final S s;
  final NewsArticle a;
  const NewsDetailPage({super.key, required this.s, required this.a});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(s.news)),
      body: responsive(
        context,
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (a.image.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: NetImage(a.image, height: 240),
              ),
            const SizedBox(height: 16),
            Text(a.headline,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(
                '${s.ar ? a.leagueAr : a.leagueEn} • ${timeAgo(s, a.published)}',
                style: const TextStyle(color: kElectric)),
            const SizedBox(height: 14),
            if (a.description.isNotEmpty)
              Text(a.description,
                  style: const TextStyle(fontSize: 16, height: 1.6)),
            const SizedBox(height: 22),
            if (a.link.isNotEmpty)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: kNeon, foregroundColor: kBlack),
                onPressed: () => launchUrl(Uri.parse(a.link),
                    mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.open_in_new),
                label: Text(s.ar ? 'قراءة الخبر كاملاً من المصدر' : 'Read full story at source',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Share.share('${a.headline}\n${a.link}'),
              icon: const Icon(Icons.share_outlined, color: kNeon),
              label: Text(s.ar ? 'مشاركة الخبر' : 'Share story'),
            ),
            const SizedBox(height: 10),
            Text(
                '${s.ar ? 'المصدر' : 'Source'}: ESPN • ${a.published == null ? '' : '${a.published!.toLocal().day}/${a.published!.toLocal().month}/${a.published!.toLocal().year}'}',
                style: TextStyle(color: Theme.of(context).hintColor)),
          ],
        ),
      ),
    );
  }
}

class NewsPage extends StatefulWidget {
  final S s;
  const NewsPage({super.key, required this.s});
  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  int _cat = 0;
  late Future<List<NewsArticle>> _future = LiveDataDetails.fetchNews();

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final cats = s.ar
        ? [
            'آخر الأخبار', 'أخبار كرة القدم', 'أخبار الانتقالات', 'أخبار الأندية',
            'أخبار اللاعبين', 'أخبار المنتخبات', 'أخبار البطولات',
            'كرة السلة والتنس وغيرها', 'مقالات وتحليلات',
          ]
        : [
            'Latest', 'Football', 'Transfers', 'Clubs', 'Players',
            'National teams', 'Tournaments', 'Basketball, tennis & more',
            'Articles & analysis',
          ];
    return responsive(
      context,
      RefreshIndicator(
        color: kNeon,
        onRefresh: () async =>
            setState(() => _future = LiveDataDetails.fetchNews(force: true)),
        child: FutureBuilder<List<NewsArticle>>(
          future: _future,
          builder: (context, snap) {
            final all = snap.data ?? const <NewsArticle>[];
            final shown = switch (_cat) {
              1 => all.where((a) => !a.isOtherSport).toList(),
              2 => all.where((a) => a.isTransfer).toList(),
              3 => all.where((a) => a.isClub).toList(),
              4 => all.where((a) => a.isPlayer).toList(),
              5 => all.where((a) => a.isNational).toList(),
              6 => all.where((a) => a.isTournament).toList(),
              7 => all.where((a) => a.isOtherSport).toList(),
              8 => all.where((a) => a.isAnalysis).toList(),
              _ => all,
            };
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionTitle(s.latestNews),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (var i = 0; i < cats.length; i++)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(cats[i]),
                            selected: _cat == i,
                            onSelected: (_) => setState(() => _cat = i),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ListenableBuilder(
                  listenable: AdminStore.instance,
                  builder: (context, _) => Column(
                    children: [
                      FutureBuilder<List<Map<String, dynamic>>>(
                        future: ServerApi.fetchServerNews(),
                        builder: (context, snap) {
                          final items = snap.data ?? const [];
                          return Column(
                            children: [
                              for (final n in items)
                                Card(
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if ((n['image_url'] ?? '')
                                          .toString()
                                          .isNotEmpty)
                                        NetImage(n['image_url'].toString(),
                                            height: 180),
                                      ListTile(
                                        leading: const Text('🌐',
                                            style: TextStyle(fontSize: 22)),
                                        title: Text(
                                            (n['title'] ?? '').toString(),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w800)),
                                        subtitle: Text(
                                            (n['body'] ?? '').toString()),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      for (final n in AdminStore.instance.customNews)
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (n.image.isNotEmpty)
                                adminImage(n.image, height: 180),
                              ListTile(
                                leading: const Text('👑',
                                    style: TextStyle(fontSize: 22)),
                                title: Text(n.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                subtitle: Text(
                                    '${n.body}\n${s.ar ? 'المصدر' : 'Source'}: ${n.source}'),
                                isThreeLine: true,
                                onTap: n.link.isEmpty
                                    ? null
                                    : () => launchUrl(Uri.parse(n.link),
                                        mode: LaunchMode.externalApplication),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (snap.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child:
                        Center(child: CircularProgressIndicator(color: kNeon)),
                  )
                else if (shown.isNotEmpty)
                  for (final a in shown) ...[
                    RealNewsCard(s: s, a: a),
                    const SizedBox(height: 12),
                  ]
                else if (all.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                        s.ar
                            ? 'لا أخبار في هذا القسم حالياً.'
                            : 'No stories in this section right now.',
                        textAlign: TextAlign.center),
                  )
                else ...[
                  for (final n in kNews) ...[
                    NewsCard(s: s, n: n),
                    const SizedBox(height: 12),
                  ],
                  Text(s.demoNote,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).hintColor)),
                ],
                const SizedBox(height: 22),
                VideosSection(s: s),
              ],
            );
          },
        ),
      ),
    );
  }
}

class TournamentsPage extends StatelessWidget {
  final S s;
  const TournamentsPage({super.key, required this.s});
  @override
  Widget build(BuildContext context) {
    return responsive(
      context,
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionTitle(s.tournaments),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(s.europe)),
              Chip(label: Text(s.world)),
              Chip(label: Text(s.arab)),
            ],
          ),
          const SizedBox(height: 14),
          for (final l in kLeagues)
            Card(
              child: ListTile(
                leading: Text(l.emoji, style: const TextStyle(fontSize: 26)),
                title: Text(s.ar ? l.ar : l.en,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(s.ar ? l.en : l.ar),
                trailing: const Icon(Icons.chevron_right, color: kNeon),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => TournamentPage(s: s, league: l)),
                ),
              ),
            ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kElectric, foregroundColor: kBlack),
            onPressed: () {},
            child: Text(s.allTournaments, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class TournamentPage extends StatelessWidget {
  final S s;
  final LeagueInfo league;
  const TournamentPage({super.key, required this.s, required this.league});

  Widget _empty(BuildContext context, String ar, String en) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(s.ar ? ar : en, textAlign: TextAlign.center),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final title = s.ar ? league.ar : league.en;
    if (league.code.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: _empty(
            context,
            'الدوري السوري غير متاح في مصدر البيانات الحالي بعد، وسيُضاف فور توفر مصدر له.',
            'The Syrian league is not available in the current data source yet.'),
      );
    }
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${league.emoji} $title'),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: kNeon,
            labelColor: kNeon,
            tabs: [
              Tab(text: s.matches),
              Tab(text: s.standings),
              Tab(text: s.ar ? 'الهدافون' : 'Top scorers'),
              Tab(text: s.ar ? 'صناع الأهداف' : 'Assists'),
              Tab(text: s.ar ? 'الفرق' : 'Teams'),
              Tab(text: s.ar ? 'أخبار البطولة' : 'Tournament news'),
            ],
          ),
        ),
        body: responsive(
          context,
          TabBarView(
            children: [
              _matchesTab(context),
              _standingsTab(context, teamsOnly: false),
              _leadersTab(context, goals: true),
              _leadersTab(context, goals: false),
              _standingsTab(context, teamsOnly: true),
              _newsTab(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _matchesTab(BuildContext context) {
    return FutureBuilder<List<MatchItem>>(
      future: LiveData.fetchMatches(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kNeon));
        }
        final matches = (snap.data ?? const <MatchItem>[])
            .where((m) => m.leagueCode == league.code)
            .toList();
        if (matches.isEmpty) {
          return _empty(context, 'لا مباريات اليوم أو غداً في هذه البطولة.',
              'No matches today or tomorrow in this tournament.');
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final m in matches) ...[
              MatchCard(s: s, m: m),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }

  Widget _standingsTab(BuildContext context, {required bool teamsOnly}) {
    return FutureBuilder<List<(String, String, int, String, String)>>(
      future: LiveData.fetchStandings(league.code),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kNeon));
        }
        final rows = snap.data ?? const <(String, String, int, String, String)>[];
        if (rows.isEmpty) {
          return _empty(context, 'الترتيب غير متاح حالياً لهذه البطولة.',
              'Standings are not available for this tournament right now.');
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (var i = 0; i < rows.length; i++)
              Card(
                child: ListTile(
                  dense: true,
                  leading: teamsOnly
                      ? (rows[i].$4.isNotEmpty
                          ? Image.network(rows[i].$4,
                              width: 36,
                              height: 36,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox(width: 36))
                          : const Icon(Icons.shield_outlined, color: kNeon))
                      : CircleAvatar(
                          backgroundColor: i < 3 ? kGold : kNavyCard,
                          foregroundColor: i < 3 ? kBlack : Colors.white,
                          child: Text('${i + 1}'),
                        ),
                  title: Row(
                    children: [
                      if (!teamsOnly && rows[i].$4.isNotEmpty) ...[
                        Image.network(rows[i].$4,
                            width: 28,
                            height: 28,
                            errorBuilder: (_, _, _) =>
                                const SizedBox(width: 28)),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(s.ar ? rows[i].$1 : rows[i].$2,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  onTap: rows[i].$5.isEmpty
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => ClubPage(
                                    s: s,
                                    leagueCode: league.code,
                                    teamId: rows[i].$5,
                                    teamName:
                                        s.ar ? rows[i].$1 : rows[i].$2)),
                          ),
                  trailing: teamsOnly
                      ? const Icon(Icons.chevron_right, color: kNeon)
                      : Text('${rows[i].$3}',
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: kNeon)),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _leadersTab(BuildContext context, {required bool goals}) {
    return FutureBuilder<(List<LeaderItem>, List<LeaderItem>)>(
      future: LiveDataTournament.fetchLeaders(league.code),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kNeon));
        }
        final items =
            goals ? (snap.data?.$1 ?? const []) : (snap.data?.$2 ?? const []);
        if (items.isEmpty) {
          return _empty(context, 'البيانات غير متاحة حالياً لهذه البطولة.',
              'Data is not available for this tournament right now.');
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (var i = 0; i < items.length; i++)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: i == 0 ? kGold : kNavyCard,
                    foregroundColor: i == 0 ? kBlack : Colors.white,
                    child: Text('${i + 1}'),
                  ),
                  title: Text(items[i].name,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(items[i].detail),
                  onTap: items[i].id.isEmpty
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => PlayerPage(
                                    s: s,
                                    leagueCode: league.code,
                                    athleteId: items[i].id,
                                    playerName: items[i].name)),
                          ),
                  trailing: Text(
                      '${goals ? '⚽' : '🎯'} ${items[i].value}',
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: kNeon)),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _newsTab(BuildContext context) {
    return FutureBuilder<List<NewsArticle>>(
      future: LiveDataTournament.fetchLeagueNews(league),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kNeon));
        }
        final articles = snap.data ?? const <NewsArticle>[];
        if (articles.isEmpty) {
          return _empty(context, 'لا أخبار متاحة لهذه البطولة حالياً.',
              'No news available for this tournament right now.');
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final a in articles) ...[
              RealNewsCard(s: s, a: a),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class StandingsPage extends StatelessWidget {
  final S s;
  final String title;
  final String leagueCode;
  const StandingsPage(
      {super.key, required this.s, required this.title, this.leagueCode = 'eng.1'});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(s.standings)),
      body: responsive(
        context,
        FutureBuilder<List<(String, String, int, String, String)>>(
          future: LiveData.fetchStandings(leagueCode),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: kNeon));
            }
            final real = snap.data ?? const <(String, String, int, String, String)>[];
            final rows = real.isNotEmpty
                ? real
                : kStandings.map((e) => (e.$1, e.$2, e.$3, '', '')).toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Center(child: Text('🏆', style: TextStyle(fontSize: 54))),
                Center(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Text('#',
                              style: TextStyle(fontWeight: FontWeight.w900)),
                          title: Text(s.team,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900)),
                          trailing: Text(s.points,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900)),
                        ),
                        const Divider(),
                        for (var i = 0; i < rows.length; i++)
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: i < 3 ? kGold : kNavyCard,
                              foregroundColor:
                                  i < 3 ? kBlack : Colors.white,
                              child: Text('${i + 1}'),
                            ),
                            title: Row(
                              children: [
                                if (rows[i].$4.isNotEmpty) ...[
                                  Image.network(rows[i].$4,
                                      width: 28,
                                      height: 28,
                                      errorBuilder: (_, _, _) =>
                                          const SizedBox(width: 28)),
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                  child: Text(
                                      s.ar ? rows[i].$1 : rows[i].$2,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                ),
                              ],
                            ),
                            trailing: Text('${rows[i].$3}',
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                    color: kNeon)),
                          ),
                      ],
                    ),
                  ),
                ),
                if (real.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(s.demoNote,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Theme.of(context).hintColor, fontSize: 12)),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class VideosPage extends StatelessWidget {
  final S s;
  const VideosPage({super.key, required this.s});
  @override
  Widget build(BuildContext context) {
    final items = [
      (s.ar ? 'أهداف مباراة الريال والسيتي' : 'Real Madrid vs City goals', kStadiumImg),
      (s.ar ? 'أفضل لقطات الجولة' : 'Best moments of the round', kBallImg),
      (s.ar ? 'كواليس التدريبات' : 'Behind the scenes: training', kPlayerImg),
    ];
    return responsive(
      context,
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionTitle(s.videos),
          for (final v in items) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      NetImage(v.$2, height: 190),
                      Container(
                        decoration: BoxDecoration(
                          color: kNeon.withValues(alpha: .92),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(14),
                        child: const Icon(Icons.play_arrow, color: kBlack, size: 34),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(v.$1,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            s.ar
                ? 'الفيديوهات والبث من مصادر مصرّح بها فقط.'
                : 'Videos and streams from authorized sources only.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).hintColor),
          ),
        ],
      ),
    );
  }
}

class AccountPage extends StatefulWidget {
  final S s;
  const AccountPage({super.key, required this.s});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final store = UserStore.instance;

  @override
  void initState() {
    super.initState();
    store.load();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return Scaffold(
      appBar: AppBar(title: Text(s.ar ? 'حسابي والمفضلة' : 'My account & favourites')),
      body: responsive(
        context,
        ListenableBuilder(
          listenable: store,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (!store.hasAccount) ...[
                SectionTitle(s.ar ? 'إنشاء حساب' : 'Create account'),
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: s.ar ? 'الاسم' : 'Name',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: s.ar ? 'البريد الإلكتروني' : 'Email',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: kNeon, foregroundColor: kBlack),
                  onPressed: () {
                    if (_nameCtrl.text.trim().isEmpty) return;
                    store.setAccount(_nameCtrl.text, _emailCtrl.text);
                  },
                  child: Text(s.ar ? 'إنشاء الحساب' : 'Create account',
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 8),
                Text(
                    s.ar
                        ? 'الحساب والمفضلة محفوظة على جهازك حالياً، والمزامنة السحابية تأتي مع Firebase.'
                        : 'Account and favourites are stored on your device for now; cloud sync comes with Firebase.',
                    style: TextStyle(color: Theme.of(context).hintColor)),
              ] else ...[
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: kNavyCard,
                      child: Icon(Icons.person, color: kNeon),
                    ),
                    title: Text(store.name,
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                    subtitle: Text(store.email),
                    trailing: IconButton(
                      icon: const Icon(Icons.logout),
                      onPressed: store.logout,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              SectionTitle(s.ar ? 'فرقي المفضلة ⭐' : 'My favourite teams ⭐'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final team in kArabicTeams.values.toSet())
                    FilterChip(
                      label: Text(team),
                      selected: store.favTeams.contains(team),
                      onSelected: (_) => store.toggleTeam(team),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              SectionTitle(s.ar ? 'بطولاتي المفضلة' : 'My favourite leagues'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final l in kLeagues)
                    FilterChip(
                      label: Text('${l.emoji} ${s.ar ? l.ar : l.en}'),
                      selected: store.favLeagues.contains(l.code),
                      onSelected: (_) => store.toggleLeague(l.code),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.admin_panel_settings,
                      color: kNeon),
                  title: Text(s.ar ? 'لوحة التحكم' : 'Admin panel',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(s.ar
                      ? 'إضافة أخبار، إرسال إشعارات، إحصائيات'
                      : 'Add news, send notifications, stats'),
                  trailing: const Icon(Icons.chevron_right, color: kNeon),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AdminPage(s: s)),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SectionTitle(s.ar ? 'مبارياتي المفضلة' : 'My favourite matches'),
              if (store.favMatches.isEmpty)
                Text(s.ar
                    ? 'اضغط نجمة ⭐ على أي مباراة لإضافتها هنا.'
                    : 'Tap the star on any match to add it here.')
              else
                FutureBuilder<List<MatchItem>>(
                  future: LiveData.fetchMatches(),
                  builder: (context, snap) {
                    final favs = (snap.data ?? const <MatchItem>[])
                        .where((m) => store.favMatches.contains(m.id))
                        .toList();
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator(color: kNeon));
                    }
                    if (favs.isEmpty) {
                      return Text(s.ar
                          ? 'مبارياتك المفضلة ليست ضمن مباريات اليوم والغد.'
                          : 'Your favourite matches are not in today/tomorrow fixtures.');
                    }
                    return Column(
                      children: [
                        for (final m in favs) ...[
                          MatchCard(s: s, m: m),
                          const SizedBox(height: 10),
                        ],
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationsPage extends StatelessWidget {
  final S s;
  const NotificationsPage({super.key, required this.s});
  @override
  Widget build(BuildContext context) {
    final store = NotificationsStore.instance;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.ar ? 'الإشعارات' : 'Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: s.ar ? 'تعليم الكل كمقروء' : 'Mark all read',
            onPressed: store.markAllRead,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: s.ar ? 'مسح الكل' : 'Clear all',
            onPressed: store.clear,
          ),
        ],
      ),
      body: responsive(
        context,
        ListenableBuilder(
          listenable: store,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionTitle(s.ar ? 'إعدادات الإشعارات' : 'Notification settings'),
              Card(
                color: kNavyCard,
                child: ListTile(
                  leading: const Text('👑', style: TextStyle(fontSize: 24)),
                  title: Text(
                      s.ar ? '90Live إشعار مباشر · الآن' : '90Live live alert · now',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12)),
                  subtitle: Text(
                      s.ar
                          ? '1 - 0 تم تسجيل هدف! ⚽\nهدف لصالح الفريق الذي تتابعه.'
                          : '1 - 0 Goal! ⚽\nA goal for the team you follow.',
                      style: const TextStyle(color: Colors.white)),
                  isThreeLine: true,
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: Text(s.ar ? 'الأهداف ⚽' : 'Goals ⚽'),
                subtitle: Text(s.ar
                    ? 'عند تسجيل هدف في مباريات فرقك المفضلة'
                    : 'When a goal is scored in your favourite matches'),
                value: store.goals,
                activeThumbColor: kNeon,
                onChanged: (v) => store.setSetting('goals', v),
              ),
              SwitchListTile(
                title: Text(s.ar ? 'بداية المباراة 🏁' : 'Kickoff 🏁'),
                value: store.kickoff,
                activeThumbColor: kNeon,
                onChanged: (v) => store.setSetting('kickoff', v),
              ),
              SwitchListTile(
                title: Text(s.ar ? 'نهاية المباراة ⏱' : 'Full time ⏱'),
                value: store.fulltime,
                activeThumbColor: kNeon,
                onChanged: (v) => store.setSetting('fulltime', v),
              ),
              SwitchListTile(
                title: Text(s.ar ? 'نهاية الشوط الأول ⏱' : 'Half time ⏱'),
                value: store.halftime,
                activeThumbColor: kNeon,
                onChanged: (v) => store.setSetting('halftime', v),
              ),
              SwitchListTile(
                title: Text(s.ar ? 'بطاقة حمراء 🟥' : 'Red card 🟥'),
                value: store.redCard,
                activeThumbColor: kNeon,
                onChanged: (v) => store.setSetting('redCard', v),
              ),
              SwitchListTile(
                title: Text(s.ar ? 'تشكيلة الفريق 📋' : 'Team lineup 📋'),
                subtitle: Text(s.ar
                    ? 'عند صدور تشكيلة فريقك قبل المباراة'
                    : 'When your team lineup is announced'),
                value: store.lineup,
                activeThumbColor: kNeon,
                onChanged: (v) => store.setSetting('lineup', v),
              ),
              SwitchListTile(
                title: Text(s.ar ? 'أخبار النادي المفضل 📰' : 'Favourite club news 📰'),
                value: store.clubNews,
                activeThumbColor: kNeon,
                onChanged: (v) => store.setSetting('clubNews', v),
              ),
              SwitchListTile(
                title: Text(s.ar ? 'أخبار الانتقالات 🔁' : 'Transfer news 🔁'),
                value: store.transfers,
                activeThumbColor: kNeon,
                onChanged: (v) => store.setSetting('transfers', v),
              ),
              SwitchListTile(
                title: Text(s.ar ? 'الأخبار العاجلة 📰' : 'Breaking news 📰'),
                value: store.news,
                activeThumbColor: kNeon,
                onChanged: (v) => store.setSetting('news', v),
              ),
              Text(
                  s.ar
                      ? 'الإشعارات تعمل داخل التطبيق أثناء فتحه لفرقك وبطولاتك ومبارياتك المفضلة. إشعارات الدفع الفورية تأتي مع إعداد Firebase.'
                      : 'Alerts work in-app while it is open, for your favourite teams, leagues and matches. Push notifications come with Firebase setup.',
                  style: TextStyle(color: Theme.of(context).hintColor)),
              const SizedBox(height: 20),
              SectionTitle(s.ar ? 'آخر الإشعارات' : 'Latest notifications'),
              if (store.items.isEmpty)
                Text(s.ar
                    ? 'لا إشعارات بعد. اختر فرقك المفضلة من حسابي وستصلك تنبيهات مبارياتها.'
                    : 'No notifications yet. Pick favourite teams in your account to get their match alerts.')
              else
                for (final n in store.items)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        n.read
                            ? Icons.notifications_none
                            : Icons.notifications_active,
                        color: n.read ? null : kNeon,
                      ),
                      title: Text(n.title,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text(
                          '${n.body}\n${n.time.day}/${n.time.month} ${n.time.hour.toString().padLeft(2, '0')}:${n.time.minute.toString().padLeft(2, '0')}'),
                      isThreeLine: true,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class ClubPage extends StatelessWidget {
  final S s;
  final String leagueCode, teamId, teamName;
  const ClubPage(
      {super.key,
      required this.s,
      required this.leagueCode,
      required this.teamId,
      required this.teamName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(teamName)),
      body: responsive(
        context,
        FutureBuilder<ClubData?>(
          future: LiveDataClubPlayer.fetchClub(leagueCode, teamId),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: kNeon));
            }
            final c = snap.data;
            if (c == null) {
              return Center(
                  child: Text(s.ar
                      ? 'بيانات النادي غير متاحة حالياً'
                      : 'Club data unavailable right now'));
            }
            final upcoming =
                c.fixtures.where((m) => !m.isFinished).toList();
            final past = c.fixtures.where((m) => m.isFinished).toList();
            String stat(String k) =>
                (c.seasonStats[k] ?? 0).toInt().toString();
            return DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        if (c.logo.isNotEmpty)
                          Image.network(c.logo,
                              width: 96,
                              height: 96,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox(height: 96)),
                        const SizedBox(height: 10),
                        Text(s.ar ? arabicTeam(c.name) : c.name,
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.w900)),
                        if (c.standingSummary.isNotEmpty)
                          Text(c.standingSummary,
                              style: const TextStyle(color: kElectric)),
                        if (c.recordSummary.isNotEmpty)
                          Text(
                              '${s.ar ? 'سجل الموسم (فوز-تعادل-خسارة)' : 'Season record (W-D-L)'}: ${c.recordSummary}',
                              style: const TextStyle(color: kNeon)),
                      ],
                    ),
                  ),
                  TabBar(
                    isScrollable: true,
                    indicatorColor: kNeon,
                    labelColor: kNeon,
                    tabs: [
                      Tab(text: s.lineup),
                      Tab(text: s.matches),
                      Tab(text: s.ar ? 'آخر الأخبار' : 'Latest news'),
                      Tab(text: s.ar ? 'إحصائيات الموسم' : 'Season stats'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            for (final pl in c.squad)
                              Card(
                                child: ListTile(
                                  dense: true,
                                  leading: CircleAvatar(
                                    backgroundColor: kNavyCard,
                                    foregroundColor: kNeon,
                                    child: Text(pl.jersey,
                                        style: const TextStyle(fontSize: 12)),
                                  ),
                                  title: Text(pl.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  subtitle: Text(
                                      '${pl.position}${pl.age > 0 ? ' • ${pl.age} ${s.ar ? 'سنة' : 'yrs'}' : ''}'),
                                  trailing: const Icon(Icons.chevron_right,
                                      color: kNeon),
                                  onTap: () =>
                                      Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => PlayerPage(
                                            s: s,
                                            leagueCode: leagueCode,
                                            athleteId: pl.id,
                                            playerName: pl.name)),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            if (upcoming.isNotEmpty) ...[
                              SectionTitle(
                                  s.ar ? 'المباريات القادمة' : 'Upcoming'),
                              for (final m in upcoming) ...[
                                MatchCard(s: s, m: m),
                                const SizedBox(height: 10),
                              ],
                            ],
                            if (past.isNotEmpty) ...[
                              SectionTitle(
                                  s.ar ? 'المباريات السابقة' : 'Previous'),
                              for (final m in past.reversed) ...[
                                MatchCard(s: s, m: m),
                                const SizedBox(height: 10),
                              ],
                            ],
                            if (c.fixtures.isEmpty)
                              Text(s.ar
                                  ? 'لا مباريات متاحة'
                                  : 'No fixtures available'),
                          ],
                        ),
                        _clubNews(context, c),
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            _seasonRow(s.ar ? 'الترتيب' : 'Rank', stat('rank')),
                            _seasonRow(
                                s.ar ? 'لعب' : 'Played', stat('gamesPlayed')),
                            _seasonRow(s.ar ? 'فاز' : 'Wins', stat('wins')),
                            _seasonRow(
                                s.ar ? 'تعادل' : 'Draws', stat('ties')),
                            _seasonRow(
                                s.ar ? 'خسر' : 'Losses', stat('losses')),
                            _seasonRow(s.points, stat('points')),
                            _seasonRow(s.ar ? 'أهداف له' : 'Goals for',
                                stat('pointsFor')),
                            _seasonRow(s.ar ? 'أهداف عليه' : 'Goals against',
                                stat('pointsAgainst')),
                            _seasonRow(
                                s.ar ? 'فارق الأهداف' : 'Goal difference',
                                stat('pointDifferential')),
                            const SizedBox(height: 12),
                            Text(
                                s.ar
                                    ? 'اسم المدرب غير متاح بموثوقية من مصدر البيانات الحالي.'
                                    : 'Coach name is not reliably available from the current data source.',
                                style: TextStyle(
                                    color: Theme.of(context).hintColor)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _seasonRow(String label, String value) => Card(
        child: ListTile(
          title: Text(label),
          trailing: Text(value,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w900, color: kNeon)),
        ),
      );

  Widget _clubNews(BuildContext context, ClubData c) {
    final league = kLeagues.firstWhere((l) => l.code == leagueCode,
        orElse: () => LeagueInfo(leagueCode, leagueCode, leagueCode, '⚽'));
    return FutureBuilder<List<NewsArticle>>(
      future: LiveDataTournament.fetchLeagueNews(league),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kNeon));
        }
        final all = snap.data ?? const <NewsArticle>[];
        final mine = all
            .where((a) =>
                a.headline.contains(c.name) ||
                a.description.contains(c.name) ||
                a.categories.any((x) => x.contains(c.name)))
            .toList();
        final shown = mine.isNotEmpty ? mine : all;
        if (shown.isEmpty) {
          return Center(
              child: Text(s.ar ? 'لا أخبار متاحة' : 'No news available'));
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final a in shown) ...[
              RealNewsCard(s: s, a: a),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class PlayerPage extends StatelessWidget {
  final S s;
  final String leagueCode, athleteId, playerName;
  const PlayerPage(
      {super.key,
      required this.s,
      required this.leagueCode,
      required this.athleteId,
      required this.playerName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(playerName),
        actions: [
          ListenableBuilder(
            listenable: UserStore.instance,
            builder: (context, _) => IconButton(
              icon: Icon(
                UserStore.instance.isFavPlayer(athleteId)
                    ? Icons.star
                    : Icons.star_border,
                color: kGold,
              ),
              onPressed: () => UserStore.instance
                  .togglePlayer('$athleteId|$leagueCode|$playerName'),
            ),
          ),
        ],
      ),
      body: responsive(
        context,
        FutureBuilder<PlayerData?>(
          future: LiveDataClubPlayer.fetchPlayer(leagueCode, athleteId),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: kNeon));
            }
            final pl = snap.data;
            if (pl == null) {
              return Center(
                  child: Text(s.ar
                      ? 'بيانات اللاعب غير متاحة حالياً'
                      : 'Player data unavailable right now'));
            }
            String v(String k) => pl.stats[k] ?? '-';
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 46,
                        backgroundColor: kNavyCard,
                        foregroundColor: kNeon,
                        child: Text(pl.jersey,
                            style: const TextStyle(
                                fontSize: 30, fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(height: 12),
                      Text(pl.name,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (pl.flag.isNotEmpty) ...[
                            Image.network(pl.flag,
                                width: 26,
                                height: 18,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox(width: 26)),
                            const SizedBox(width: 8),
                          ],
                          Text(
                              '${pl.citizenship} • ${pl.age} ${s.ar ? 'سنة' : 'yrs'}',
                              style: const TextStyle(color: kElectric)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                          '${s.ar ? arabicTeam(pl.club) : pl.club} • ${pl.position}${pl.height.isNotEmpty ? ' • ${pl.height}' : ''}',
                          style: const TextStyle(color: kNeon)),
                      if (pl.rating > 0) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: kNeon.withValues(alpha: .18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                              '⭐ ${s.ar ? 'تقييم الأداء' : 'Performance rating'}: ${pl.rating.toStringAsFixed(1)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SectionTitle(s.ar ? 'إحصائيات الموسم' : 'Season stats'),
                _row(s.ar ? 'الأهداف ⚽' : 'Goals ⚽', v('totalGoals')),
                _row(s.ar ? 'التمريرات الحاسمة 🎯' : 'Assists 🎯',
                    v('goalAssists')),
                _row(s.ar ? 'المشاركات (أساسي)' : 'Appearances (starts)',
                    v('starts-subIns')),
                _row(s.ar ? 'التسديدات' : 'Shots', v('totalShots')),
                _row(s.ar ? 'التسديدات على المرمى' : 'Shots on target',
                    v('shotsOnTarget')),
                _row(s.ar ? 'البطاقات الصفراء' : 'Yellow cards',
                    v('yellowCards')),
                _row(s.ar ? 'البطاقات الحمراء' : 'Red cards', v('redCards')),
                const SizedBox(height: 8),
                Text(
                    s.ar
                        ? 'الدقائق وصورة الوجه غير متاحة من مصدر البيانات الحالي؛ التقييم محسوب من إحصائيات الموسم.'
                        : 'Minutes and face photo are not available from the current data source; rating is computed from season stats.',
                    style: TextStyle(color: Theme.of(context).hintColor)),
                const SizedBox(height: 22),
                SectionTitle(s.ar ? 'المسيرة الرياضية' : 'Career'),
                if (pl.career.isEmpty)
                  Text(s.ar ? 'غير متاحة' : 'Unavailable')
                else
                  for (final c in pl.career)
                    Card(
                      child: ListTile(
                        leading: c.$2.isNotEmpty
                            ? Image.network(c.$2,
                                width: 38,
                                height: 38,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox(width: 38))
                            : const Icon(Icons.shield_outlined, color: kNeon),
                        title: Text(s.ar ? arabicTeam(c.$1) : c.$1,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(c.$3),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Card(
        child: ListTile(
          title: Text(label),
          trailing: Text(value,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w900, color: kNeon)),
        ),
      );
}

Widget adminImage(String image, {double height = 170}) {
  if (image.startsWith('data:')) {
    try {
      return Image.memory(base64Decode(image.split(',').last),
          height: height, width: double.infinity, fit: BoxFit.cover);
    } catch (_) {
      return const SizedBox.shrink();
    }
  }
  return NetImage(image, height: height);
}

class AdminPage extends StatefulWidget {
  final S s;
  const AdminPage({super.key, required this.s});
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _image = TextEditingController();
  final _source = TextEditingController(text: '90Live');
  final _link = TextEditingController();
  final _notif = TextEditingController();
  final _adText = TextEditingController();
  final _adLink = TextEditingController();
  int? _editing;

  @override
  void initState() {
    super.initState();
    AdminStore.instance.load();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1200, imageQuality: 80);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final data = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    await AdminStore.instance.addImage(data);
    setState(() => _image.text = data);
  }

  void _editNews(int i) {
    final n = AdminStore.instance.customNews[i];
    setState(() {
      _editing = i;
      _title.text = n.title;
      _body.text = n.body;
      _image.text = n.image;
      _source.text = n.source;
      _link.text = n.link;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final store = AdminStore.instance;
    return Scaffold(
      appBar: AppBar(title: Text(s.ar ? 'لوحة التحكم' : 'Admin panel')),
      body: responsive(
        context,
        ListenableBuilder(
          listenable: store,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionTitle(s.ar ? '📊 الإحصائيات' : '📊 Statistics'),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _statChip(s.ar ? 'مشاهدات التطبيق' : 'App views',
                      '${store.views}'),
                  _statChip(
                      s.ar ? 'المستخدمون' : 'Users',
                      UserStore.instance.hasAccount ? '1' : '0'),
                  _statChip(s.ar ? 'أخبار مضافة' : 'Custom news',
                      '${store.customNews.length}'),
                  _statChip(s.ar ? 'صور مرفوعة' : 'Images',
                      '${store.images.length}'),
                  _statChip(s.ar ? 'إعلانات' : 'Ads', '${store.ads.length}'),
                ],
              ),
              const SizedBox(height: 22),
              SectionTitle(s.ar ? '👥 المستخدمون والصلاحيات' : '👥 Users & roles'),
              Wrap(
                spacing: 8,
                children: [
                  for (final (role, label) in [
                    ('admin', s.ar ? 'مدير' : 'Admin'),
                    ('editor', s.ar ? 'محرر' : 'Editor'),
                    ('viewer', s.ar ? 'مشاهد' : 'Viewer'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: store.role == role,
                      onSelected: (_) => store.setRole(role),
                    ),
                ],
              ),
              if (UserStore.instance.hasAccount)
                ListTile(
                  leading: const Icon(Icons.person, color: kNeon),
                  title: Text(UserStore.instance.name),
                  subtitle: Text(UserStore.instance.email),
                ),
              const SizedBox(height: 22),
              SectionTitle(s.ar
                  ? '📰 محرر الأخبار (إضافة وتعديل وحذف)'
                  : '📰 News editor (add/edit/delete)'),
              if (!store.canEdit)
                Text(s.ar
                    ? 'صلاحية المشاهد لا تسمح بالتحرير.'
                    : 'Viewer role cannot edit.')
              else ...[
                TextField(
                  controller: _title,
                  decoration: InputDecoration(
                      labelText: s.ar ? 'عنوان الخبر' : 'Headline',
                      border: const OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _body,
                  maxLines: 4,
                  decoration: InputDecoration(
                      labelText: s.ar ? 'نص الخبر' : 'Story text',
                      border: const OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _image,
                        decoration: InputDecoration(
                            labelText:
                                s.ar ? 'رابط الصورة الرئيسية' : 'Main image URL',
                            border: const OutlineInputBorder()),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.upload, color: kNeon),
                      tooltip: s.ar ? 'رفع صورة' : 'Upload image',
                      onPressed: _pickImage,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _source,
                        decoration: InputDecoration(
                            labelText: s.ar ? 'مصدر الخبر' : 'Source',
                            border: const OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _link,
                        decoration: InputDecoration(
                            labelText: s.ar ? 'رابط الخبر' : 'Story link',
                            border: const OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: kNeon, foregroundColor: kBlack),
                  onPressed: () {
                    if (_title.text.trim().isEmpty) return;
                    store.saveNews(
                      AdminNews(_title.text.trim(), _body.text.trim(),
                          image: _image.text.trim(),
                          source: _source.text.trim(),
                          link: _link.text.trim()),
                      index: _editing,
                    );
                    setState(() => _editing = null);
                    _title.clear();
                    _body.clear();
                    _image.clear();
                    _link.clear();
                  },
                  child: Text(
                      _editing == null
                          ? (s.ar ? 'نشر الخبر' : 'Publish')
                          : (s.ar ? 'حفظ التعديل' : 'Save changes'),
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
              const SizedBox(height: 14),
              for (var i = 0; i < store.customNews.length; i++)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (store.customNews[i].image.isNotEmpty)
                        adminImage(store.customNews[i].image, height: 150),
                      ListTile(
                        title: Text(store.customNews[i].title,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(
                            store.customNews[i].body +
                                '\n' +
                                (s.ar ? 'المصدر' : 'Source') +
                                ': ' +
                                store.customNews[i].source),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: kElectric),
                              onPressed:
                                  store.canEdit ? () => _editNews(i) : null,
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: store.canEdit
                                  ? () => store.removeNews(i)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              SectionTitle(s.ar ? '🖼 إدارة الصور' : '🖼 Image manager'),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: kElectric, foregroundColor: kBlack),
                onPressed: store.canEdit ? _pickImage : null,
                icon: const Icon(Icons.upload),
                label: Text(s.ar ? 'رفع صورة خبر أو غلاف' : 'Upload image'),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < store.images.length; i++)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                              width: 150,
                              height: 100,
                              child: adminImage(store.images[i], height: 100)),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => store.removeImage(i),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 22),
              SectionTitle(s.ar ? '⚽ إدارة المباريات' : '⚽ Match manager'),
              FutureBuilder<List<MatchItem>>(
                future: LiveData.fetchMatches(),
                builder: (context, snap) {
                  final matches =
                      (snap.data ?? const <MatchItem>[]).take(12).toList();
                  if (matches.isEmpty) {
                    return Text(s.ar ? 'لا مباريات' : 'No matches');
                  }
                  return Column(
                    children: [
                      for (final m in matches)
                        Card(
                          child: ListTile(
                            dense: true,
                            title: Text(
                                '${s.ar ? m.homeAr : m.homeEn} × ${s.ar ? m.awayAr : m.awayEn}'),
                            subtitle: Text(s.ar ? m.leagueAr : m.leagueEn),
                            trailing: IconButton(
                              icon: Icon(
                                store.pinnedMatches.contains(m.id)
                                    ? Icons.push_pin
                                    : Icons.push_pin_outlined,
                                color: kGold,
                              ),
                              tooltip: s.ar ? 'تثبيت بالرئيسية' : 'Pin to home',
                              onPressed: () => store.togglePin(m.id),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              SectionTitle(s.ar ? '🏆 إدارة البطولات' : '🏆 Tournament manager'),
              for (final l in kLeagues)
                SwitchListTile(
                  title: Text('${l.emoji} ${s.ar ? l.ar : l.en}'),
                  value: !store.hiddenLeagues.contains(l.code),
                  activeThumbColor: kNeon,
                  onChanged: store.isAdmin
                      ? (_) => store.toggleLeague(l.code)
                      : null,
                ),
              const SizedBox(height: 22),
              SectionTitle(s.ar ? '📣 إشعارات جماعية' : '📣 Broadcast notifications'),
              TextField(
                controller: _notif,
                decoration: InputDecoration(
                    labelText: s.ar ? 'نص الإشعار' : 'Notification text',
                    border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: kElectric, foregroundColor: kBlack),
                onPressed: store.canEdit
                    ? () {
                        if (_notif.text.trim().isEmpty) return;
                        NotificationsStore.instance
                            .add('90Live إشعار مباشر', _notif.text.trim());
                        _notif.clear();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(s.ar
                                ? 'تم إرسال الإشعار الجماعي داخل التطبيق'
                                : 'Broadcast sent in-app')));
                      }
                    : null,
                child: Text(s.ar ? 'إرسال للجميع' : 'Send to all',
                    style: const TextStyle(fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 22),
              SectionTitle(s.ar ? '📢 إدارة الإعلانات' : '📢 Ads manager'),
              SwitchListTile(
                title: Text(s.ar ? 'تفعيل الإعلانات' : 'Enable ads'),
                value: store.adsEnabled,
                activeThumbColor: kNeon,
                onChanged: store.isAdmin ? store.setAdsEnabled : null,
              ),
              TextField(
                controller: _adText,
                decoration: InputDecoration(
                    labelText: s.ar ? 'نص الإعلان' : 'Ad text',
                    border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _adLink,
                decoration: InputDecoration(
                    labelText: s.ar ? 'رابط الإعلان' : 'Ad link',
                    border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: kGold, foregroundColor: kBlack),
                onPressed: store.isAdmin
                    ? () {
                        if (_adText.text.trim().isEmpty) return;
                        store.addAd(_adText.text, _adLink.text);
                        _adText.clear();
                        _adLink.clear();
                      }
                    : null,
                child: Text(s.ar ? 'إضافة إعلان بالرئيسية' : 'Add home ad',
                    style: const TextStyle(fontWeight: FontWeight.w900)),
              ),
              for (var i = 0; i < store.ads.length; i++)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.campaign, color: kGold),
                    title: Text(store.ads[i].$1),
                    subtitle: Text(store.ads[i].$2),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => store.removeAd(i),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              Text(
                  s.ar
                      ? 'لوحة تحكم محلية على هذا الجهاز (كمبيوتر أو هاتف)؛ إدارة مستخدمين حقيقية ومزامنة تأتي مع Firebase.'
                      : 'Local admin panel on this device; real user management and sync come with Firebase.',
                  style: TextStyle(color: Theme.of(context).hintColor)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statChip(String label, String value) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: kNavyCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: kNeon)),
            Text(label, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      );
}

class SearchPage extends StatefulWidget {
  final S s;
  const SearchPage({super.key, required this.s});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final q = _q.trim().toLowerCase();
    final leagues = q.isEmpty
        ? const <LeagueInfo>[]
        : kLeagues
            .where((l) =>
                l.ar.contains(_q.trim()) ||
                l.en.toLowerCase().contains(q))
            .toList();
    final teams = q.isEmpty
        ? const <MapEntry<String, String>>[]
        : kArabicTeams.entries
            .where((e) =>
                e.value.contains(_q.trim()) ||
                e.key.toLowerCase().contains(q))
            .toList();
    return Scaffold(
      appBar: AppBar(title: Text(s.search)),
      body: responsive(
        context,
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                hintText: s.ar
                    ? 'ابحث عن فريق أو بطولة أو مباراة أو خبر...'
                    : 'Search team, tournament, match or news...',
                prefixIcon: const Icon(Icons.search, color: kNeon),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (leagues.isNotEmpty) ...[
              SectionTitle(s.tournaments),
              for (final l in leagues)
                Card(
                  child: ListTile(
                    leading:
                        Text(l.emoji, style: const TextStyle(fontSize: 24)),
                    title: Text(s.ar ? l.ar : l.en,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => TournamentPage(s: s, league: l)),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
            ],
            if (teams.isNotEmpty) ...[
              SectionTitle(s.ar ? 'الفرق' : 'Teams'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in teams)
                    Chip(label: Text(s.ar ? e.value : e.key)),
                ],
              ),
              const SizedBox(height: 14),
            ],
            if (q.isNotEmpty) ...[
              SectionTitle(s.matches),
              FutureBuilder<List<MatchItem>>(
                future: LiveData.fetchMatches(),
                builder: (context, snap) {
                  final matches = (snap.data ?? const <MatchItem>[])
                      .where((m) =>
                          m.homeAr.contains(_q.trim()) ||
                          m.awayAr.contains(_q.trim()) ||
                          m.homeEn.toLowerCase().contains(q) ||
                          m.awayEn.toLowerCase().contains(q))
                      .toList();
                  if (matches.isEmpty) {
                    return Text(s.ar
                        ? 'لا مباريات مطابقة اليوم أو غداً.'
                        : 'No matching matches today or tomorrow.');
                  }
                  return Column(
                    children: [
                      for (final m in matches) ...[
                        MatchCard(s: s, m: m),
                        const SizedBox(height: 10),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),
              SectionTitle(s.news),
              FutureBuilder<List<NewsArticle>>(
                future: LiveDataDetails.fetchNews(),
                builder: (context, snap) {
                  final articles = (snap.data ?? const <NewsArticle>[])
                      .where((a) => a.headline.toLowerCase().contains(q))
                      .take(5)
                      .toList();
                  if (articles.isEmpty) {
                    return Text(
                        s.ar ? 'لا أخبار مطابقة.' : 'No matching news.');
                  }
                  return Column(
                    children: [
                      for (final a in articles) ...[
                        RealNewsCard(s: s, a: a),
                        const SizedBox(height: 12),
                      ],
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class FavouritesPage extends StatelessWidget {
  final S s;
  const FavouritesPage({super.key, required this.s});
  @override
  Widget build(BuildContext context) {
    final store = UserStore.instance;
    return responsive(
      context,
      ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SectionTitle(s.ar ? 'المفضلة ⭐' : 'Favourites ⭐'),
            SectionTitle(s.ar ? 'فرقي المفضلة' : 'My favourite teams'),
            if (store.favTeams.isEmpty)
              Text(s.ar
                  ? 'اختر فرقك من صفحة حسابي بالشريط العلوي.'
                  : 'Pick your teams from your account page.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final team in store.favTeams)
                    Chip(
                      avatar: const Icon(Icons.shield, size: 18, color: kNeon),
                      label: Text(team),
                      onDeleted: () => store.toggleTeam(team),
                    ),
                ],
              ),
            const SizedBox(height: 20),
            SectionTitle(s.ar ? 'لاعبوني المفضلون' : 'My favourite players'),
            if (store.favPlayers.isEmpty)
              Text(s.ar
                  ? 'اضغط نجمة ⭐ في صفحة أي لاعب لإضافته هنا.'
                  : 'Tap the star on any player page to add them here.')
            else
              for (final entry in store.favPlayers)
                Builder(builder: (context) {
                  final parts = entry.split('|');
                  final id = parts.isNotEmpty ? parts[0] : '';
                  final league = parts.length > 1 ? parts[1] : 'eng.1';
                  final name = parts.length > 2 ? parts[2] : entry;
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.star, color: kGold),
                      title: Text(name,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      trailing: const Icon(Icons.chevron_right, color: kNeon),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => PlayerPage(
                                s: s,
                                leagueCode: league,
                                athleteId: id,
                                playerName: name)),
                      ),
                    ),
                  );
                }),
            const SizedBox(height: 20),
            SectionTitle(s.ar ? 'بطولاتي المفضلة' : 'My favourite leagues'),
            if (store.favLeagues.isEmpty)
              Text(s.ar
                  ? 'اختر بطولاتك من صفحة حسابي.'
                  : 'Pick your leagues from your account page.')
            else
              for (final l in kLeagues.where(
                  (l) => store.favLeagues.contains(l.code)))
                Card(
                  child: ListTile(
                    leading: Text(l.emoji, style: const TextStyle(fontSize: 24)),
                    title: Text(s.ar ? l.ar : l.en,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    trailing: const Icon(Icons.chevron_right, color: kNeon),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => TournamentPage(s: s, league: l)),
                    ),
                  ),
                ),
            const SizedBox(height: 20),
            SectionTitle(s.ar ? 'مبارياتي المفضلة' : 'My favourite matches'),
            FutureBuilder<List<MatchItem>>(
              future: LiveData.fetchMatches(),
              builder: (context, snap) {
                final matches = (snap.data ?? const <MatchItem>[])
                    .where((m) =>
                        store.favMatches.contains(m.id) ||
                        store.favTeams.contains(m.homeAr) ||
                        store.favTeams.contains(m.awayAr) ||
                        store.favLeagues.contains(m.leagueCode))
                    .toList();
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: kNeon));
                }
                if (matches.isEmpty) {
                  return Text(s.ar
                      ? 'لا مباريات لمفضّلتك اليوم أو غداً.'
                      : 'No matches for your favourites today or tomorrow.');
                }
                return Column(
                  children: [
                    for (final m in matches) ...[
                      MatchCard(s: s, m: m),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  final S s;
  final VoidCallback onToggleLang, onToggleTheme;
  final bool isDark;
  const SettingsPage(
      {super.key,
      required this.s,
      required this.onToggleLang,
      required this.onToggleTheme,
      required this.isDark});
  @override
  Widget build(BuildContext context) {
    final accents = [
      (kNeon, s.ar ? 'أخضر نيون' : 'Neon green'),
      (kElectric, s.ar ? 'أزرق كهربائي' : 'Electric blue'),
      (kGold, s.ar ? 'ذهبي' : 'Gold'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(s.ar ? 'الإعدادات' : 'Settings')),
      body: responsive(
        context,
        ListenableBuilder(
          listenable: UserStore.instance,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionTitle(s.ar ? 'المظهر' : 'Appearance'),
              SwitchListTile(
                title: Text(s.ar ? 'وضع التلفاز 📺' : 'TV mode 📺'),
                subtitle: Text(s.ar
                    ? 'نص أكبر وتخطيط أوسع للشاشات الكبيرة'
                    : 'Larger text and wider layout for big screens'),
                value: UserStore.instance.tvMode,
                activeThumbColor: kNeon,
                onChanged: UserStore.instance.setTvMode,
              ),
              SwitchListTile(
                title: Text(s.ar ? 'الوضع الليلي 🌙' : 'Dark mode 🌙'),
                value: isDark,
                activeThumbColor: kNeon,
                onChanged: (_) => onToggleTheme(),
              ),
              ListTile(
                leading: const Icon(Icons.language, color: kElectric),
                title: Text(s.ar ? 'اللغة: العربية' : 'Language: English'),
                trailing: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: kNeon, foregroundColor: kBlack),
                  onPressed: onToggleLang,
                  child: Text(s.ar ? 'English' : 'العربية'),
                ),
              ),
              const SizedBox(height: 10),
              Text(s.ar ? 'لون التمييز' : 'Accent color',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                children: [
                  for (var i = 0; i < accents.length; i++)
                    ChoiceChip(
                      avatar: CircleAvatar(
                          backgroundColor: accents[i].$1, radius: 9),
                      label: Text(accents[i].$2),
                      selected: UserStore.instance.accentIndex == i,
                      onSelected: (_) => UserStore.instance.setAccent(i),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              SectionTitle(s.ar ? 'الحساب والإشعارات' : 'Account & alerts'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person_outline, color: kNeon),
                  title: Text(s.ar ? 'حسابي والمفضلة' : 'Account & favourites'),
                  trailing: const Icon(Icons.chevron_right, color: kNeon),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AccountPage(s: s)),
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading:
                      const Icon(Icons.notifications_outlined, color: kNeon),
                  title: Text(s.notifications),
                  subtitle: Text(s.ar
                      ? 'هدف، بداية، نهاية شوط، بطاقة حمراء، تشكيلة، أخبار'
                      : 'Goals, kickoff, half time, red cards, lineups, news'),
                  trailing: const Icon(Icons.chevron_right, color: kNeon),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => NotificationsPage(s: s)),
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.admin_panel_settings,
                      color: kNeon),
                  title: Text(s.ar ? 'لوحة التحكم' : 'Admin panel'),
                  trailing: const Icon(Icons.chevron_right, color: kNeon),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AdminPage(s: s)),
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.backup_outlined, color: kNeon),
                  title: Text(s.ar ? 'نسخة احتياطية' : 'Backup'),
                  subtitle: Text(s.ar
                      ? 'تصدير أو استيراد حسابك ومفضلتك وتوقعاتك'
                      : 'Export or import account, favourites and predictions'),
                  trailing: const Icon(Icons.chevron_right, color: kNeon),
                  onTap: () => _backupDialog(context),
                ),
              ),
              const SizedBox(height: 22),
              Center(
                child: Text('90Live 👑 v1.0.0',
                    style: TextStyle(color: Theme.of(context).hintColor)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _backupDialog(BuildContext context) {
    final u = UserStore.instance;
    final data = jsonEncode({
      'name': u.name,
      'email': u.email,
      'favTeams': u.favTeams.toList(),
      'favLeagues': u.favLeagues.toList(),
      'favMatches': u.favMatches.toList(),
      'favPlayers': u.favPlayers.toList(),
      'predictions': PredictionsStore.instance.picks,
    });
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kNavyCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(s.ar ? '💾 نسخة احتياطية' : '💾 Backup'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.ar
                  ? 'انسخ هذا النص واحفظه، أو الصق نسخة سابقة لاستيرادها:'
                  : 'Copy this text to keep it, or paste a previous backup to import:'),
              const SizedBox(height: 10),
              SelectableText(data,
                  style: const TextStyle(fontSize: 11, color: kNeon)),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 3,
                decoration: InputDecoration(
                    hintText: s.ar ? 'الصق النسخة هنا…' : 'Paste backup here…'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Share.share(data),
            child: Text(s.ar ? 'مشاركة النسخة' : 'Share backup'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: kNeon, foregroundColor: Colors.black),
            onPressed: () async {
              try {
                final m = jsonDecode(ctrl.text.trim()) as Map<String, dynamic>;
                u.name = '${m['name'] ?? ''}';
                u.email = '${m['email'] ?? ''}';
                u.favTeams = ((m['favTeams'] as List?) ?? []).map((e) => '$e').toSet();
                u.favLeagues = ((m['favLeagues'] as List?) ?? []).map((e) => '$e').toSet();
                u.favMatches = ((m['favMatches'] as List?) ?? []).map((e) => '$e').toSet();
                u.favPlayers = ((m['favPlayers'] as List?) ?? []).map((e) => '$e').toSet();
                await u.saveAll();
                final preds = (m['predictions'] as Map?) ?? {};
                for (final e in preds.entries) {
                  await PredictionsStore.instance.pick('${e.key}', '${e.value}');
                }
                if (context.mounted) Navigator.of(context).pop();
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(s.ar ? 'النسخة غير صالحة' : 'Invalid backup')));
                }
              }
            },
            child: Text(s.ar ? 'استيراد' : 'Import'),
          ),
        ],
      ),
    );
  }
}

class FanPollCard extends StatelessWidget {
  final S s;
  final List<MatchItem> matches;
  const FanPollCard({super.key, required this.s, required this.matches});
  @override
  Widget build(BuildContext context) {
    final upcoming = matches.where((m) => m.isUpcoming).toList();
    if (upcoming.isEmpty) return const SizedBox.shrink();
    final m = upcoming.first;
    final store = PredictionsStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final pts = store.points(matches);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                          s.ar ? '🗳 تصويت الجمهور اليوم' : '🗳 Fan poll today',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w900)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: kGold.withValues(alpha: .2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                          '🎯 ${s.ar ? 'نقاط توقعاتي' : 'My prediction points'}: $pts',
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                    '${s.ar ? 'من يفوز؟' : 'Who wins?'} ${s.ar ? m.homeAr : m.homeEn} × ${s.ar ? m.awayAr : m.awayEn}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (choice, label) in [
                      ('home', s.ar ? m.homeAr : m.homeEn),
                      ('draw', s.ar ? 'تعادل' : 'Draw'),
                      ('away', s.ar ? m.awayAr : m.awayEn),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: store.votedToday && store.pollVote == choice,
                        onSelected: (_) {
                          store.vote(choice);
                          store.pick(m.id, choice);
                        },
                      ),
                  ],
                ),
                if (store.votedToday)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                        s.ar
                            ? 'تم تسجيل صوتك وتوقعك لهذه المباراة ✅'
                            : 'Your vote and prediction are saved ✅',
                        style: const TextStyle(color: kNeon)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class VideosSection extends StatefulWidget {
  final S s;
  const VideosSection({super.key, required this.s});
  @override
  State<VideosSection> createState() => _VideosSectionState();
}

class _VideosSectionState extends State<VideosSection> {
  String _cat = 'all';
  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final cats = <(String, String)>[
      ('all', s.ar ? 'الكل' : 'All'),
      ('summary', s.ar ? 'ملخصات المباريات' : 'Match summaries'),
      ('goals', s.ar ? 'أهداف المباريات' : 'Goals'),
      ('press', s.ar ? 'المؤتمرات الصحفية' : 'Press conferences'),
      ('interview', s.ar ? 'مقابلات اللاعبين' : 'Player interviews'),
      ('analysis', s.ar ? 'فيديوهات تحليلية' : 'Analysis'),
      ('best', s.ar ? 'أفضل لقطات الأسبوع' : 'Best of the week'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(s.ar ? 'فيديوهات 🎬' : 'Videos 🎬'),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final c in cats)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(c.$2),
                    selected: _cat == c.$1,
                    onSelected: (_) => setState(() => _cat = c.$1),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<VideoItem>>(
          future: LiveDataVideos.fetchVideos(),
          builder: (context, vs) {
            final all = vs.data ?? const <VideoItem>[];
            final vids =
                _cat == 'all' ? all : all.where((v) => v.category == _cat).toList();
            if (vs.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: kNeon));
            }
            if (vids.isEmpty) {
              return Text(s.ar
                  ? 'لا فيديوهات في هذا القسم حالياً من المصدر الرسمي.'
                  : 'No videos in this section from the official source right now.');
            }
            return Column(
              children: [
                for (final v in vids) ...[
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => launchUrl(Uri.parse(v.url),
                          mode: LaunchMode.externalApplication),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              if (v.thumbnail.isNotEmpty)
                                NetImage(v.thumbnail, height: 190),
                              Container(
                                decoration: BoxDecoration(
                                  color: kNeon.withValues(alpha: .92),
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(14),
                                child: const Icon(Icons.play_arrow,
                                    color: kBlack, size: 34),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(v.headline,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800)),
                                ),
                                if (v.durationSec > 0)
                                  Text(v.durationLabel,
                                      style: const TextStyle(
                                          color: kElectric,
                                          fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                            child: Text(
                                s.ar
                                    ? 'المصدر الرسمي: ESPN • يفتح عند المصدر'
                                    : 'Official source: ESPN • opens at source',
                                style: TextStyle(
                                    color: Theme.of(context).hintColor,
                                    fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
        Text(
            s.ar
                ? 'الفيديوهات والبث المباشر من مصادر مرخصة فقط مع احترام حقوق النشر؛ لا نعرض روابط عشوائية.'
                : 'Videos and live streams come only from licensed sources respecting copyright; no random links.',
            style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
      ],
    );
  }
}

class MatchDetailsPage extends StatefulWidget {
  final S s;
  final MatchItem match;
  const MatchDetailsPage({super.key, required this.s, required this.match});
  @override
  State<MatchDetailsPage> createState() => _MatchDetailsPageState();
}

class _MatchDetailsPageState extends State<MatchDetailsPage> {
  Future<MatchDetailsData?>? _future;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.match.isLive) {
      _timer = Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) setState(_load);
      });
    }
  }

  void _load() {
    _future = widget.match.isReal
        ? LiveDataDetails.fetchMatchDetails(
            widget.match.leagueCode, widget.match.id)
        : Future.value(null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _icon(String type) {
    final t = type.toLowerCase();
    if (t.contains('goal')) return '⚽';
    if (t.contains('yellow')) return '🟨';
    if (t.contains('red')) return '🟥';
    if (t.contains('substitution')) return '🔁';
    if (t.contains('delay')) return '⏸';
    if (t.contains('halftime')) return '⏱';
    if (t.contains('kickoff') || t.contains('start')) return '🏁';
    if (t.contains('end')) return '🏁';
    if (t.contains('penalty')) return '🎯';
    if (t.contains('var')) return '📺';
    return '•';
  }

  String _typeAr(String type) {
    final t = type.toLowerCase();
    if (!widget.s.ar) return type;
    if (t.contains('goal')) return 'هدف';
    if (t.contains('yellow')) return 'بطاقة صفراء';
    if (t.contains('red')) return 'بطاقة حمراء';
    if (t.contains('substitution')) return 'تبديل';
    if (t.contains('kickoff')) return 'بداية المباراة';
    if (t.contains('halftime')) return 'نهاية الشوط الأول';
    if (t.contains('start 2nd')) return 'بداية الشوط الثاني';
    if (t.contains('end')) return 'نهاية المباراة';
    if (t.contains('delay')) return 'توقف';
    return type;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final m = widget.match;
    return DefaultTabController(
      length: 7,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.matchDetails),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => setState(_load),
            ),
          ],
        ),
        body: responsive(
          context,
          Column(
            children: [
              Stack(
                children: [
                  const NetImage(kStadiumImg, height: 210),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            kBlack.withValues(alpha: .35),
                            kBlack.withValues(alpha: .92)
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    right: 16,
                    left: 16,
                    child: Column(
                      children: [
                        Text(s.ar ? m.leagueAr : m.leagueEn,
                            style: const TextStyle(
                                color: kElectric, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  if (m.homeLogo.isNotEmpty)
                                    Image.network(m.homeLogo,
                                        width: 52,
                                        height: 52,
                                        errorBuilder: (_, _, _) =>
                                            const SizedBox(height: 52)),
                                  Text(s.ar ? m.homeAr : m.homeEn,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                            Text(m.isUpcoming ? 'VS' : '${m.hs} - ${m.as_}',
                                style: const TextStyle(
                                    color: kNeon,
                                    fontSize: 38,
                                    fontWeight: FontWeight.w900)),
                            Expanded(
                              child: Column(
                                children: [
                                  if (m.awayLogo.isNotEmpty)
                                    Image.network(m.awayLogo,
                                        width: 52,
                                        height: 52,
                                        errorBuilder: (_, _, _) =>
                                            const SizedBox(height: 52)),
                                  Text(s.ar ? m.awayAr : m.awayEn,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (m.isLive)
                          Text("🔴 ${s.live} • ${m.minute}'",
                              style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.w900))
                        else if (m.isFinished)
                          Text(s.finished,
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w800))
                        else if (m.isUpcoming)
                          Text(m.kickoff,
                              style: const TextStyle(
                                  color: kGold, fontWeight: FontWeight.w900)),
                        if (m.scorers.isNotEmpty && !m.isUpcoming)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(m.scorers,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              TabBar(
                isScrollable: true,
                indicatorColor: kNeon,
                labelColor: kNeon,
                tabs: [
                  Tab(text: s.events),
                  Tab(text: s.stats),
                  Tab(text: s.lineup),
                  Tab(text: s.ar ? 'المواجهات السابقة' : 'Head-to-head'),
                  Tab(text: s.ar ? 'ترتيب الدوري' : 'League standings'),
                  Tab(text: s.ar ? 'أخبار المباراة' : 'Match news'),
                  Tab(text: s.ar ? 'التعليق المباشر' : 'Live commentary'),
                ],
              ),
              Expanded(
                child: FutureBuilder<MatchDetailsData?>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator(color: kNeon));
                    }
                    final d = snap.data;
                    if (d == null || d.isEmpty) return _demoTabs(context);
                    return TabBarView(
                      children: [
                        _eventsTab(context, d),
                        _statsTab(context, d),
                        _lineupTab(context, d),
                        _h2hTab(context, d),
                        _standingsTab(context, d),
                        _relatedNewsTab(context, d),
                        _commentaryTab(context, d),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eventsTab(BuildContext context, MatchDetailsData d) {
    final s = widget.s;
    if (d.events.isEmpty) {
      return Center(
          child: Text(s.ar ? 'لا أحداث بعد' : 'No events yet'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final e in d.events)
          Card(
            child: ListTile(
              leading: SizedBox(
                width: 52,
                child: Text(e.clock,
                    style: const TextStyle(
                        color: kNeon,
                        fontWeight: FontWeight.w900,
                        fontSize: 15)),
              ),
              title: Text('${_icon(e.type)} ${_typeAr(e.type)}'
                  '${e.participants.isNotEmpty ? ' — ${e.participants.join(' ⬅ ')}' : ''}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: e.text.isNotEmpty
                  ? Text(e.text)
                  : (e.team.isNotEmpty ? Text(e.team) : null),
            ),
          ),
      ],
    );
  }

  Widget _statRow(BuildContext context, String label, String a, String b) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
              width: 52,
              child: Text(a,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, color: kNeon))),
          Expanded(child: Text(label, textAlign: TextAlign.center)),
          SizedBox(
              width: 52,
              child: Text(b,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, color: kElectric))),
        ],
      ),
    );
  }

  Widget _statsTab(BuildContext context, MatchDetailsData d) {
    final s = widget.s;
    final h = d.homeStats;
    final a = d.awayStats;
    String v(Map<String, String> m, String k) => m[k] ?? '-';
    final possH = double.tryParse(v(h, 'possessionPct')) ?? 50;
    int count(int period, bool Function(String) test) => d.events
        .where((e) => e.period == period && test(e.type.toLowerCase()))
        .length;
    bool goal(String t) => t.contains('goal');
    bool card(String t) => t.contains('card');
    bool sub(String t) => t.contains('substitution');
    String halfGoals(List<String> lines, int i) =>
        i < lines.length ? lines[i] : '-';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(s.possession,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 10),
        Row(
          children: [
            Text('${possH.toStringAsFixed(0)}%',
                style: const TextStyle(
                    color: kNeon, fontWeight: FontWeight.w900)),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: possH / 100),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (_, val, _) => LinearProgressIndicator(
                    value: val,
                    minHeight: 12,
                    backgroundColor: kElectric.withValues(alpha: .35),
                    valueColor: const AlwaysStoppedAnimation(kNeon),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('${(100 - possH).toStringAsFixed(0)}%',
                style: const TextStyle(
                    color: kElectric, fontWeight: FontWeight.w900)),
          ],
        ),
        const SizedBox(height: 18),
        _statRow(context, s.ar ? 'التسديدات' : 'Shots', v(h, 'totalShots'),
            v(a, 'totalShots')),
        _statRow(context, s.ar ? 'التسديدات على المرمى' : 'Shots on target',
            v(h, 'shotsOnTarget'), v(a, 'shotsOnTarget')),
        _statRow(context, s.ar ? 'الركنيات' : 'Corners', v(h, 'wonCorners'),
            v(a, 'wonCorners')),
        _statRow(context, s.ar ? 'الأخطاء' : 'Fouls', v(h, 'foulsCommitted'),
            v(a, 'foulsCommitted')),
        _statRow(context, s.ar ? 'التسلل' : 'Offsides', v(h, 'offsides'),
            v(a, 'offsides')),
        _statRow(context, s.ar ? 'تصديات الحارس' : 'Saves', v(h, 'saves'),
            v(a, 'saves')),
        _statRow(context, s.ar ? 'البطاقات الصفراء' : 'Yellow cards',
            v(h, 'yellowCards'), v(a, 'yellowCards')),
        _statRow(context, s.ar ? 'البطاقات الحمراء' : 'Red cards',
            v(h, 'redCards'), v(a, 'redCards')),
        _statRow(context, s.ar ? 'التمريرات الدقيقة' : 'Accurate passes',
            v(h, 'accuratePasses'), v(a, 'accuratePasses')),
        const Divider(height: 36),
        Text(s.ar ? 'إحصائيات الشوط الأول والثاني' : 'Half-by-half',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 8),
        _statRow(
            context,
            s.ar ? 'أهداف الشوط الأول' : '1st half goals',
            halfGoals(d.homeLines, 0),
            halfGoals(d.awayLines, 0)),
        _statRow(
            context,
            s.ar ? 'أهداف الشوط الثاني' : '2nd half goals',
            halfGoals(d.homeLines, 1),
            halfGoals(d.awayLines, 1)),
        _statRow(context, s.ar ? 'أحداث الشوط الأول (أهداف/بطاقات/تبديلات)' : '1st half events',
            '${count(1, goal)}/${count(1, card)}/${count(1, sub)}',
            '${count(2, goal)}/${count(2, card)}/${count(2, sub)}'),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
              s.ar
                  ? 'الصف الأخير: الشوط الأول مقابل الشوط الثاني.'
                  : 'Last row: first half vs second half.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).hintColor, fontSize: 12)),
        ),
      ],
    );
  }

  Widget _lineupTab(BuildContext context, MatchDetailsData d) {
    final s = widget.s;
    if (d.rosters.isEmpty) {
      return Center(
          child: Text(s.ar
              ? 'التشكيلة غير متاحة بعد'
              : 'Lineup not available yet'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
              s.ar
                  ? '⭐ تقييم كل لاعب محسوب من إحصائياته في المباراة (أهداف، تمريرات حاسمة، تصديات، بطاقات).'
                  : '⭐ Player rating computed from match stats (goals, assists, saves, cards).',
              style: TextStyle(color: Theme.of(context).hintColor)),
        ),
        for (final team in d.rosters) ...[
          SectionTitle(
              '${team.name}${team.formation.isNotEmpty ? ' • ${team.formation}' : ''}'),
          Text(s.ar ? 'التشكيلة الأساسية' : 'Starting XI',
              style:
                  const TextStyle(color: kNeon, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          PitchView(team: team),
          for (final pl in team.starters) _playerTile(pl),
          const SizedBox(height: 14),
          Text(s.ar ? 'الاحتياطية' : 'Bench',
              style: const TextStyle(
                  color: kElectric, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final pl in team.bench) _playerTile(pl),
          const SizedBox(height: 18),
        ],
      ],
    );
  }

  Widget _playerTile(RosterPlayer pl) => Card(
        child: ListTile(
          dense: true,
          onTap: pl.id.isEmpty || widget.match.leagueCode.isEmpty
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => PlayerPage(
                            s: widget.s,
                            leagueCode: widget.match.leagueCode,
                            athleteId: pl.id,
                            playerName: pl.name)),
                  ),
          leading: pl.image.isNotEmpty
              ? ClipOval(
                  child: Image.network(pl.image,
                      width: 42,
                      height: 42,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => CircleAvatar(
                            radius: 21,
                            backgroundColor: kNavyCard,
                            foregroundColor: kNeon,
                            child: Text(pl.jersey,
                                style: const TextStyle(fontSize: 12)),
                          )),
                )
              : CircleAvatar(
                  radius: 21,
                  backgroundColor: kNavyCard,
                  foregroundColor: kNeon,
                  child: Text(pl.jersey, style: const TextStyle(fontSize: 12)),
                ),
          title: Text(pl.name,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('#${pl.jersey} • ${pl.position}'),
          trailing: pl.rating > 0
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: (pl.rating >= 7
                            ? kNeon
                            : pl.rating >= 6
                                ? kGold
                                : Colors.redAccent)
                        .withValues(alpha: .2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('⭐ ${pl.rating.toStringAsFixed(1)}',
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                )
              : null,
        ),
      );

  Widget _commentaryTab(BuildContext context, MatchDetailsData d) {
    final s = widget.s;
    if (d.commentary.isEmpty) {
      return Center(
          child: Text(s.ar ? 'لا تعليق مباشر بعد' : 'No live commentary yet'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final c in d.commentary)
          Card(
            child: ListTile(
              dense: true,
              leading: SizedBox(
                width: 48,
                child: Text(c.$1,
                    style: const TextStyle(
                        color: kNeon, fontWeight: FontWeight.w900)),
              ),
              title: Text(c.$2),
            ),
          ),
      ],
    );
  }

  Widget _demoTabs(BuildContext context) {
    final s = widget.s;
    return TabBarView(
      children: [
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _demoEvent("76'", '⚽',
                s.ar ? 'هدف لريال مدريد (فينيسيوس جونيور)' : 'Goal for Real Madrid'),
            _demoEvent("68'", '🟨',
                s.ar ? 'بطاقة صفراء (رودري)' : 'Yellow card (Rodri)'),
            _demoEvent("52'", '⚽',
                s.ar ? 'هدف لمانشستر سيتي (هالاند)' : 'Goal for Man City'),
          ],
        ),
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _statRow(context, s.possession, '58%', '42%'),
            _statRow(context, s.ar ? 'التسديدات على المرمى' : 'On target', '6', '4'),
            _statRow(context, s.ar ? 'الركنيات' : 'Corners', '7', '5'),
            _statRow(context, s.ar ? 'الأخطاء' : 'Fouls', '9', '12'),
          ],
        ),
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final p in const [
              'كورتوا', 'كارفاخال', 'روديغر', 'ميليتاو', 'ميندي',
              'فالفيردي', 'تشواميني', 'بيلينغهام', 'رودريغو', 'مبابي', 'فينيسيوس',
            ])
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: kNavyCard,
                    child: Icon(Icons.person, color: kNeon),
                  ),
                  title: Text(p,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        ),
        Center(child: Text(s.ar ? 'لا بيانات بعد' : 'No data yet')),
        Center(child: Text(s.ar ? 'لا بيانات بعد' : 'No data yet')),
        Center(child: Text(s.ar ? 'لا أخبار بعد' : 'No news yet')),
        Center(child: Text(s.ar ? 'لا تعليق بعد' : 'No commentary yet')),
      ],
    );
  }

  Widget _h2hTab(BuildContext context, MatchDetailsData d) {
    final s = widget.s;
    if (d.h2h.isEmpty) {
      return Center(
          child: Text(s.ar
              ? 'لا مواجهات سابقة متاحة'
              : 'No previous meetings available'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (d.h2hSummary.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(d.h2hSummary,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: kNeon, fontWeight: FontWeight.w900, fontSize: 16)),
          ),
        for (final h in d.h2h)
          Card(
            child: ListTile(
              title: Text('${h.home}  ${h.score}  ${h.away}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(h.date, textAlign: TextAlign.center),
            ),
          ),
      ],
    );
  }

  Widget _standingsTab(BuildContext context, MatchDetailsData d) {
    final s = widget.s;
    final m = widget.match;
    if (d.standings.isEmpty) {
      return Center(
          child: Text(s.ar ? 'الترتيب غير متاح' : 'Standings unavailable'));
    }
    bool isTeam(String name) =>
        name == m.homeEn || name == m.awayEn;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final r in d.standings)
          Card(
            color: isTeam(r.team)
                ? kNeon.withValues(alpha: .14)
                : null,
            child: ListTile(
              dense: true,
              leading: SizedBox(
                width: 34,
                child: Text('${r.rank}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: isTeam(r.team) ? kNeon : null)),
              ),
              title: Text(r.team,
                  style: TextStyle(
                      fontWeight:
                          isTeam(r.team) ? FontWeight.w900 : FontWeight.w600)),
              subtitle: Text(
                  s.ar ? 'لعب ${r.played}' : 'Played ${r.played}'),
              trailing: Text(r.points,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, color: kElectric)),
            ),
          ),
      ],
    );
  }

  Widget _relatedNewsTab(BuildContext context, MatchDetailsData d) {
    final s = widget.s;
    if (d.relatedNews.isEmpty) {
      return Center(
          child: Text(s.ar ? 'لا أخبار متعلقة بعد' : 'No related news yet'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final a in d.relatedNews) ...[
          RealNewsCard(s: s, a: a),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _demoEvent(String min, String icon, String text) {
    return Card(
      child: ListTile(
        leading: Text(min,
            style: const TextStyle(
                color: kNeon, fontWeight: FontWeight.w900, fontSize: 16)),
        title: Text('$icon  $text'),
      ),
    );
  }
}
