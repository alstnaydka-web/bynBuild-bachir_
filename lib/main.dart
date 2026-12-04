import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data.dart';

const kGreen = Color(0xFF0F766E);
const kGold = Color(0xFFC9A227);
const kCream = Color(0xFFF6F3EA);
const channelUrl = 'https://youtube.com/@ahmed-q2u8s';

class AppState extends ChangeNotifier {
  late SharedPreferences p;
  String lang = 'ar';
  int city = 0;
  bool gps = false, sound = true, vibrate = true;
  double? lat, lng;
  int total = 0, surah = 1, ayah = 1, streak = 0, goal = 2;
  String lastDone = '';
  List<Map<String, dynamic>> custom = [];

  int get li => langs.indexOf(lang);
  String t(String k) => tr[k]?[li] ?? k;
  bool get rtl => lang == 'ar';

  Future<void> load() async {
    p = await SharedPreferences.getInstance();
    lang = p.getString('lang') ?? 'ar';
    city = p.getInt('city') ?? 0;
    gps = p.getBool('gps') ?? false;
    lat = p.getDouble('lat');
    lng = p.getDouble('lng');
    sound = p.getBool('sound') ?? true;
    vibrate = p.getBool('vibrate') ?? true;
    total = p.getInt('total') ?? 0;
    surah = p.getInt('surah') ?? 1;
    ayah = p.getInt('ayah') ?? 1;
    streak = p.getInt('streak') ?? 0;
    goal = p.getInt('goal') ?? 2;
    lastDone = p.getString('lastDone') ?? '';
    try {
      custom = (jsonDecode(p.getString('custom') ?? '[]') as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      custom = [];
    }
    if (city >= cities.length) city = 0;
  }

  void _save() {
    p.setString('lang', lang);
    p.setInt('city', city);
    p.setBool('gps', gps);
    if (lat != null) p.setDouble('lat', lat!);
    if (lng != null) p.setDouble('lng', lng!);
    p.setBool('sound', sound);
    p.setBool('vibrate', vibrate);
    p.setInt('total', total);
    p.setInt('surah', surah);
    p.setInt('ayah', ayah);
    p.setInt('streak', streak);
    p.setInt('goal', goal);
    p.setString('lastDone', lastDone);
    p.setString('custom', jsonEncode(custom));
  }

  void set(void Function() f) {
    f();
    _save();
    notifyListeners();
  }

  void click() {
    if (sound) SystemSound.play(SystemSoundType.click);
    if (vibrate) HapticFeedback.selectionClick();
  }

  void done() {
    if (sound) {
      SystemSound.play(SystemSoundType.click);
      Future.delayed(const Duration(milliseconds: 160), () => SystemSound.play(SystemSoundType.click));
    }
    if (vibrate) HapticFeedback.heavyImpact();
  }

  Coordinates get coords {
    if (gps && lat != null && lng != null) return Coordinates(lat!, lng!);
    final c = cities[city];
    return Coordinates(c.lat, c.lng);
  }

  CalculationParameters params() {
    final x = CalculationMethod.muslim_world_league.getParameters();
    x.madhab = Madhab.shafi;
    return x;
  }

  Future<bool> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return false;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return false;
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low, timeLimit: const Duration(seconds: 20));
      lat = pos.latitude;
      lng = pos.longitude;
      return true;
    } catch (_) {
      return false;
    }
  }
}

String dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
DateTime? parseKey(String s) {
  final x = s.split('-');
  if (x.length != 3) return null;
  return DateTime(int.parse(x[0]), int.parse(x[1]), int.parse(x[2]));
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final s = AppState();
  await s.load();
  runApp(App(s));
}

