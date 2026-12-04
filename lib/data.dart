const langs = ['ar', 'en', 'fr'];

const Map<String, List<String>> tr = {
  'app': ['رفيق أحمد', 'Raafiq Ahmed', 'Raafiq Ahmed'],
  'home': ['الرئيسية', 'Home', 'Accueil'],
  'adhkar': ['الأذكار', 'Adhkar', 'Adhkar'],
  'wird': ['الورد', 'Wird', 'Wird'],
  'settings': ['الإعدادات', 'Settings', 'Réglages'],
  'fajr': ['الفجر', 'Fajr', 'Fajr'],
  'sunrise': ['الشروق', 'Sunrise', 'Lever du soleil'],
  'dhuhr': ['الظهر', 'Dhuhr', 'Dhouhr'],
  'asr': ['العصر', 'Asr', 'Asr'],
  'maghrib': ['المغرب', 'Maghrib', 'Maghrib'],
  'isha': ['العشاء', 'Isha', 'Icha'],
  'next': ['الصلاة القادمة', 'Next prayer', 'Prochaine prière'],
  'qibla': ['اتجاه القبلة', 'Qibla direction', 'Direction de la Qibla'],
  'qiblaHint': ['أدر الهاتف حتى يشير السهم للأعلى', 'Turn the phone until the arrow points up', 'Tournez le téléphone jusqu\'à ce que la flèche pointe vers le haut'],
  'noCompass': ['البوصلة غير متوفرة. اتجاه القبلة من الشمال:', 'Compass unavailable. Qibla from north:', 'Boussole indisponible. Qibla depuis le nord :'],
  'city': ['المدينة', 'City', 'Ville'],
  'useGps': ['استخدام الموقع (GPS)', 'Use location (GPS)', 'Utiliser la position (GPS)'],
  'locating': ['جارٍ تحديد الموقع...', 'Locating...', 'Localisation...'],
  'locDenied': ['تعذر تحديد الموقع، تم استخدام المدينة المختارة', 'Location unavailable, using the selected city', 'Position indisponible, ville sélectionnée utilisée'],
  'morning': ['الصباح', 'Morning', 'Matin'],
  'evening': ['المساء', 'Evening', 'Soir'],
  'afterPrayer': ['بعد الصلاة', 'After prayer', 'Après la prière'],
  'sleep': ['النوم', 'Sleep', 'Sommeil'],
  'tasbih': ['السبحة', 'Tasbih', 'Tasbih'],
  'total': ['المجموع الكلي', 'Total', 'Total'],
  'reset': ['تصفير', 'Reset', 'Remettre à zéro'],
  'restart': ['إعادة', 'Restart', 'Recommencer'],
  'addDhikr': ['إضافة ذكر', 'Add dhikr', 'Ajouter un dhikr'],
  'add': ['إضافة', 'Add', 'Ajouter'],
  'cancel': ['إلغاء', 'Cancel', 'Annuler'],
  'name': ['نص الذكر', 'Dhikr text', 'Texte du dhikr'],
  'target': ['العدد', 'Count', 'Nombre'],
  'completed': ['تقبل الله، أتممت الأذكار', 'May Allah accept it, you completed the adhkar', 'Qu\'Allah accepte, vous avez terminé les adhkar'],
  'sound': ['المؤثرات الصوتية', 'Sound effects', 'Effets sonores'],
  'vibration': ['الاهتزاز', 'Vibration', 'Vibration'],
  'language': ['اللغة', 'Language', 'Langue'],
  'channel': ['قناة أحمد', 'Ahmed\'s channel', 'Chaîne d\'Ahmed'],
  'channelDesc': ['أحمد | محتوى ديني وتوعوي', 'Ahmed | Religious & awareness content', 'Ahmed | Contenu religieux et de sensibilisation'],
  'copy': ['نسخ الرابط', 'Copy link', 'Copier le lien'],
  'open': ['فتح', 'Open', 'Ouvrir'],
  'copied': ['تم النسخ', 'Copied', 'Copié'],
  'noNet': ['تعذر الفتح، تحقق من الإنترنت', 'Could not open, check your internet', 'Ouverture impossible, vérifiez Internet'],
  'streak': ['سلسلة الأيام', 'Day streak', 'Série de jours'],
  'days': ['يوم', 'days', 'jours'],
  'lastRead': ['آخر موضع قراءة', 'Last reading position', 'Dernière lecture'],
  'surah': ['السورة', 'Surah', 'Sourate'],
  'ayah': ['الآية', 'Ayah', 'Verset'],
  'saveProgress': ['حفظ الموضع', 'Save position', 'Enregistrer'],
  'saved': ['تم الحفظ', 'Saved', 'Enregistré'],
  'markDone': ['أتممت ورد اليوم', 'I finished today\'s wird', 'J\'ai terminé le wird du jour'],
  'doneToday': ['تم ورد اليوم ✓', 'Today\'s wird done ✓', 'Wird du jour terminé ✓'],
  'goal': ['الورد اليومي (صفحات)', 'Daily wird (pages)', 'Wird quotidien (pages)'],
  'plan': ['خطة التعويض', 'Make-up plan', 'Plan de rattrapage'],
  'planNone': ['لا توجد أيام فائتة، استمر بارك الله فيك', 'No missed days, keep going', 'Aucun jour manqué, continuez'],
  'planMiss': ['أيام فائتة', 'Missed days', 'Jours manqués'],
  'planPerDay': ['صفحة يوميًا لمدة 3 أيام', 'pages per day for 3 days', 'pages par jour pendant 3 jours'],
  'khushu': ['وضع الخشوع', 'Khushu mode', 'Mode recueillement'],
  'exit': ['خروج', 'Exit', 'Quitter'],
  'tapCount': ['المس الشاشة للتسبيح، اسحب لتغيير الذكر', 'Tap to count, swipe to change dhikr', 'Touchez pour compter, glissez pour changer'],
  'colorHint': ['اضغط مطولًا على ذكر مخصص لحذفه', 'Long-press a custom dhikr to delete', 'Appui long sur un dhikr perso pour le supprimer'],
};

