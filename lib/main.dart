import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() => runApp(const NinetyLiveApp());

// ---------- الهوية البصرية ----------
const kBlack = Color(0xFF02040A);
const kNavy = Color(0xFF071228);
const kNavyCard = Color(0xFF0B1B3A);
const kNeon = Color(0xFF00FF87); // أخضر نيون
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
  String get demoNote => ar
      ? 'بيانات تجريبية — تُربط بالنتائج الحقيقية في المرحلة الثانية'
      : 'Demo data — real live scores arrive in phase two';
}

// ---------- البيانات التجريبية ----------
class MatchItem {
  final String leagueAr, leagueEn, homeAr, homeEn, awayAr, awayEn, scorers;
  final int hs, as_, minute;
  final bool isLive;
  const MatchItem(this.leagueAr, this.leagueEn, this.homeAr, this.homeEn,
      this.awayAr, this.awayEn, this.hs, this.as_, this.minute, this.isLive, this.scorers);
}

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

const kTournaments = <(String, String, String)>[
  ('دوري أبطال أوروبا', 'UEFA Champions League', '⭐'),
  ('الدوري الإنجليزي', 'Premier League', '🦁'),
  ('الدوري الإسباني', 'LaLiga', '🇪🇸'),
  ('الدوري الإيطالي', 'Serie A', '🇮🇹'),
  ('الدوري الفرنسي', 'Ligue 1', '🇫🇷'),
  ('الدوري الألماني', 'Bundesliga', '🇩🇪'),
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
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: dark ? kElectric.withValues(alpha: .25) : Colors.transparent),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? kNavy : Colors.white,
        indicatorColor: kNeon.withValues(alpha: .22),
        labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 12)),
      ),
      chipTheme: ChipThemeData(
        selectedColor: kElectric,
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

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final pages = [
      HomePage(s: s),
      MatchesPage(s: s),
      NewsPage(s: s),
      TournamentsPage(s: s),
      VideosPage(s: s),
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
            tooltip: s.ar ? 'English' : 'العربية',
            onPressed: widget.onToggleLang,
            icon: const Icon(Icons.language),
          ),
          IconButton(
            tooltip: widget.isDark ? 'Light' : 'Dark',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: s.home),
          NavigationDestination(icon: const Icon(Icons.sports_soccer_outlined), selectedIcon: const Icon(Icons.sports_soccer), label: s.matches),
          NavigationDestination(icon: const Icon(Icons.newspaper_outlined), selectedIcon: const Icon(Icons.newspaper), label: s.news),
          NavigationDestination(icon: const Icon(Icons.emoji_events_outlined), selectedIcon: const Icon(Icons.emoji_events), label: s.tournaments),
          NavigationDestination(icon: const Icon(Icons.play_circle_outline), selectedIcon: const Icon(Icons.play_circle), label: s.videos),
        ],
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
    final maxW = c.maxWidth > 900 ? 900.0 : c.maxWidth;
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

