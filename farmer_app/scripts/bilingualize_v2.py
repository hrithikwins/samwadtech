#!/usr/bin/env python3
"""
Comprehensive bilingualization script for all learning view files.
Replaces hardcoded English UI strings with BilingualText(hindi:..., english:...).
"""

import os, re, glob

BASE = '/Users/hrithikwins/all-projects/india/mumbai/dharmakendra/mobileapp/dharma_kendra'

# Hindi translations for ALL remaining English strings
HINDI = {
    # Static strings (used in Text, labels, etc.)
    'No scriptures found': ('कोई शास्त्र नहीं मिला', 'No scriptures found'),
    'Try a different category': ('दूसरी श्रेणी देखें', 'Try a different category'),
    'Search chapters...': ('अध्याय खोजें...', 'Search chapters...'),
    'No chapters found': ('कोई अध्याय नहीं मिला', 'No chapters found'),
    'No verses found': ('कोई श्लोक नहीं मिला', 'No verses found'),
    'Verse': ('श्लोक', 'Verse'),
    'WORD BY WORD': ('शब्दार्थ', 'WORD BY WORD'),
    'Show Translation': ('अनुवाद दिखाएँ', 'Show Translation'),
    'Show Word-by-Word': ('शब्दार्थ दिखाएँ', 'Show Word-by-Word'),
    'Search words...': ('शब्द खोजें...', 'Search words...'),
    'Search Sanskrit words...': ('संस्कृत शब्द खोजें...', 'Search Sanskrit words...'),
    'Glossary': ('शब्दकोश', 'Glossary'),
    'Word not found': ('शब्द नहीं मिला', 'Word not found'),
    'Recent Searches': ('हाल की खोजें', 'Recent Searches'),
    'Clear': ('साफ़ करें', 'Clear'),
    'No results found': ('कोई परिणाम नहीं मिला', 'No results found'),
    'Search for Sanskrit words': ('संस्कृत शब्द खोजें', 'Search for Sanskrit words'),
    'Type at least 2 characters to search': ('खोजने के लिए कम से कम 2 अक्षर टाइप करें', ''),
    'Pronounced:': ('उच्चारण:', 'Pronounced:'),
    'Secondary Meanings': ('द्वितीयक अर्थ', 'Secondary Meanings'),
    'Grammar': ('व्याकरण', 'Grammar'),
    'Root': ('धातु', 'Root'),
    'Part of Speech': ('शब्दभेद', 'Part of Speech'),
    'Gender': ('लिंग', 'Gender'),
    'Usage Examples': ('उपयोग उदाहरण', 'Usage Examples'),
    'All': ('सभी', 'All'),
    'Darshana': ('दर्शन', 'Darshana'),
    'Sampradaya': ('संप्रदाय', 'Sampradaya'),
    'Founder:': ('संस्थापक:', 'Founder:'),
    'Key Tenets': ('मुख्य सिद्धांत', 'Key Tenets'),
    'No schools found': ('कोई विद्यालय नहीं मिला', 'No schools found'),
    'School': ('विद्यालय', 'School'),
    'School not found': ('विद्यालय नहीं मिला', 'School not found'),
    'Description': ('विवरण', 'Description'),
    'Core Texts': ('मुख्य ग्रंथ', 'Core Texts'),
    'Core texts coming soon': ('मुख्य ग्रंथ जल्द आ रहे हैं', 'Core texts coming soon'),
    'Teacher & Lineage': ('शिक्षक और परंपरा', 'Teacher & Lineage'),
    'Curriculum': ('पाठ्यक्रम', 'Curriculum'),
    'Study Circle': ('अध्ययन मंडल', 'Study Circle'),
    'ENROLL IN PROGRAM': ('कार्यक्रम में नामांकन', 'ENROLL IN PROGRAM'),
    'Not found': ('नहीं मिला', 'Not found'),
    'No videos available': ('कोई वीडियो उपलब्ध नहीं', 'No videos available'),
    'Check back later for new tutorials': ('नए ट्यूटोरियल के लिए बाद में देखें', ''),
    'Video': ('वीडियो', 'Video'),
    'Could not load video': ('वीडियो लोड नहीं हो सका', 'Could not load video'),
    'Mark Complete': ('पूर्ण चिह्नित करें', 'Mark Complete'),
    'Completed': ('पूर्ण', 'Completed'),
    'Transcript': ('प्रतिलेख', 'Transcript'),
    'Chapters': ('अध्याय', 'Chapters'),
    'No questions': ('कोई प्रश्न नहीं', 'No questions'),
    'Explanation': ('व्याख्या', 'Explanation'),
    'Type your answer...': ('अपना उत्तर लिखें...', 'Type your answer...'),
    'Correct!': ('सही!', 'Correct!'),
    'Incorrect. Correct answer:': ('गलत। सही उत्तर:', 'Incorrect. Correct answer:'),
    'Submit': ('जमा करें', 'Submit'),
    'Finish Quiz': ('प्रश्नोत्तरी समाप्त करें', 'Finish Quiz'),
    'Next Question': ('अगला प्रश्न', 'Next Question'),
    'Results': ('परिणाम', 'Results'),
    'No results available': ('कोई परिणाम उपलब्ध नहीं', 'No results available'),
    'Quiz Results': ('प्रश्नोत्तरी परिणाम', 'Quiz Results'),
    'Score': ('अंक', 'Score'),
    'PASSED': ('उत्तीर्ण', 'PASSED'),
    'FAILED': ('अनुत्तीर्ण', 'FAILED'),
    'Correct': ('सही', 'Correct'),
    'Total': ('कुल', 'Total'),
    'Wrong': ('गलत', 'Wrong'),
    'Time': ('समय', 'Time'),
    'Answer Review': ('उत्तर समीक्षा', 'Answer Review'),
    'Try Again': ('पुनः प्रयास करें', 'Try Again'),
    'Back to Quizzes': ('प्रश्नोत्तरी पर वापस', 'Back to Quizzes'),
    'Complete!': ('पूर्ण!', 'Complete!'),
    'Tap the card to reveal': ('दिखाने के लिए कार्ड दबाएँ', 'Tap the card to reveal'),
    'Again': ('फिर से', 'Again'),
    'Hard': ('कठिन', 'Hard'),
    'Good': ('अच्छा', 'Good'),
    'Easy': ('सरल', 'Easy'),
    'Gita Verse': ('गीता श्लोक', 'Gita Verse'),
    'Session Complete!': ('सत्र पूर्ण!', 'Session Complete!'),
    'Cards Reviewed': ('समीक्षित कार्ड', 'Cards Reviewed'),
    'Correct (3-4)': ('सही (3-4)', 'Correct (3-4)'),
    'Needs Review': ('पुनरावलोकन आवश्यक', 'Needs Review'),
    'Done': ('पूर्ण', 'Done'),
    'Stotram': ('स्तोत्र', 'Stotram'),
    'Hide Meaning': ('अर्थ छुपाएँ', 'Hide Meaning'),
    'Show Meaning': ('अर्थ दिखाएँ', 'Show Meaning'),
    'COURSES': ('पाठ्यक्रम', 'COURSES'),
    'Your Progress': ('आपकी प्रगति', 'Your Progress'),
    'Keep up the streak!': ('लगातार बने रहें!', 'Keep up the streak!'),
    '350 XP earned this week': ('इस सप्ताह 350 XP अर्जित', '350 XP earned this week'),
    'Courses': ('पाठ्यक्रम', 'Courses'),
    'Lessons': ('पाठ', 'Lessons'),
    'Programs': ('कार्यक्रम', 'Programs'),
    'Course': ('पाठ्यक्रम', 'Course'),
    'Course not found': ('पाठ्यक्रम नहीं मिला', 'Course not found'),
    'LESSONS': ('पाठ', 'LESSONS'),
    'No description available': ('कोई विवरण उपलब्ध नहीं', 'No description available'),
    'Lesson': ('पाठ', 'Lesson'),
    'Theory': ('सिद्धांत', 'Theory'),
    'Practice': ('अभ्यास', 'Practice'),
    'Quiz': ('प्रश्नोत्तरी', 'Quiz'),
    'Exercise': ('अभ्यास', 'Exercise'),
    'No exercises available': ('कोई अभ्यास उपलब्ध नहीं', 'No exercises available'),
    'Incorrect': ('गलत', 'Incorrect'),
    'Correct answer:': ('सही उत्तर:', 'Correct answer:'),
    'Complete Lesson': ('पाठ पूर्ण करें', 'Complete Lesson'),
    'Lesson Complete!': ('पाठ पूर्ण!', 'Lesson Complete!'),
    'Score:': ('अंक:', 'Score:'),
    'Back to Lessons': ('पाठों पर वापस', 'Back to Lessons'),
    'Translate': ('अनुवाद', 'Translate'),
    'Multiple Choice': ('बहुविकल्पी', 'Multiple Choice'),
    'Fill Blank': ('रिक्त स्थान भरें', 'Fill Blank'),
    'Match': ('मिलान करें', 'Match'),
    'Reorder': ('पुनर्क्रमित करें', 'Reorder'),
    'Next →': ('अगला →', 'Next →'),
    'Continue →': ('जारी रखें →', 'Continue →'),
    'Start →': ('आरंभ करें →', 'Start →'),
    'See All': ('सभी देखें', 'See All'),
    'Scriptures': ('शास्त्र', 'Scriptures'),
    'Sanskrit': ('संस्कृत', 'Sanskrit'),
    'Stotrams': ('स्तोत्र', 'Stotrams'),
    'Quizzes': ('प्रश्नोत्तरी', 'Quizzes'),
    'Flashcards': ('फ्लैशकार्ड', 'Flashcards'),
    'Videos': ('वीडियो', 'Videos'),
    'All Verses': ('सभी श्लोक', 'All Verses'),
    'Day streak': ('दिनों की लगातार उपस्थिति', 'day streak'),
    'questions': ('प्रश्न', 'questions'),
    'min': ('मिनट', 'min'),
    'Best:': ('श्रेष्ठ:', 'Best:'),
    'Attempts:': ('प्रयास:', 'Attempts:'),
    'due': ('बकाया', 'due'),
    'All reviewed': ('सभी समीक्षित', 'All reviewed'),
    'mastered': ('निपुणता', 'mastered'),
    'cards': ('कार्ड', 'cards'),
    'verses': ('श्लोक', 'verses'),
    'verses': ('श्लोक', 'verses'),
    'ch.': ('अ.','ch.'),
    'v.': ('श्लोक','v.'),
    'exercises': ('अभ्यास', 'exercises'),
    'complete': ('पूर्ण', 'complete'),
    'Incorrect. Correct answer:': ('गलत। सही उत्तर:', 'Incorrect.'),
}

