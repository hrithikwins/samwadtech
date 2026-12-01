import 'dart:core';

class SanskritTransliteration {
  static final RegExp _devanagariRegex = RegExp(r'[\u0900-\u097F]');

  /// Detects if the string contains any Devanagari characters.
  static bool isDevanagari(String text) {
    return _devanagariRegex.hasMatch(text);
  }

  // Devanagari vowel mapping
  static const Map<String, String> _vowels = {
    'अ': 'a', 'आ': 'ā', 'इ': 'i', 'ई': 'ī', 'उ': 'u', 'ऊ': 'ū',
    'ऋ': 'ṛ', 'ॠ': 'ṝ', 'ऌ': 'ḷ', 'ॡ': 'ḹ', 'ए': 'e', 'ऐ': 'ai',
    'ओ': 'o', 'औ': 'au'
  };

  // Devanagari vowel sign (matra) mapping
  static const Map<String, String> _matras = {
    'ा': 'ā', 'ि': 'i', 'ी': 'ī', 'ु': 'u', 'ू': 'ū',
    'ृ': 'ṛ', 'ॄ': 'ṝ', 'ॢ': 'ḷ', 'ॣ': 'ḹ', 'े': 'e', 'ै': 'ai',
    'ो': 'o', 'ौ': 'au'
  };

  // Devanagari consonant mapping
  static const Map<String, String> _consonants = {
    'क': 'k', 'ख': 'kh', 'ग': 'g', 'घ': 'gh', 'ङ': 'ṅ',
    'च': 'c', 'छ': 'ch', 'ज': 'j', 'झ': 'jh', 'ञ': 'ñ',
    'ट': 'ṭ', 'ठ': 'ṭh', 'ड': 'ḍ', 'ढ': 'ḍh', 'ण': 'ṇ',
    'त': 't', 'थ': 'th', 'द': 'd', 'ध': 'dh', 'न': 'n',
    'प': 'p', 'फ': 'ph', 'ब': 'b', 'भ': 'bh', 'म': 'm',
    'य': 'y', 'र': 'r', 'ल': 'l', 'व': 'v',
    'श': 'ś', 'ष': 'ṣ', 'स': 's', 'ह': 'h',
    'ळ': 'ḷ', 'क्ष': 'kṣ', 'ज्ञ': 'jñ'
  };

  static const Map<String, String> _modifiers = {
    'ं': 'ṃ',
    'ः': 'ḥ',
    'ँ': 'm̐'
  };