class App extends StatelessWidget {
  final AppState s;
  const App(this.s, {super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: s,
      builder: (_, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: s.t('app'),
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kGreen, secondary: kGold),
          scaffoldBackgroundColor: kCream,
          appBarTheme: const AppBarTheme(backgroundColor: kCream, centerTitle: true),
        ),
        builder: (c, w) => Directionality(
            textDirection: s.rtl ? TextDirection.rtl : TextDirection.ltr, child: w!),
        home: Shell(s),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  final AppState s;
  const Shell(this.s, {super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('app'), style: const TextStyle(fontWeight: FontWeight.bold, color: kGreen))),
      body: SafeArea(
        child: IndexedStack(index: tab, children: [
          HomePage(s),
          AdhkarPage(s),
          WirdPage(s),
          SettingsPage(s),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) {
          s.click();
          setState(() => tab = i);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.access_time), label: s.t('home')),
          NavigationDestination(icon: const Icon(Icons.menu_book), label: s.t('adhkar')),
          NavigationDestination(icon: const Icon(Icons.auto_stories), label: s.t('wird')),
          NavigationDestination(icon: const Icon(Icons.settings), label: s.t('settings')),
        ],
      ),
    );
  }
}

// ---------------- Home ----------------
class HomePage extends StatefulWidget {
  final AppState s;
  const HomePage(this.s, {super.key});
  @override
  State<HomePage> createState() => _HomeState();
}

class _HomeState extends State<HomePage> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  String hm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  String two(int n) => n.toString().padLeft(2, '0');

  double qiblaBearing(Coordinates c) {
    const klat = 21.4225, klng = 39.8262;
    final p1 = c.latitude * math.pi / 180, p2 = klat * math.pi / 180;
    final dl = (klng - c.longitude) * math.pi / 180;
    final y = math.sin(dl) * math.cos(p2);
    final x = math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl);
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final c = s.coords;
    final now = DateTime.now();
    final pt = PrayerTimes(c, DateComponents.from(now), s.params());
    final entries = <MapEntry<String, DateTime>>[
      MapEntry('fajr', pt.fajr),
      MapEntry('sunrise', pt.sunrise),
      MapEntry('dhuhr', pt.dhuhr),
      MapEntry('asr', pt.asr),
      MapEntry('maghrib', pt.maghrib),
      MapEntry('isha', pt.isha),
    ];
    MapEntry<String, DateTime>? next;
    for (final e in entries) {
      if (e.value.isAfter(now)) {
        next = e;
        break;
      }
    }
    next ??= MapEntry(
        'fajr', PrayerTimes(c, DateComponents.from(now.add(const Duration(days: 1))), s.params()).fajr);
    final diff = next.value.difference(now);
    final cd = '${two(diff.inHours)}:${two(diff.inMinutes % 60)}:${two(diff.inSeconds % 60)}';
    final place = s.gps && s.lat != null ? s.t('useGps') : cities[s.city].name(s.li);
    final qb = qiblaBearing(c);

    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kGreen, Color(0xFF0B4F4A)]),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(children: [
          Text(place, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text('${s.t('next')}: ${s.t(next.key)}', style: const TextStyle(color: kGold, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(hm(next.value), style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(cd, style: const TextStyle(color: Colors.white70, fontSize: 22, letterSpacing: 2)),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Card(
        elevation: 0,
        child: Column(children: [
          for (final e in entries)
            ListTile(
              dense: true,
              selected: e.key == next.key,
              selectedColor: kGreen,
              leading: Icon(e.key == 'sunrise' ? Icons.wb_twilight : Icons.mosque, color: kGold),
              title: Text(s.t(e.key), style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: Text(hm(e.value), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
        ]),
      ),
      const SizedBox(height: 12),
      Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Text(s.t('qibla'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kGreen)),
            const SizedBox(height: 12),
            _Compass(qb: qb, s: s),
          ]),
        ),
      ),
    ]);
  }
}

class _Compass extends StatelessWidget {
  final double qb;
  final AppState s;
  const _Compass({required this.qb, required this.s});

  @override
  Widget build(BuildContext context) {
    final stream = FlutterCompass.events;
    if (stream == null) return _fallback();
    return StreamBuilder<CompassEvent>(
      stream: stream,
      builder: (ctx, snap) {
        final h = snap.data?.heading;
        if (snap.hasError || (snap.connectionState == ConnectionState.active && h == null)) return _fallback();
        if (h == null) return const SizedBox(height: 180, child: Center(child: CircularProgressIndicator()));
        final ang = (qb - h) * math.pi / 180;
        final aligned = ((qb - h) % 360 + 360) % 360;
        final ok = aligned < 5 || aligned > 355;
        return Column(children: [
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(alignment: Alignment.center, children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: ok ? kGreen : kGold, width: 4),
                  color: Colors.white,
                ),
              ),
              Transform.rotate(angle: ang, child: Icon(Icons.navigation, size: 120, color: ok ? kGreen : kGold)),
              const Positioned(top: 6, child: Icon(Icons.arrow_drop_down, color: Colors.black26)),
            ]),
          ),
          const SizedBox(height: 8),
          Text('${qb.toStringAsFixed(0)}°', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(s.t('qiblaHint'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
        ]);
      },
    );
  }

  Widget _fallback() => Text('${s.t('noCompass')} ${qb.toStringAsFixed(1)}°',
      textAlign: TextAlign.center, style: const TextStyle(fontSize: 16));
}

