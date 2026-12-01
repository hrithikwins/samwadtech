#!/usr/bin/env python3
"""
Regex-based bilingualization: finds Text('...') / const Text('...') patterns
with known English strings and replaces them with BilingualText(hindi:..., english:...)
"""

import os, re, glob

BASE = '/Users/hrithikwins/all-projects/india/mumbai/dharmakendra/mobileapp/dharma_kendra'
VIEWS = os.path.join(BASE, 'lib/app/modules/learning/views')

# English → (Hindi, EnglishDisplay)
# EnglishDisplay can be '' to only show Hindi
HINDI = {
    'No scriptures found': ('कोई शास्त्र नहीं मिला', 'No scriptures found'),
    'Try a different category': ('दूसरी श्रेणी देखें', 'Try a different category'),
    'No chapters found': ('कोई अध्याय नहीं मिला', 'No chapters found'),
    'Search chapters...': ('अध्याय खोजें...', 'Search chapters...'),
    'No verses found': ('कोई श्लोक नहीं मिला', 'No verses found'),
    'No schools found': ('कोई विद्यालय नहीं मिला', 'No schools found'),
    'School not found': ('विद्यालय नहीं मिला', 'School not found'),
    'No videos available': ('कोई वीडियो उपलब्ध नहीं', 'No videos available'),
    'Check back later for new tutorials': ('नए ट्यूटोरियल के लिए बाद में देखें', ''),
    'Could not load video': ('वीडियो लोड नहीं हो सका', 'Could not load video'),
    'Course not found': ('पाठ्यक्रम नहीं मिला', 'Course not found'),
    'Word not found': ('शब्द नहीं मिला', 'Word not found'),
    'No description available': ('कोई विवरण उपलब्ध नहीं', 'No description available'),
    'No exercises available': ('कोई अभ्यास उपलब्ध नहीं', 'No exercises available'),
    'No results available': ('कोई परिणाम उपलब्ध नहीं', 'No results available'),
    'No questions': ('कोई प्रश्न नहीं', 'No questions'),
    'Search for Sanskrit words': ('संस्कृत शब्द खोजें', 'Search for Sanskrit words'),
    'No results found': ('कोई परिणाम नहीं मिला', 'No results found'),
    'Type at least 2 characters to search': ('खोजने के लिए कम से कम 2 अक्षर टाइप करें', ''),
    'Core texts coming soon': ('मुख्य ग्रंथ जल्द आ रहे हैं', 'Core texts coming soon'),

    # Labels
    'Scriptures': ('शास्त्र', 'Scriptures'),
    'Sanskrit': ('संस्कृत', 'Sanskrit'),
    'Stotrams': ('स्तोत्र', 'Stotrams'),
    'Quizzes': ('प्रश्नोत्तरी', 'Quizzes'),
    'Flashcards': ('फ्लैशकार्ड', 'Flashcards'),
    'Videos': ('वीडियो', 'Videos'),
    'See All': ('सभी देखें', 'See All'),
    'Lessons': ('पाठ', 'Lessons'),
    'Programs': ('कार्यक्रम', 'Programs'),
    'Courses': ('पाठ्यक्रम', 'Courses'),
    'Course': ('पाठ्यक्रम', 'Course'),
    'School': ('विद्यालय', 'School'),
    'Video': ('वीडियो', 'Video'),
    'Results': ('परिणाम', 'Results'),
    'Quiz Results': ('प्रश्नोत्तरी परिणाम', 'Quiz Results'),
    'Transcript': ('प्रतिलेख', 'Transcript'),
    'Glossary': ('शब्दकोश', 'Glossary'),
    'Stotram': ('स्तोत्र', 'Stotram'),
    'Exercise': ('अभ्यास', 'Exercise'),
    'Quiz': ('प्रश्नोत्तरी', 'Quiz'),
    'Done': ('पूर्ण', 'Done'),
    'Submit': ('जमा करें', 'Submit'),

    'COURSES': ('पाठ्यक्रम', 'COURSES'),
    'LESSONS': ('पाठ', 'LESSONS'),
    'Your Progress': ('आपकी प्रगति', 'Your Progress'),
    'Keep up the streak!': ('लगातार बने रहें!', 'Keep up the streak!'),
    '350 XP earned this week': ('इस सप्ताह 350 XP अर्जित', '350 XP earned this week'),
    'Score': ('अंक', 'Score'),
    'Time': ('समय', 'Time'),
    'Explanation': ('व्याख्या', 'Explanation'),
    'Answer Review': ('उत्तर समीक्षा', 'Answer Review'),

    'Recent Searches': ('हाल की खोजें', 'Recent Searches'),
    'Key Tenets': ('मुख्य सिद्धांत', 'Key Tenets'),
    'Description': ('विवरण', 'Description'),
    'Core Texts': ('मुख्य ग्रंथ', 'Core Texts'),
    'Teacher & Lineage': ('शिक्षक और परंपरा', 'Teacher & Lineage'),
    'Curriculum': ('पाठ्यक्रम', 'Curriculum'),
    'Study Circle': ('अध्ययन मंडल', 'Study Circle'),
    'ENROLL IN PROGRAM': ('कार्यक्रम में नामांकन', 'ENROLL IN PROGRAM'),
    'Course Details': ('पाठ्यक्रम विवरण', 'Course Details'),
    'Secondary Meanings': ('द्वितीयक अर्थ', 'Secondary Meanings'),
    'Grammar': ('व्याकरण', 'Grammar'),
    'Usage Examples': ('उपयोग उदाहरण', 'Usage Examples'),

    'Lesson Complete!': ('पाठ पूर्ण!', 'Lesson Complete!'),
    'Session Complete!': ('सत्र पूर्ण!', 'Session Complete!'),
    'Complete!': ('पूर्ण!', 'Complete!'),
    'Complete Lesson': ('पाठ पूर्ण करें', 'Complete Lesson'),
    'Mark Complete': ('पूर्ण चिह्नित करें', 'Mark Complete'),
    'Completed': ('पूर्ण', 'Completed'),
    'Back to Lessons': ('पाठों पर वापस', 'Back to Lessons'),
    'Back to Quizzes': ('प्रश्नोत्तरी पर वापस', 'Back to Quizzes'),
    'Try Again': ('पुनः प्रयास करें', 'Try Again'),
    'Finish Quiz': ('प्रश्नोत्तरी समाप्त करें', 'Finish Quiz'),
    'Next Question': ('अगला प्रश्न', 'Next Question'),

    'Correct!': ('सही!', 'Correct!'),
    'Correct': ('सही', 'Correct'),
    'Incorrect': ('गलत', 'Incorrect'),
    'Wrong': ('गलत', 'Wrong'),
    'Total': ('कुल', 'Total'),
    'All': ('सभी', 'All'),

    'Cards Reviewed': ('समीक्षित कार्ड', 'Cards Reviewed'),
    'Correct (3-4)': ('सही (3-4)', 'Correct (3-4)'),
    'Needs Review': ('पुनरावलोकन आवश्यक', 'Needs Review'),
    'All reviewed': ('सभी समीक्षित', 'All reviewed'),
    'Tap the card to reveal': ('दिखाने के लिए कार्ड दबाएँ', 'Tap the card to reveal'),
    'Gita Verse': ('गीता श्लोक', 'Gita Verse'),

    'WORD BY WORD': ('शब्दार्थ', 'WORD BY WORD'),
    'Show Translation': ('अनुवाद दिखाएँ', 'Show Translation'),
    'Show Word-by-Word': ('शब्दार्थ दिखाएँ', 'Show Word-by-Word'),
    'Hide Meaning': ('अर्थ छुपाएँ', 'Hide Meaning'),
    'Show Meaning': ('अर्थ दिखाएँ', 'Show Meaning'),

    'Search words...': ('शब्द खोजें...', 'Search words...'),
    'Search Sanskrit words...': ('संस्कृत शब्द खोजें...', 'Search Sanskrit words...'),
    'Type your answer...': ('अपना उत्तर लिखें...', 'Type your answer...'),
    'Clear': ('साफ़ करें', 'Clear'),

    # Stat labels (used in _statItem/_statRow helper functions)
    # These won't be caught by Text() pattern, handled separately
}

