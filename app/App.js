import React, { useEffect, useMemo, useState } from 'react';
import {
  FlatList,
  I18nManager,
  Pressable,
  SafeAreaView,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';
import { StatusBar } from 'expo-status-bar';
import { WebView } from 'react-native-webview';

I18nManager.allowRTL(true);

// بيانات تجريبية إلى أن نربط التطبيق بمزوّد نتائج حقيقي (API).
const INITIAL_MATCHES = [
  { id: '1', league: 'الدوري الإنجليزي', home: 'أرسنال', away: 'مانشستر سيتي', hs: 2, as: 1, minute: 67, status: 'live', scorers: "ساكا 23'، هالاند 41'، أوديغارد 58'" },
  { id: '2', league: 'الدوري الإسباني', home: 'ريال مدريد', away: 'برشلونة', hs: 1, as: 1, minute: 54, status: 'live', scorers: "مبابي 18'، لامين يامال 49'" },
  { id: '3', league: 'الدوري الإيطالي', home: 'إنتر', away: 'يوفنتوس', hs: 0, as: 0, minute: 12, status: 'live', scorers: 'لا أهداف بعد' },
  { id: '4', league: 'الدوري الألماني', home: 'بايرن ميونخ', away: 'دورتموند', hs: 0, as: 0, minute: 0, status: 'today', time: 'اليوم 23:30', scorers: 'لم تبدأ بعد' },
  { id: '5', league: 'الدوري الفرنسي', home: 'باريس سان جيرمان', away: 'مارسيليا', hs: 3, as: 1, minute: 90, status: 'finished', scorers: "ديمبيلي 12'، 66'، غرينوود 38'، كفاراتسخيليا 81'" },
  { id: '6', league: 'دوري أبطال أوروبا', home: 'ليفربول', away: 'بايرن ميونخ', hs: 0, as: 0, minute: 0, status: 'today', time: 'غداً 22:00', scorers: 'لم تبدأ بعد' },
];

const FILTERS = [
  { key: 'all', label: 'الكل' },
  { key: 'live', label: 'مباشر الآن' },
  { key: 'today', label: 'اليوم' },
  { key: 'finished', label: 'انتهت' },
];

function statusText(m) {
  if (m.status === 'live') return `● ${m.minute}' مباشر`;
  if (m.status === 'finished') return 'انتهت';
  return m.time;
}

function MatchCard({ match, fav, onFav }) {
  return (
    <View style={styles.card}>
      <View style={styles.rowBetween}>
        <Text style={styles.muted}>{match.league}</Text>
        <Text style={match.status === 'live' ? styles.live : styles.muted}>{statusText(match)}</Text>
      </View>
      <View style={styles.rowBetween}>
        <Text style={[styles.team, match.hs > match.as && styles.winner]}>{match.home}</Text>
        <Text style={styles.score}>{match.hs}</Text>
      </View>
      <View style={styles.rowBetween}>
        <Text style={[styles.team, match.as > match.hs && styles.winner]}>{match.away}</Text>
        <Text style={styles.score}>{match.as}</Text>
      </View>
      <View style={[styles.rowBetween, styles.meta]}>
        <Text style={[styles.muted, styles.flex]}>{match.scorers}</Text>
        <Pressable onPress={onFav} hitSlop={10}>
          <Text style={styles.fav}>{fav ? '★' : '☆'}</Text>
        </Pressable>
      </View>
    </View>
  );
}

function StreamScreen() {
  const [url, setUrl] = useState('');
  const [source, setSource] = useState(null);
  const [msg, setMsg] = useState('');

  const play = () => {
    const value = url.trim();
    if (!value) { setMsg('الصق رابط البث أولاً.'); return; }
    const yt = value.match(/(?:youtube\.com\/watch\?v=|youtu\.be\/|youtube\.com\/live\/)([\w-]{6,})/);
    if (yt) {
      setSource({ uri: `https://www.youtube.com/embed/${yt[1]}?autoplay=1&playsinline=1` });
      setMsg('جارٍ تشغيل بث YouTube…');
      return;
    }
    if (value.includes('.m3u8')) {
      const safe = value.replace(/"/g, '&quot;');
      setSource({
        html: `<html><body style="margin:0;background:#000"><video src="${safe}" controls autoplay playsinline style="width:100%;height:100%"></video></body></html>`,
      });
      setMsg('جارٍ تشغيل البث…');
      return;
    }
    setMsg('الرابط غير مدعوم حالياً. استخدم رابط HLS (.m3u8) أو YouTube مصرّحاً به.');
  };

  return (
    <View style={styles.flex}>
      <View style={styles.player}>
        {source ? (
          <WebView source={source} allowsInlineMediaPlayback mediaPlaybackRequiresUserAction={false} />
        ) : (
          <Text style={styles.playerHint}>📺{'\n'}الصق رابط بث مصرّح به لتشغيله هنا</Text>
        )}
      </View>
      <Text style={styles.note}>
        يعرض 90Live فقط البث الذي تملك حق عرضه أو المصادر المصرّح بها، ولا يوفّر بثاً مقرصناً.
      </Text>
      <TextInput
        style={styles.input}
        value={url}
        onChangeText={setUrl}
        placeholder="الصق رابط البث المصرّح به هنا…"
        placeholderTextColor="#9aa6c7"
        autoCapitalize="none"
        autoCorrect={false}
        keyboardType="url"
      />
      <Pressable style={styles.playBtn} onPress={play}>
        <Text style={styles.playText}>تشغيل البث</Text>
      </Pressable>
      {!!msg && <Text style={styles.note}>{msg}</Text>}
    </View>
  );
}

export default function App() {
  const [tab, setTab] = useState('matches');
  const [filter, setFilter] = useState('all');
  const [search, setSearch] = useState('');
  const [matches, setMatches] = useState(INITIAL_MATCHES);
  const [favs, setFavs] = useState(new Set());

  useEffect(() => {
    const timer = setInterval(() => {
      setMatches((prev) =>
        prev.map((m) => (m.status === 'live' && m.minute < 90 ? { ...m, minute: m.minute + 1 } : m))
      );
    }, 60000);
    return () => clearInterval(timer);
  }, []);

  const list = useMemo(
    () =>
      matches.filter(
        (m) =>
          (filter === 'all' || m.status === filter) &&
          (!search.trim() || (m.home + m.away + m.league).includes(search.trim()))
      ),
    [matches, filter, search]
  );

  const toggleFav = (id) =>
    setFavs((prev) => {
      const next = new Set(prev);
      next.has(id) ? next.delete(id) : next.add(id);
      return next;
    });

  return (
    <SafeAreaView style={styles.container}>
      <StatusBar style="light" />
      <View style={[styles.rowBetween, styles.header]}>
        <Text style={styles.logo}>90<Text style={styles.logoGreen}>Live</Text></Text>
        <Text style={styles.liveBadge}>● مباشر</Text>
      </View>

      {tab === 'matches' ? (
        <>
          <Text style={styles.h1}>نتائج المباريات مباشرة</Text>
          <View style={styles.controls}>
            {FILTERS.map((f) => (
              <Pressable
                key={f.key}
                onPress={() => setFilter(f.key)}
                style={[styles.chip, filter === f.key && styles.chipActive]}
              >
                <Text style={[styles.chipText, filter === f.key && styles.chipTextActive]}>{f.label}</Text>
              </Pressable>
            ))}
          </View>
          <TextInput
            style={styles.input}
            value={search}
            onChangeText={setSearch}
            placeholder="ابحث عن فريق أو دوري…"
            placeholderTextColor="#9aa6c7"
          />
          <FlatList
            data={list}
            keyExtractor={(m) => m.id}
            contentContainerStyle={styles.listContent}
            ListEmptyComponent={<Text style={styles.empty}>لا توجد مباريات مطابقة.</Text>}
            renderItem={({ item }) => (
              <MatchCard match={item} fav={favs.has(item.id)} onFav={() => toggleFav(item.id)} />
            )}
          />
        </>
      ) : (
        <>
          <Text style={styles.h1}>البث المباشر</Text>
          <StreamScreen />
        </>
      )}

      <View style={styles.tabBar}>
        <Pressable style={styles.tab} onPress={() => setTab('matches')}>
          <Text style={[styles.tabText, tab === 'matches' && styles.tabActive]}>⚽ النتائج</Text>
        </Pressable>
        <Pressable style={styles.tab} onPress={() => setTab('stream')}>
          <Text style={[styles.tabText, tab === 'stream' && styles.tabActive]}>📺 البث</Text>
        </Pressable>
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: '#0b1020', paddingHorizontal: 16 },
  flex: { flex: 1 },
  header: { paddingVertical: 12 },
  logo: { color: '#f4f6ff', fontSize: 28, fontWeight: '900' },
  logoGreen: { color: '#22c55e' },
  liveBadge: { backgroundColor: '#ef4444', color: '#fff', fontWeight: '700', paddingHorizontal: 10, paddingVertical: 4, borderRadius: 999, overflow: 'hidden' },
  h1: { color: '#f4f6ff', fontSize: 26, fontWeight: '800', marginVertical: 12, textAlign: 'right' },
  controls: { flexDirection: 'row-reverse', flexWrap: 'wrap', gap: 8, marginBottom: 10 },
  chip: { borderWidth: 1, borderColor: '#263056', backgroundColor: '#151c33', paddingHorizontal: 14, paddingVertical: 8, borderRadius: 999 },
  chipActive: { backgroundColor: '#22c55e', borderColor: '#22c55e' },
  chipText: { color: '#f4f6ff' },
  chipTextActive: { color: '#04150a', fontWeight: '800' },
  input: { backgroundColor: '#151c33', borderWidth: 1, borderColor: '#263056', color: '#f4f6ff', borderRadius: 999, paddingHorizontal: 16, paddingVertical: 11, marginBottom: 12, textAlign: 'right' },
  listContent: { paddingBottom: 16, gap: 12 },
  card: { backgroundColor: '#151c33', borderWidth: 1, borderColor: '#263056', borderRadius: 18, padding: 16 },
  rowBetween: { flexDirection: 'row-reverse', justifyContent: 'space-between', alignItems: 'center' },
  muted: { color: '#9aa6c7', fontSize: 13 },
  live: { color: '#ef4444', fontWeight: '900', fontSize: 13 },
  team: { color: '#f4f6ff', fontSize: 18, paddingVertical: 6 },
  winner: { color: '#fbbf24' },
  score: { color: '#f4f6ff', fontSize: 24, fontWeight: '900', minWidth: 34, textAlign: 'center' },
  meta: { borderTopWidth: 1, borderTopColor: '#263056', paddingTop: 10, marginTop: 8 },
  fav: { color: '#fbbf24', fontSize: 22, paddingHorizontal: 6 },
  empty: { color: '#9aa6c7', textAlign: 'center', padding: 30 },
  player: { aspectRatio: 16 / 9, backgroundColor: '#000', borderRadius: 12, overflow: 'hidden', justifyContent: 'center' },
  playerHint: { color: '#9aa6c7', textAlign: 'center', lineHeight: 26 },
  note: { color: '#9aa6c7', lineHeight: 22, marginVertical: 10, textAlign: 'right' },
  playBtn: { backgroundColor: '#22c55e', borderRadius: 999, paddingVertical: 12, alignItems: 'center' },
  playText: { color: '#04150a', fontWeight: '800', fontSize: 16 },
  tabBar: { flexDirection: 'row-reverse', borderTopWidth: 1, borderTopColor: '#263056', paddingVertical: 10 },
  tab: { flex: 1, alignItems: 'center', paddingVertical: 6 },
  tabText: { color: '#9aa6c7', fontSize: 16 },
  tabActive: { color: '#22c55e', fontWeight: '800' },
});