class City {
  final String ar, en, fr;
  final double lat, lng;
  const City(this.ar, this.en, this.fr, this.lat, this.lng);
  String name(int li) => [ar, en, fr][li];
}

const cities = [
  City('مكة المكرمة', 'Mecca', 'La Mecque', 21.4225, 39.8262),
  City('المدينة المنورة', 'Medina', 'Médine', 24.4672, 39.6111),
  City('الرياض', 'Riyadh', 'Riyad', 24.7136, 46.6753),
  City('جدة', 'Jeddah', 'Djeddah', 21.4858, 39.1925),
  City('القاهرة', 'Cairo', 'Le Caire', 30.0444, 31.2357),
  City('الإسكندرية', 'Alexandria', 'Alexandrie', 31.2001, 29.9187),
  City('الجزائر', 'Algiers', 'Alger', 36.7538, 3.0588),
  City('الدار البيضاء', 'Casablanca', 'Casablanca', 33.5731, -7.5898),
  City('الرباط', 'Rabat', 'Rabat', 34.0209, -6.8416),
  City('تونس', 'Tunis', 'Tunis', 36.8065, 10.1815),
  City('طرابلس', 'Tripoli', 'Tripoli', 32.8872, 13.1913),
  City('الخرطوم', 'Khartoum', 'Khartoum', 15.5007, 32.5599),
  City('نواكشوط', 'Nouakchott', 'Nouakchott', 18.0735, -15.9582),
  City('بغداد', 'Baghdad', 'Bagdad', 33.3152, 44.3661),
  City('دمشق', 'Damascus', 'Damas', 33.5138, 36.2765),
  City('عمّان', 'Amman', 'Amman', 31.9454, 35.9284),
  City('القدس', 'Jerusalem', 'Jérusalem', 31.7683, 35.2137),
  City('بيروت', 'Beirut', 'Beyrouth', 33.8938, 35.5018),
  City('الكويت', 'Kuwait City', 'Koweït', 29.3759, 47.9774),
  City('الدوحة', 'Doha', 'Doha', 25.2854, 51.531),
  City('دبي', 'Dubai', 'Dubaï', 25.2048, 55.2708),
  City('مسقط', 'Muscat', 'Mascate', 23.588, 58.3829),
  City('صنعاء', 'Sanaa', 'Sanaa', 15.3694, 44.191),
  City('إسطنبول', 'Istanbul', 'Istanbul', 41.0082, 28.9784),
  City('باريس', 'Paris', 'Paris', 48.8566, 2.3522),
  City('مرسيليا', 'Marseille', 'Marseille', 43.2965, 5.3698),
  City('بروكسل', 'Brussels', 'Bruxelles', 50.8503, 4.3517),
  City('لندن', 'London', 'Londres', 51.5072, -0.1276),
  City('برلين', 'Berlin', 'Berlin', 52.52, 13.405),
  City('نيويورك', 'New York', 'New York', 40.7128, -74.006),
  City('جاكرتا', 'Jakarta', 'Jakarta', -6.2088, 106.8456),
  City('كراتشي', 'Karachi', 'Karachi', 24.8607, 67.0011),
];

class Dhikr {
  final String text;
  final int count;
  const Dhikr(this.text, this.count);
}

const _kursi =
    'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ وَلَا يَئُودُهُ حِفْظُهُمَا وَهُوَ الْعَلِيُّ الْعَظِيمُ';