class MatchCard extends StatelessWidget {
  final S s;
  final MatchItem m;
  const MatchCard({super.key, required this.s, required this.m});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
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
                  if (m.isLive)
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
                  Expanded(child: Text(s.ar ? m.homeAr : m.homeEn, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
                  Text('${m.hs} - ${m.as_}',
                      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: kNeon)),
                  Expanded(child: Text(s.ar ? m.awayAr : m.awayEn, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
                ],
              ),
              const SizedBox(height: 8),
              Text(m.scorers, style: TextStyle(color: Theme.of(context).hintColor)),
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
class HomePage extends StatelessWidget {
  final S s;
  const HomePage({super.key, required this.s});
  @override
  Widget build(BuildContext context) {
    return responsive(
      context,
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                const NetImage(kStadiumImg, height: 190),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, kBlack.withValues(alpha: .88)],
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
                              color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                      Text(s.tagline, style: const TextStyle(color: kNeon, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SectionTitle(s.todayMatches),
          for (final m in kMatches.take(2)) ...[
            MatchCard(s: s, m: m),
            const SizedBox(height: 12),
          ],
          SectionTitle(s.topNews),
          for (final n in kNews.take(2)) ...[
            NewsCard(s: s, n: n),
            const SizedBox(height: 12),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(s.demoNote,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class MatchesPage extends StatelessWidget {
  final S s;
  const MatchesPage({super.key, required this.s});
  @override
  Widget build(BuildContext context) {
    return responsive(
      context,
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionTitle(s.matches),
          for (final m in kMatches) ...[
            MatchCard(s: s, m: m),
            const SizedBox(height: 12),
          ],
        ],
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

class NewsPage extends StatefulWidget {
  final S s;
  const NewsPage({super.key, required this.s});
  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  int _cat = 0;
  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final cats = [s.allNews, s.football, s.transfers];
    return responsive(
      context,
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionTitle(s.news),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < cats.length; i++)
                ChoiceChip(
                  label: Text(cats[i]),
                  selected: _cat == i,
                  onSelected: (_) => setState(() => _cat = i),
                ),
            ],
          ),
          const SizedBox(height: 14),
          for (final n in kNews) ...[
            NewsCard(s: s, n: n),
            const SizedBox(height: 12),
          ],
        ],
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
          for (final t in kTournaments)
            Card(
              child: ListTile(
                leading: Text(t.$3, style: const TextStyle(fontSize: 26)),
                title: Text(s.ar ? t.$1 : t.$2,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(s.ar ? t.$2 : t.$1),
                trailing: const Icon(Icons.chevron_right, color: kNeon),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => StandingsPage(s: s, title: s.ar ? t.$1 : t.$2)),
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

class StandingsPage extends StatelessWidget {
  final S s;
  final String title;
  const StandingsPage({super.key, required this.s, required this.title});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(s.standings)),
      body: responsive(
        context,
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Center(child: Text('🏆', style: TextStyle(fontSize: 54))),
            Center(
              child: Text(title,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Text('#', style: TextStyle(fontWeight: FontWeight.w900)),
                      title: Text(s.team, style: const TextStyle(fontWeight: FontWeight.w900)),
                      trailing: Text(s.points, style: const TextStyle(fontWeight: FontWeight.w900)),
                    ),
                    const Divider(),
                    for (var i = 0; i < kStandings.length; i++)
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: i < 3 ? kGold : kNavyCard,
                          foregroundColor: i < 3 ? kBlack : Colors.white,
                          child: Text('${i + 1}'),
                        ),
                        title: Text(s.ar ? kStandings[i].$1 : kStandings[i].$2,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        trailing: Text('${kStandings[i].$3}',
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w900, color: kNeon)),
                      ),
                  ],
                ),
              ),
            ),
          ],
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

class MatchDetailsPage extends StatelessWidget {
  final S s;
  final MatchItem match;
  const MatchDetailsPage({super.key, required this.s, required this.match});
  @override
  Widget build(BuildContext context) {
    final m = match;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(title: Text(s.matchDetails)),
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
                          colors: [kBlack.withValues(alpha: .35), kBlack.withValues(alpha: .92)],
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
                            style: const TextStyle(color: kElectric, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(s.ar ? m.homeAr : m.homeEn,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                            ),
                            Text('${m.hs} - ${m.as_}',
                                style: const TextStyle(
                                    color: kNeon, fontSize: 38, fontWeight: FontWeight.w900)),
                            Expanded(
                              child: Text(s.ar ? m.awayAr : m.awayEn,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                        if (m.isLive)
                          Text('${m.minute}:17 • ${s.live}',
                              style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                ],
              ),
              TabBar(
                indicatorColor: kNeon,
                labelColor: kNeon,
                tabs: [
                  Tab(text: s.events),
                  Tab(text: s.stats),
                  Tab(text: s.lineup),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _event(context, "76'", '⚽', s.ar ? 'هدف لريال مدريد (فينيسيوس جونيور)' : 'Goal for Real Madrid (Vinicius Jr)'),
                        _event(context, "68'", '🟨', s.ar ? 'بطاقة صفراء (رودري)' : 'Yellow card (Rodri)'),
                        _event(context, "52'", '⚽', s.ar ? 'هدف لمانشستر سيتي (هالاند)' : 'Goal for Man City (Haaland)'),
                      ],
                    ),
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(s.possession,
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Text('58%', style: TextStyle(color: kNeon, fontWeight: FontWeight.w900)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: .58),
                                  duration: const Duration(milliseconds: 900),
                                  curve: Curves.easeOutCubic,
                                  builder: (_, v, _) => LinearProgressIndicator(
                                    value: v,
                                    minHeight: 12,
                                    backgroundColor: kElectric.withValues(alpha: .35),
                                    valueColor: const AlwaysStoppedAnimation(kNeon),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text('42%', style: TextStyle(color: kElectric, fontWeight: FontWeight.w900)),
                          ],
                        ),
                        const SizedBox(height: 22),
                        _stat(context, s.ar ? 'التسديدات' : 'Shots', '14', '11'),
                        _stat(context, s.ar ? 'على المرمى' : 'On target', '6', '4'),
                        _stat(context, s.ar ? 'الركنيات' : 'Corners', '7', '5'),
                        _stat(context, s.ar ? 'الأخطاء' : 'Fouls', '9', '12'),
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
                              title: Text(p, style: const TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _event(BuildContext context, String min, String icon, String text) {
    return Card(
      child: ListTile(
        leading: Text(min,
            style: const TextStyle(color: kNeon, fontWeight: FontWeight.w900, fontSize: 16)),
        title: Text('$icon  $text'),
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String a, String b) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 40, child: Text(a, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, color: kNeon))),
          Expanded(child: Text(label, textAlign: TextAlign.center)),
          SizedBox(width: 40, child: Text(b, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, color: kElectric))),
        ],
      ),
    );
  }
}