// ---------------- Adhkar ----------------
class AdhkarPage extends StatelessWidget {
  final AppState s;
  const AdhkarPage(this.s, {super.key});

  @override
  Widget build(BuildContext context) {
    final kinds = ['morning', 'evening', 'after', 'sleep'];
    final names = ['morning', 'evening', 'afterPrayer', 'sleep'];
    return DefaultTabController(
      length: 5,
      child: Column(children: [
        TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          onTap: (_) => s.click(),
          tabs: [for (final n in names) Tab(text: s.t(n)), Tab(text: s.t('tasbih'))],
        ),
        Expanded(
          child: TabBarView(children: [
            for (final k in kinds) Series(s: s, kind: k, key: ValueKey('$k${s.lang}')),
            TasbihTab(s),
          ]),
        ),
      ]),
    );
  }
}

class Series extends StatefulWidget {
  final AppState s;
  final String kind;
  const Series({super.key, required this.s, required this.kind});
  @override
  State<Series> createState() => _SeriesState();
}

class _SeriesState extends State<Series> {
  late List<Dhikr> list;
  int i = 0, rem = 0;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    list = adhkarOf(widget.kind);
    rem = list[0].count;
  }

  void tap() {
    if (finished) return;
    setState(() {
      rem--;
      if (rem <= 0) {
        widget.s.done();
        if (i + 1 < list.length) {
          i++;
          rem = list[i].count;
        } else {
          finished = true;
        }
      } else {
        widget.s.click();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    if (finished) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.check_circle, size: 80, color: kGreen),
            const SizedBox(height: 12),
            Text(s.t('completed'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => setState(() {
                finished = false;
                i = 0;
                rem = list[0].count;
              }),
              child: Text(s.t('restart')),
            ),
          ]),
        ),
      );
    }
    final d = list[i];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        LinearProgressIndicator(value: i / list.length, color: kGreen, minHeight: 6, borderRadius: BorderRadius.circular(4)),
        const SizedBox(height: 4),
        Text('${i + 1} / ${list.length}', style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 8),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: Column(children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(d.text,
                          textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, height: 1.9)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                CircleAvatar(
                  radius: 38,
                  backgroundColor: kGreen,
                  child: Text('$rem', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class TasbihTab extends StatefulWidget {
  final AppState s;
  const TasbihTab(this.s, {super.key});
  @override
  State<TasbihTab> createState() => _TasbihState();
}

class _TasbihState extends State<TasbihTab> {
  int sel = 0, count = 0;

  List<Dhikr> get all => [
        ...presets,
        ...widget.s.custom.map((e) => Dhikr(e['name'] as String, e['target'] as int)),
      ];

  void tap() {
    final s = widget.s;
    final d = all[sel.clamp(0, all.length - 1)];
    count++;
    s.set(() => s.total++);
    if (count >= d.count) {
      count = 0;
      s.done();
    } else {
      s.click();
    }
  }

  Future<void> addDialog() async {
    final s = widget.s;
    final n = TextEditingController(), g = TextEditingController(text: '33');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: s.rtl ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          title: Text(s.t('addDhikr')),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: n, decoration: InputDecoration(labelText: s.t('name'))),
            TextField(controller: g, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: s.t('target'))),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('add'))),
          ],
        ),
      ),
    );
    final target = int.tryParse(g.text) ?? 0;
    if (ok == true && n.text.trim().isNotEmpty && target > 0) {
      s.set(() => s.custom.add({'name': n.text.trim(), 'target': target}));
      setState(() {
        sel = all.length - 1;
        count = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final list = all;
    if (sel >= list.length) sel = 0;
    final d = list[sel];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        SizedBox(
          height: 48,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (int k = 0; k < list.length; k++)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: GestureDetector(
                  onLongPress: k >= presets.length
                      ? () {
                          s.set(() => s.custom.removeAt(k - presets.length));
                          setState(() {
                            sel = 0;
                            count = 0;
                          });
                        }
                      : null,
                  child: ChoiceChip(
                    label: Text(list[k].text.length > 22 ? '${list[k].text.substring(0, 22)}…' : list[k].text),
                    selected: sel == k,
                    onSelected: (_) => setState(() {
                      sel = k;
                      count = 0;
                    }),
                  ),
                ),
              ),
            ActionChip(avatar: const Icon(Icons.add, size: 18), label: Text(s.t('add')), onPressed: addDialog),
          ]),
        ),
        const SizedBox(height: 6),
        Text(s.t('colorHint'), style: const TextStyle(fontSize: 12, color: Colors.black45)),
        const SizedBox(height: 10),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Text(d.text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, color: kGreen, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: Center(
            child: GestureDetector(
              onTap: tap,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [kGreen, Color(0xFF0B4F4A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  border: Border.all(color: kGold, width: 5),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 6))],
                ),
                alignment: Alignment.center,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('$count', style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.bold)),
                  Text('/ ${d.count}', style: const TextStyle(color: Colors.white70, fontSize: 20)),
                ]),
              ),
            ),
          ),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${s.t('total')}: ${s.total}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Row(children: [
            TextButton(onPressed: () => setState(() => count = 0), child: Text(s.t('reset'))),
          ]),
        ]),
      ]),
    );
  }
}