def fix_file(filepath):
    with open(filepath, 'r') as f:
        content = f.read()
    
    original = content
    changes = []
    
    # ── 1. Static Text('string') → BilingualText ──
    # Match: Text('...') or const Text('...')
    # But NOT when already inside BilingualText or bilingual()
    for eng, (hin, eng_disp) in sorted(HINDI.items(), key=lambda x: -len(x[0])):
        if eng not in content:
            continue
        
        # Escape regex special chars
        eng_re = re.escape(eng)
        
        # Pattern 1: const Text('string') with style
        for patt in [
            rf"const Text\('{eng_re}',\s*style:\s*AppTheme\.\w+Style",
            rf'const Text\("{eng_re}",\s*style:\s*AppTheme\.\w+Style',
            rf"Text\('{eng_re}',\s*style:\s*AppTheme\.\w+Style",
            rf'Text\("{eng_re}",\s*style:\s*AppTheme\.\w+Style',
        ]:
            def replacement_style(m):
                return m.group(0).replace(
                    m.group(1), 
                    f"BilingualText(hindi: '{hin}', english: '{eng_disp}', style: {m.group(2)}")
            content = re.sub(patt, replacement_style, content)
            changes.append((eng, hin))
        
        # Pattern 2: const Text('string') standalone
        for patt in [
            rf"const Text\('{eng_re}'\)",
            rf'const Text\("{eng_re}"\)',
        ]:
            def replacement_const(m):
                return m.group(0).replace("const Text", "const BilingualText").replace(
                    f"'{eng}'" if "'" in m.group(0) else f'"{eng}"',
                    f"hindi: '{hin}', english: '{eng_disp}'"
                )
            content = re.sub(patt, replacement_const, content)
            changes.append((eng, hin))
        
        # Pattern 3: Text('string') standalone (not const)
        for patt in [
            rf"Text\('{eng_re}'\)",
            rf'Text\("{eng_re}"\)',
        ]:
            def replacement_nonconst(m):
                return m.group(0).replace("Text(", "BilingualText(").replace(
                    f"'{eng}'" if "'" in m.group(0) else f'"{eng}"',
                    f"hindi: '{hin}', english: '{eng_disp}'"
                )
            content = re.sub(patt, replacement_nonconst, content)
            changes.append((eng, hin))
        
        # Pattern 4: 'string' as widget child
        for patt in [
            rf"child:\s*'(\w+)'\s*\)",
        ]:
            # Skip complex patterns
            pass
        
        # Pattern 5: Inline ternary like ? 'Finish Quiz' : 'Next Question'
        # These are harder - skip for now
    
    if content != original:
        with open(filepath, 'w') as f:
            f.write(content)
        print(f"  UPDATED: {filepath} ({len(changes)} changes)")
        for e, h in changes:
            print(f"    '{e}' → '{h}'")
        return True
    return False

def add_import_if_needed(filepath):
    with open(filepath, 'r') as f:
        content = f.read()
    
    if 'BilingualText' in content and "bilingual_text.dart" not in content:
        # Add import after the last existing import
        # Find the controllers import or the last import line
        lines = content.split('\n')
        insert_at = None
        for i, line in enumerate(lines):
            if line.startswith('import ') or line.startswith('import '):
                insert_at = i
        
        if insert_at is not None:
            import_line = "import '../../../core/widgets/bilingual_text.dart';"
            lines.insert(insert_at + 1, import_line)
            new_content = '\n'.join(lines)
            with open(filepath, 'w') as f:
                f.write(new_content)
            print(f"  Added import to: {filepath}")
            return True
    return False

def main():
    views_dir = os.path.join(BASE, 'lib/app/modules/learning/views')
    dart_files = sorted(glob.glob(os.path.join(views_dir, '*.dart')))
    
    print(f"Processing {len(dart_files)} view files...\n")
    
    for f in dart_files:
        add_import_if_needed(f)
    
    print()
    
    changed = 0
    for f in dart_files:
        if fix_file(f):
            changed += 1
    
    print(f"\n{changed}/{len(dart_files)} files updated")

if __name__ == '__main__':
    main()