def replace_in_file(filepath):
    with open(filepath, 'r') as f:
        content = f.read()
    
    original = content
    changes = []

    for eng, (hin, eng_disp) in sorted(HINDI.items(), key=lambda x: -len(x[0])):
        if eng not in content:
            continue
        
        eng_re = re.escape(eng)
        replacement = f"hindi: '{hin}', english: '{eng_disp}'"
        
        # Pattern 1: const Text('string', ...) or const Text("string", ...)
        # Match: optional const + Text( + quote + eng + quote + optional trailing comma/params + )
        patterns = [
            # With style or other params
            rf"(const\s+)?Text\('{eng_re}',\s*((?:style|textAlign|maxLines|overflow|key|child)\s*:.*?)\)",
            rf'(const\s+)?Text\("{eng_re}",\s*((?:style|textAlign|maxLines|overflow|key|child)\s*:.*?)\)',
            # Standalone with no trailing params
            rf"(const\s+)?Text\('{eng_re}'\)",
            rf'(const\s+)?Text\("{eng_re}"\)',
        ]
        
        for pat in patterns:
            def make_repl(m, hin=hin, eng_disp=eng_disp):
                is_const = m.group(1) is not None and 'const' in m.group(1)
                cprefix = 'const ' if is_const else ''
                # If there are trailing params (group 2)
                if m.lastindex is not None and m.lastindex >= 2 and m.group(2) is not None:
                    trailing = ', ' + m.group(2).strip()
                else:
                    trailing = ''
                return f"{cprefix}BilingualText(hindi: '{hin}', english: '{eng_disp}'{trailing})"
            
            new_content, count = re.subn(pat, make_repl, content)
            if count > 0:
                content = new_content
                changes.append(eng)
                break  # Don't try other patterns for this string
    
    # ── Special handling for _statItem calls ──
    # _statItem('${value}', 'Label', ...)
    stat_labels = {
        'Correct': 'सही',
        'Total': 'कुल',
        'Wrong': 'गलत',
        'Time': 'समय',
    }
    for eng_label, hin_label in stat_labels.items():
        pat = rf"_statItem\([^,]+,\s*'({eng_label})'"
        def make_stat_repl(m, hin=hin_label, eng=eng_label):
            return m.group(0).replace(f"'{eng}'", f"BilingualText(hindi: '{hin}', english: '{eng}')")
        new_content, count = re.subn(pat, make_stat_repl, content)
        if count > 0:
            content = new_content
    
    # ── Special: _statRow calls ──
    stat_row_labels = {
        'Cards Reviewed': ('समीक्षित कार्ड', 'Cards Reviewed'),
        'Correct (3-4)': ('सही (3-4)', 'Correct (3-4)'),
        'Needs Review': ('पुनरावलोकन आवश्यक', 'Needs Review'),
    }
    for eng_label, (hin_label, eng_disp) in stat_row_labels.items():
        pat = rf"_statRow\('{re.escape(eng_label)}'"
        def make_row_repl(m, hin=hin_label, eng=eng_disp):
            return m.group(0).replace(f"'{eng_label}'", f"BilingualText(hindi: '{hin}', english: '{eng}')")
        new_content, count = re.subn(pat, make_row_repl, content)
        if count > 0:
            content = new_content
    
    # ── Special: hintText ──
    hint_labels = {
        'Search chapters...': 'अध्याय खोजें... / Search chapters...',
        'Search words...': 'शब्द खोजें... / Search words...',
        'Search Sanskrit words...': 'संस्कृत शब्द खोजें... / Search Sanskrit words...',
        'Type your answer...': 'अपना उत्तर लिखें... / Type your answer...',
    }
    for eng_hint, hin_hint in hint_labels.items():
        pat = rf"hintText:\s*'{re.escape(eng_hint)}'"
        content = re.sub(pat, f"hintText: '{hin_hint}'", content)
    
    # ── Special: _ratingButton labels ──
    rating_labels = {
        'Again': 'फिर से / Again',
        'Hard': 'कठिन / Hard',
        'Good': 'अच्छा / Good',
        'Easy': 'सरल / Easy',
    }
    for eng_rating, hin_rating in rating_labels.items():
        pat = rf"_ratingButton\('{re.escape(eng_rating)}'"
        content = re.sub(pat, f"_ratingButton('{hin_rating}'", content)
    
    # ── Special: PASSED/FAILED ──
    content = content.replace(
        "passed ? 'PASSED' : 'FAILED'",
        "passed ? 'उत्तीर्ण / PASSED' : 'अनुत्तीर्ण / FAILED'"
    )
    
    # ── Special: (no answer) ──
    content = content.replace(
        "'(no answer)'",
        "'कोई उत्तर नहीं / no answer'"
    )
    
    # ── Special: ternary strings in quiz_attempt_view ──
    content = content.replace(
        "child: Text(controller.isLast ? 'Finish Quiz' : 'Next Question',",
        "child: BilingualText(hindi: controller.isLast ? 'प्रश्नोत्तरी समाप्त करें' : 'अगला प्रश्न', english: controller.isLast ? 'Finish Quiz' : 'Next Question',"
    )
    
    content = content.replace(
        "child: Obx(() => Text(controller.isComplete ? 'Complete!' : controller.deck.title))",
        "child: Obx(() => controller.isComplete ? const BilingualText(hindi: 'पूर्ण!', english: 'Complete!') : Text(controller.deck.title))"
    )
    
    content = content.replace(
        "Row(\n                    children: [\n                      if (w.meaningHindi != null) Text(w.meaningHindi),\n                      if (w.meaningEnglish != null) Text(w.meaningEnglish),\n                    ],",
        "Row(\n                    children: [\n                      if (w.meaningHindi != null) Text(w.meaningHindi),\n                      if (w.meaningEnglish != null) BilingualText(hindi: w.meaningEnglish ?? '', english: w.meaningEnglish ?? ''),\n                    ],"
    )
    
    if content != original:
        # Add import if needed
        if 'BilingualText' in content and "bilingual_text.dart" not in content:
            content = content.replace(
                "import '../../../core/widgets/skeleton_widgets.dart';",
                "import '../../../core/widgets/skeleton_widgets.dart';\nimport '../../../core/widgets/bilingual_text.dart';"
            )
        
        with open(filepath, 'w') as f:
            f.write(content)
        name = os.path.basename(filepath)
        print(f"  ✓ {name}: {len(changes)} changes")
        for c in changes:
            print(f"    → {c}")
        return True
    
    return False

def main():
    files = sorted(glob.glob(os.path.join(VIEWS, '*.dart')))
    print(f"Processing {len(files)} view files...\n")
    
    count = 0
    for f in files:
        if replace_in_file(f):
            count += 1
    
    print(f"\n{count}/{len(files)} files updated")

if __name__ == '__main__':
    main()