// ---------------- Wird ----------------
class WirdPage extends StatelessWidget {
  final AppState s;
  const WirdPage(this.s, {super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final last = parseKey(s.lastDone);
    final gap = last == null ? 0 : daysBetween(last, today);
    final doneToday = last != null && gap == 0;
    final alive = last != null && gap <= 1;
    final shownStreak = alive ? s.streak : 0;
    final missed = last == null ? 0 : math.max(0, gap - 1);
    final extra = missed * s.goal;
    final perDay = s.goal + (extra / 3).ceil();

    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kGreen, Color(0xFF0B4F4A)]),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          Column(children: [
            const Icon(Icons.local_fire_department, color: kGold, size: 40),
            Text('$shownStreak ${s.t('days')}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            Text(s.t('streak'), style: const TextStyle(color: Colors.white70)),
          ]),
        ]),
      ),
      const SizedBox(height: 12),
      Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t('lastRead'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kGreen)),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: s.surah,
              decoration: InputDecoration(labelText: s.t('surah')),
              isExpanded: true,
              items: [
                for (int i = 0; i < surahs.length; i++) DropdownMenuItem(value: i + 1, child: Text('${i + 1}. ${surahs[i]}')),
              ],
              onChanged: (v) => s.set(() => s.surah = v ?? 1),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Text('${s.t('ayah')}: ', style: const TextStyle(fontSize: 16)),
              IconButton(onPressed: () => s.set(() => s.ayah = math.max(1, s.ayah - 1)), icon: const Icon(Icons.remove_circle_outline)),
              Text('${s.ayah}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(onPressed: () => s.set(() => s.ayah = math.min(286, s.ayah + 1)), icon: const Icon(Icons.add_circle_outline)),
              IconButton(onPressed: () => s.set(() => s.ayah = math.min(286, s.ayah + 10)), icon: const Icon(Icons.fast_forward)),
            ]),
            Text('${s.t('saved')} ✓', style: const TextStyle(color: Colors.black45, fontSize: 12)),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(s.t('goal'), style: const TextStyle(fontSize: 16)),
              Row(children: [
                IconButton(onPressed: () => s.set(() => s.goal = math.max(1, s.goal - 1)), icon: const Icon(Icons.remove_circle_outline)),
                Text('${s.goal}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(onPressed: () => s.set(() => s.goal = math.min(60, s.goal + 1)), icon: const Icon(Icons.add_circle_outline)),
              ]),
            ]),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: doneToday
                    ? null
                    : () {
                        s.done();
                        s.set(() {
                          s.streak = (last != null && gap == 1) ? s.streak + 1 : 1;
                          s.lastDone = dayKey(DateTime.now());
                        });
                      },
                icon: const Icon(Icons.check),
                label: Text(doneToday ? s.t('doneToday') : s.t('markDone')),
              ),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        elevation: 0,
        color: const Color(0xFFFFF8E1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t('plan'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            Text(missed == 0
                ? s.t('planNone')
                : '${s.t('planMiss')}: $missed\n$perDay ${s.t('planPerDay')}'),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 56,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B1F1E)),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => KhushuPage(s))),
          icon: const Icon(Icons.nightlight_round, color: kGold),
          label: Text(s.t('khushu'), style: const TextStyle(fontSize: 18)),
        ),
      ),
    ]);
  }
}