const _ikhlas =
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\nقُلْ هُوَ اللَّهُ أَحَدٌ * اللَّهُ الصَّمَدُ * لَمْ يَلِدْ وَلَمْ يُولَدْ * وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ';
const _falaq =
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\nقُلْ أَعُوذُ بِرَبِّ الْفَلَقِ * مِنْ شَرِّ مَا خَلَقَ * وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ * وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ * وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ';
const _nas =
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ\nقُلْ أَعُوذُ بِرَبِّ النَّاسِ * مَلِكِ النَّاسِ * إِلَٰهِ النَّاسِ * مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ * الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ * مِنَ الْجِنَّةِ وَالنَّاسِ';
const _sayyid =
    'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ';

List<Dhikr> adhkarOf(String kind) {
  switch (kind) {
    case 'morning':
    case 'evening':
      final m = kind == 'morning';
      return [
        const Dhikr(_kursi, 1),
        const Dhikr(_ikhlas, 3),
        const Dhikr(_falaq, 3),
        const Dhikr(_nas, 3),
        Dhikr(
            '${m ? 'أَصْبَحْنَا وَأَصْبَحَ' : 'أَمْسَيْنَا وَأَمْسَى'} الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
            1),
        const Dhikr(_sayyid, 1),
        const Dhikr('رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ نَبِيًّا', 3),
        const Dhikr('بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ', 3),
        const Dhikr('سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 100),
        const Dhikr('أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', 100),
        const Dhikr('اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', 10),
      ];
    case 'after':
      return const [
        Dhikr('أَسْتَغْفِرُ اللَّهَ', 3),
        Dhikr('اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ', 1),
        Dhikr('سُبْحَانَ اللَّهِ', 33),
        Dhikr('الْحَمْدُ لِلَّهِ', 33),
        Dhikr('اللَّهُ أَكْبَرُ', 33),
        Dhikr('لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ', 1),
        Dhikr(_kursi, 1),
      ];
    default:
      return const [
        Dhikr(_kursi, 1),
        Dhikr(_ikhlas, 3),
        Dhikr(_falaq, 3),
        Dhikr(_nas, 3),
        Dhikr('بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', 1),
        Dhikr('سُبْحَانَ اللَّهِ', 33),
        Dhikr('الْحَمْدُ لِلَّهِ', 33),
        Dhikr('اللَّهُ أَكْبَرُ', 34),
        Dhikr('اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ', 3),
      ];
  }
}

const presets = [
  Dhikr('سُبْحَانَ اللَّهِ', 33),
  Dhikr('الْحَمْدُ لِلَّهِ', 33),
  Dhikr('اللَّهُ أَكْبَرُ', 33),
  Dhikr('لَا إِلَهَ إِلَّا اللَّهُ', 100),
  Dhikr('أَسْتَغْفِرُ اللَّهَ', 100),
  Dhikr('اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ', 100),
];

const surahs = [
  'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام', 'الأعراف', 'الأنفال', 'التوبة', 'يونس',
  'هود', 'يوسف', 'الرعد', 'إبراهيم', 'الحجر', 'النحل', 'الإسراء', 'الكهف', 'مريم', 'طه',
  'الأنبياء', 'الحج', 'المؤمنون', 'النور', 'الفرقان', 'الشعراء', 'النمل', 'القصص', 'العنكبوت', 'الروم',
  'لقمان', 'السجدة', 'الأحزاب', 'سبأ', 'فاطر', 'يس', 'الصافات', 'ص', 'الزمر', 'غافر',
  'فصلت', 'الشورى', 'الزخرف', 'الدخان', 'الجاثية', 'الأحقاف', 'محمد', 'الفتح', 'الحجرات', 'ق',
  'الذاريات', 'الطور', 'النجم', 'القمر', 'الرحمن', 'الواقعة', 'الحديد', 'المجادلة', 'الحشر', 'الممتحنة',
  'الصف', 'الجمعة', 'المنافقون', 'التغابن', 'الطلاق', 'التحريم', 'الملك', 'القلم', 'الحاقة', 'المعارج',
  'نوح', 'الجن', 'المزمل', 'المدثر', 'القيامة', 'الإنسان', 'المرسلات', 'النبأ', 'النازعات', 'عبس',
  'التكوير', 'الانفطار', 'المطففين', 'الانشقاق', 'البروج', 'الطارق', 'الأعلى', 'الغاشية', 'الفجر', 'البلد',
  'الشمس', 'الليل', 'الضحى', 'الشرح', 'التين', 'العلق', 'القدر', 'البينة', 'الزلزلة', 'العاديات',
  'القارعة', 'التكاثر', 'العصر', 'الهمزة', 'الفيل', 'قريش', 'الماعون', 'الكوثر', 'الكافرون', 'النصر',
  'المسد', 'الإخلاص', 'الفلق', 'الناس',
];
