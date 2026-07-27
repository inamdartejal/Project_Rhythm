enum AppLanguage { english, marathi }

class AppStrings {
  static const Map<String, Map<AppLanguage, String>> _strings = {
    'app_title': {
      AppLanguage.english: 'RhythmSheet',
      AppLanguage.marathi: 'रिदमशीट',
    },
    'hero_title': {
      AppLanguage.english: 'Live Rhythm Notation & Performance',
      AppLanguage.marathi: 'लाइव्ह रिदम नोटेशन व परफॉर्मन्स',
    },
    'hero_subtitle': {
      AppLanguage.english:
          'Replace pen-and-paper rhythm sheets with dynamic measure grids, Marathi Bol notation, tempo controls, and background audio sync.',
      AppLanguage.marathi:
          'कागदी ठेका शीट्सऐवजी डायनॅमिक मेझर ग्रिड्स, मराठी बोल पद्धत, टेम्पो नियंत्रक आणि बॅकग्राउंड ऑडिओ वापरा.',
    },
    'select_instrument': {
      AppLanguage.english: 'SELECT INSTRUMENT',
      AppLanguage.marathi: 'वाद्य निवडा',
    },
    'browse_all_songs': {
      AppLanguage.english: 'BROWSE ALL SONGS & RHYTHM SHEETS',
      AppLanguage.marathi: 'सर्व गाणी व ठेका शीट्स पहा',
    },
    'songs_count': {
      AppLanguage.english: 'Songs',
      AppLanguage.marathi: 'गाणी',
    },
    'reset_data': {
      AppLanguage.english: 'Reset Data',
      AppLanguage.marathi: 'डेटा रीसेट करा',
    },
    'reset_confirm': {
      AppLanguage.english: 'This will restore default seed rhythm sheets.',
      AppLanguage.marathi: 'हे डीफॉल्ट ठेका शीट्स पुन्हा रिस्टोअर करेल.',
    },
    'all_rhythm_sheets': {
      AppLanguage.english: 'All Rhythm Sheets',
      AppLanguage.marathi: 'सर्व रिदम शीट्स',
    },
    'instrument_rhythm_sheets': {
      AppLanguage.english: 'Instrument Rhythm Sheets',
      AppLanguage.marathi: 'वाद्यांच्या रिदम शीट्स',
    },
    'search_hint': {
      AppLanguage.english: 'Search songs by title, scale, or notes...',
      AppLanguage.marathi: 'गाण्याचे नाव, स्केल किंवा नोट्स शोधा...',
    },
    'all_instruments': {
      AppLanguage.english: 'All Instruments',
      AppLanguage.marathi: 'सर्व वाद्ये',
    },
    'no_sheets_found': {
      AppLanguage.english: 'No rhythm sheets found',
      AppLanguage.marathi: 'कोणतीही रिदम शीट सापडली नाही',
    },
    'create_first_sheet': {
      AppLanguage.english: 'CREATE FIRST RHYTHM SHEET',
      AppLanguage.marathi: 'पहिली रिदम शीट तयार करा',
    },
    'new_sheet': {
      AppLanguage.english: 'NEW SHEET',
      AppLanguage.marathi: 'नवीन शीट',
    },
    'performance_view': {
      AppLanguage.english: 'PERFORMANCE VIEW',
      AppLanguage.marathi: 'परफॉर्मन्स व्ह्यू',
    },
    'edit_grid': {
      AppLanguage.english: 'EDIT GRID',
      AppLanguage.marathi: 'ग्रिड संपादीत करा',
    },
    'pattern_reference_table': {
      AppLanguage.english: 'PATTERN REFERENCE TABLE',
      AppLanguage.marathi: 'पॅटर्न संदर्भ तक्ता (बोल)',
    },
    'metronome': {
      AppLanguage.english: 'METRONOME',
      AppLanguage.marathi: 'मेट्रोनोम',
    },
    'tempo': {
      AppLanguage.english: 'TEMPO:',
      AppLanguage.marathi: 'टेम्पो:',
    },
    'scale_transpose': {
      AppLanguage.english: 'SCALE TRANSPOSE:',
      AppLanguage.marathi: 'स्केल ट्यूनिंग (स्वर):',
    },
    'export_pdf': {
      AppLanguage.english: 'EXPORT PDF',
      AppLanguage.marathi: 'PDF एक्सपोर्ट',
    },
    'export_pdf_tooltip': {
      AppLanguage.english: 'Export Printable Tablet PDF',
      AppLanguage.marathi: 'प्रिंट योग्य PDF एक्सपोर्ट करा',
    },
    'add_measure_block': {
      AppLanguage.english: 'ADD MEASURE BLOCK',
      AppLanguage.marathi: 'मेझर ब्लॉक जोडा',
    },
    'manage_patterns': {
      AppLanguage.english: 'PATTERNS',
      AppLanguage.marathi: 'पॅटर्न्स',
    },
    'repeat_bar': {
      AppLanguage.english: 'Repeat Bar',
      AppLanguage.marathi: 'पुनरावृत्ती बार',
    },
    'beats': {
      AppLanguage.english: 'BEATS',
      AppLanguage.marathi: 'मात्रा',
    },
    'theme_toggle': {
      AppLanguage.english: 'Theme',
      AppLanguage.marathi: 'थीम बदला',
    },
    'lang_toggle': {
      AppLanguage.english: 'मराठी',
      AppLanguage.marathi: 'English',
    },
    'search_spotify': {
      AppLanguage.english: 'Search Spotify / Songs',
      AppLanguage.marathi: 'गाणे शोधा (Spotify / ऑडिओ)',
    },
    'bol_synth': {
      AppLanguage.english: 'BOL SYNTHESIZER',
      AppLanguage.marathi: 'बोल आवाज (ध्वनी)',
    },
    // Instrument Names in Marathi
    'dholak': {
      AppLanguage.english: 'Dholak',
      AppLanguage.marathi: 'धोलक',
    },
    'tabla': {
      AppLanguage.english: 'Tabla',
      AppLanguage.marathi: 'तबला',
    },
    'octapad': {
      AppLanguage.english: 'Octapad',
      AppLanguage.marathi: 'ऑक्टापॅड',
    },
    'congo': {
      AppLanguage.english: 'Congo / Bongo',
      AppLanguage.marathi: 'काँगो / बाँगो',
    },
    'tasha': {
      AppLanguage.english: 'Tasha & Dhol',
      AppLanguage.marathi: 'ताशा व ढोल',
    },
  };

  static String get(String key, AppLanguage lang) {
    if (_strings.containsKey(key)) {
      return _strings[key]![lang] ?? _strings[key]![AppLanguage.english]!;
    }
    return key;
  }
}