class KhushuPage extends StatefulWidget {
  final AppState s;
  const KhushuPage(this.s, {super.key});
  @override
  State<KhushuPage> createState() => _KhushuState();
}

class _KhushuState extends State<KhushuPage> with SingleTickerProviderStateMixin {
  late AnimationController ac;
  Timer? tm;
  int idx = 0, count = 0, sec = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    ac = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    tm = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => sec++);
    });
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    ac.dispose();
    tm?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final d = presets[idx];
    String two(int n) => n.toString().padLeft(2, '0');
    return Directionality(
      textDirection: s.rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF071513),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            count++;
            s.set(() => s.total++);
            if (count >= d.count) {
              count = 0;
              s.done();
            } else {
              s.click();
            }
            setState(() {});
          },
          onHorizontalDragEnd: (_) => setState(() {
            idx = (idx + 1) % presets.length;
            count = 0;
          }),
          child: SafeArea(
            child: Stack(children: [
              Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  ScaleTransition(
                    scale: Tween(begin: 0.85, end: 1.1).animate(CurvedAnimation(parent: ac, curve: Curves.easeInOut)),
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kGreen.withOpacity(0.25),
                        border: Border.all(color: kGold.withOpacity(0.6), width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 60, fontWeight: FontWeight.w300)),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(d.text, textAlign: TextAlign.center, style: const TextStyle(color: kGold, fontSize: 28)),
                  ),
                  const SizedBox(height: 8),
                  Text('${count} / ${d.count}', style: const TextStyle(color: Colors.white54)),
                  const SizedBox(height: 24),
                  Text('${two(sec ~/ 60)}:${two(sec % 60)}', style: const TextStyle(color: Colors.white38, fontSize: 18)),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(s.t('tapCount'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white30, fontSize: 12)),
                  ),
                ]),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white54),
                  label: Text(s.t('exit'), style: const TextStyle(color: Colors.white54)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------------- Settings ----------------
class SettingsPage extends StatelessWidget {
  final AppState s;
  const SettingsPage(this.s, {super.key});

  void snack(BuildContext c, String m) =>
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(s.t('language'), style: const TextStyle(fontWeight: FontWeight.bold, color: kGreen)),
      const SizedBox(height: 8),
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'ar', label: Text('العربية')),
          ButtonSegment(value: 'en', label: Text('English')),
          ButtonSegment(value: 'fr', label: Text('Français')),
        ],
        selected: {s.lang},
        onSelectionChanged: (v) => s.set(() => s.lang = v.first),
      ),
      const SizedBox(height: 16),
      SwitchListTile(
        title: Text(s.t('useGps')),
        value: s.gps,
        onChanged: (v) async {
          if (!v) {
            s.set(() => s.gps = false);
            return;
          }
          snack(context, s.t('locating'));
          final ok = await s.locate();
          s.set(() => s.gps = ok);
          if (!ok && context.mounted) snack(context, s.t('locDenied'));
        },
      ),
      DropdownButtonFormField<int>(
        value: s.city,
        isExpanded: true,
        decoration: InputDecoration(labelText: s.t('city'), border: const OutlineInputBorder()),
        items: [
          for (int i = 0; i < cities.length; i++) DropdownMenuItem(value: i, child: Text(cities[i].name(s.li))),
        ],
        onChanged: s.gps ? null : (v) => s.set(() => s.city = v ?? 0),
      ),
      SwitchListTile(title: Text(s.t('sound')), value: s.sound, onChanged: (v) => s.set(() => s.sound = v)),
      SwitchListTile(
        title: Text(s.t('vibration')),
        value: s.vibrate,
        onChanged: (v) => s.set(() => s.vibrate = v),
      ),
      const SizedBox(height: 12),
      Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            SizedBox(width: 96, height: 96, child: CustomPaint(painter: LogoPainter())),
            const SizedBox(height: 10),
            Text(s.t('channelDesc'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Directionality(
              textDirection: TextDirection.ltr,
              child: Text('@Ahmed-q2u8s', style: TextStyle(color: Colors.black54)),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(const ClipboardData(text: channelUrl));
                  if (context.mounted) snack(context, s.t('copied'));
                },
                icon: const Icon(Icons.copy),
                label: Text(s.t('copy')),
              ),
              FilledButton.icon(
                onPressed: () async {
                  bool ok = false;
                  try {
                    ok = await launchUrl(Uri.parse(channelUrl), mode: LaunchMode.externalApplication);
                  } catch (_) {}
                  if (!ok && context.mounted) snack(context, s.t('noNet'));
                },
                icon: const Icon(Icons.open_in_new),
                label: Text(s.t('open')),
              ),
            ]),
          ]),
        ),
      ),
    ]);
  }
}

class LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(w * 0.24)),
      Paint()
        ..shader = const LinearGradient(colors: [kGreen, Color(0xFF0B4F4A)], begin: Alignment.topCenter, end: Alignment.bottomCenter)
            .createShader(rect),
    );
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: Offset(w * 0.46, w * 0.52), radius: w * 0.29)),
      Path()..addOval(Rect.fromCircle(center: Offset(w * 0.58, w * 0.45), radius: w * 0.26)),
    );
    canvas.drawPath(moon, Paint()..color = kGold);
    final star = Path();
    final c = Offset(w * 0.70, w * 0.36);
    for (int i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final r = i.isEven ? w * 0.09 : w * 0.035;
      final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      i == 0 ? star.moveTo(pt.dx, pt.dy) : star.lineTo(pt.dx, pt.dy);
    }
    star.close();
    canvas.drawPath(star, Paint()..color = kGold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