  /// Transliterates Devanagari text to IAST script.
  static String devanagariToIast(String text) {
    final buffer = StringBuffer();
    final chars = text.runes.map((r) => String.fromCharCode(r)).toList();
    
    for (int i = 0; i < chars.length; i++) {
      final char = chars[i];
      
      if (_vowels.containsKey(char)) {
        buffer.write(_vowels[char]);
      } else if (_consonants.containsKey(char)) {
        buffer.write(_consonants[char]);
        
        // Peek at next character to determine if we append implicit 'a'
        bool hasNext = i + 1 < chars.length;
        if (hasNext) {
          final nextChar = chars[i + 1];
          if (nextChar == '्') {
            // Halant/Virama: suppresses the implicit 'a'
            i++; // Skip the virama
          } else if (_matras.containsKey(nextChar)) {
            // Vowel sign: write the vowel sign's sound instead of implicit 'a'
            buffer.write(_matras[nextChar]);
            i++; // Skip the matra
          } else if (_modifiers.containsKey(nextChar)) {
            // Modifier like Anusvara/Visarga: write implicit 'a' then modifier
            buffer.write('a');
            buffer.write(_modifiers[nextChar]);
            i++; // Skip modifier
          } else {
            // Another consonant or independent character: append implicit 'a'
            buffer.write('a');
          }
        } else {
          // Last character is a consonant: append implicit 'a'
          buffer.write('a');
        }
      } else if (_modifiers.containsKey(char)) {
        buffer.write(_modifiers[char]);
      } else if (char == '्') {
        // Standalone virama (should have been skipped)
        // do nothing
      } else {
        // Leave non-Devanagari characters unchanged
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  /// Simplifies IAST characters to plain English equivalents.
  static String iastToEnglish(String text) {
    String res = text;
    final Map<String, String> replacements = {
      'ā': 'a', 'ī': 'i', 'ū': 'u',
      'ṛ': 'ri', 'ṝ': 'ri', 'ḷ': 'l', 'ḹ': 'l',
      'ṅ': 'n', 'ñ': 'n',
      'ṭ': 't', 'ṭh': 'th', 'ḍ': 'd', 'ḍh': 'dh', 'ṇ': 'n',
      'ś': 'sh', 'ṣ': 'sh',
      'ṃ': 'm', 'ḥ': 'h'
    };
    replacements.forEach((key, value) {
      res = res.replaceAll(key, value);
      res = res.replaceAll(key.toUpperCase(), value.toUpperCase());
    });
    return res;
  }

  /// Approximate English spelling mapping to Devanagari.
  static String englishToDevanagari(String text) {
    String result = text.toLowerCase();
    
    const replacements = [
      MapEntry('ksh', 'क्ष'),
      MapEntry('gy', 'ज्ञ'),
      MapEntry('jn', 'ज्ञ'),
      MapEntry('kh', 'ख'),
      MapEntry('gh', 'घ'),
      MapEntry('ch', 'च'),
      MapEntry('jh', 'झ'),
      MapEntry('th', 'त'),
      MapEntry('dh', 'ध'),
      MapEntry('ph', 'फ'),
      MapEntry('bh', 'भ'),
      MapEntry('sh', 'श'),
      MapEntry('k', 'क'),
      MapEntry('g', 'ग'),
      MapEntry('c', 'च'),
      MapEntry('j', 'ज'),
      MapEntry('t', 'त'),
      MapEntry('d', 'द'),
      MapEntry('n', 'न'),
      MapEntry('p', 'प'),
      MapEntry('b', 'ब'),
      MapEntry('m', 'म'),
      MapEntry('y', 'य'),
      MapEntry('r', 'र'),
      MapEntry('l', 'ल'),
      MapEntry('v', 'व'),
      MapEntry('w', 'व'),
      MapEntry('s', 'स'),
      MapEntry('h', 'ह'),
      MapEntry('aa', 'ा'),
      MapEntry('a', 'ा'),
      MapEntry('ee', 'ी'),
      MapEntry('i', 'ि'),
      MapEntry('oo', 'ू'),
      MapEntry('u', 'ु'),
      MapEntry('e', 'े'),
      MapEntry('o', 'ो'),
    ];

    final buffer = StringBuffer();
    int idx = 0;
    while (idx < result.length) {
      bool matched = false;
      for (final entry in replacements) {
        if (result.startsWith(entry.key, idx)) {
          final isVowel = 'aeiou'.contains(entry.key[0]);
          if (isVowel) {
            final val = entry.value;
            if (buffer.isEmpty) {
              final Map<String, String> indVowels = {
                'ा': 'आ', 'ि': 'इ', 'ी': 'ई', 'ु': 'उ', 'ू': 'ऊ', 'े': 'ए', 'ो': 'ओ'
              };
              buffer.write(indVowels[val] ?? 'अ');
            } else {
              buffer.write(val);
            }
          } else {
            buffer.write(entry.value);
            bool nextIsVowel = false;
            int nextIdx = idx + entry.key.length;
            if (nextIdx < result.length) {
              final nextChar = result[nextIdx];
              if ('aeiou'.contains(nextChar)) {
                nextIsVowel = true;
              }
            }
            if (!nextIsVowel && nextIdx < result.length) {
              buffer.write('्');
            }
          }
          idx += entry.key.length;
          matched = true;
          break;
        }
      }
      if (!matched) {
        buffer.write(result[idx]);
        idx++;
      }
    }
    
    return buffer.toString();
  }

  /// Standardizes any input script into a normalized English phonetic key.
  static String normalize(String text) {
    if (text.isEmpty) return '';
    String normalized = text;
    if (isDevanagari(text)) {
      normalized = devanagariToIast(text);
    }
    normalized = normalized.toLowerCase();
    normalized = iastToEnglish(normalized);

    // Phonetic standardizations
    normalized = normalized.replaceAll('w', 'v');
    normalized = normalized.replaceAll('ś', 's');
    normalized = normalized.replaceAll('ṣ', 's');
    normalized = normalized.replaceAll('sh', 's');
    normalized = normalized.replaceAll('ee', 'i');
    normalized = normalized.replaceAll('oo', 'u');
    normalized = normalized.replaceAll('aa', 'a');
    
    // Deduplicate consecutive letters (e.g. tt -> t, dd -> d, hh -> h)
    final buffer = StringBuffer();
    for (int i = 0; i < normalized.length; i++) {
      if (i > 0 && normalized[i] == normalized[i - 1]) {
        continue;
      }
      buffer.write(normalized[i]);
    }
    return buffer.toString();
  }

  /// Verifies if a target string contains the query string, normalized to handle script variations.
  static bool matches(String target, String query) {
    final normTarget = normalize(target);
    final normQuery = normalize(query);
    if (normTarget.isEmpty || normQuery.isEmpty) return false;
    return normTarget.contains(normQuery);
  }

  /// Expands a single query string into candidate terms across Devanagari, IAST, and simple English.
  static List<String> expandQuery(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final list = <String>{};
    list.add(trimmed); // Original query

    if (isDevanagari(trimmed)) {
      final iast = devanagariToIast(trimmed);
      list.add(iast);
      list.add(iastToEnglish(iast));
    } else {
      list.add(iastToEnglish(trimmed));
      list.add(englishToDevanagari(trimmed));
      list.add(normalize(trimmed));
    }

    return list.toList();
  }
}
