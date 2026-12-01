#!/usr/bin/env python3
"""
Batch replace hardcoded English UI strings with Hindi/English bilingual versions.
Processes all view files in the learning module.
"""

import os, re, glob

BASE = '/Users/hrithikwins/all-projects/india/mumbai/dharmakendra/mobileapp/dharma_kendra'

HINDI_MAP = {
    # ── App / Navigation ──
    "Digital Gurukul": ("डिजिटल गुरुकुल", "Digital Gurukul"),
    "Learning": ("सीखना", "Learning"),
    "Learn": ("सीखें", "Learn"),
    "Study": ("अध्ययन", "Study"),
    "Explore": ("अन्वेषण", "Explore"),
    "Back": ("वापस", "Back"),
    "Done": ("पूर्ण", "Done"),
    "Next": ("अगला", "Next"),
    "Previous": ("पिछला", "Previous"),
    "Continue": ("जारी रखें", "Continue"),
    "Start": ("आरंभ करें", "Start"),
    "Finish": ("समाप्त", "Finish"),
    "Submit": ("जमा करें", "Submit"),
    "Search": ("खोजें", "Search"),
    "Cancel": ("रद्द करें", "Cancel"),
    "Save": ("सहेजें", "Save"),
    "See All": ("सभी देखें", "See All"),
    "All": ("सभी", "All"),
    "Show All": ("सभी दिखाएँ", "Show All"),
    "Show Translation": ("अनुवाद दिखाएँ", "Show Translation"),
    "Hide Translation": ("अनुवाद छुपाएँ", "Hide Translation"),
    "Show Word-by-Word": ("शब्दार्थ दिखाएँ", "Show Word-by-Word"),
    "Hide Word-by-Word": ("शब्दार्थ छुपाएँ", "Hide Word-by-Word"),
    "Show Meaning": ("अर्थ दिखाएँ", "Show Meaning"),
    "Hide Meaning": ("अर्थ छुपाएँ", "Hide Meaning"),

    # ── Hub Dashboard ──
    "CONTINUE LEARNING": ("सीखना जारी रखें", "Continue Learning"),
    "Continue Learning": ("सीखना जारी रखें", "Continue Learning"),
    "EXPLORE": ("अन्वेषण", "Explore"),
    "PHILOSOPHICAL SCHOOLS": ("दार्शनिक विद्यालय", "Philosophical Schools"),
    "SANSKRIT GLOSSARY": ("संस्कृत शब्दकोश", "Sanskrit Glossary"),
    "RECENT ACTIVITY": ("हाल की गतिविधि", "Recent Activity"),
    "Search words...": ("शब्द खोजें...", "Search words..."),
    "Gurukul Awaiting": ("गुरुकुल प्रतीक्षा में", "Gurukul Awaiting"),
    "Discover authentic temples and teachers to begin your learning journey.": ("अपनी सीखने की यात्रा शुरू करने के लिए प्रामाणिक मंदिरों और शिक्षकों की खोज करें।", ""),
    "DISCOVER NOW": ("अभी खोजें", "Discover Now"),
    "Check In": ("उपस्थिति दर्ज करें", "Check In"),
    "Lessons": ("पाठ", "Lessons"),
    "Programs": ("कार्यक्रम", "Programs"),

    # ── Scriptures ──
    "Scriptures": ("शास्त्र", "Scriptures"),
    "Scripture": ("शास्त्र", "Scripture"),
    "Search within": ("में खोजें", "Search within"),
    "Chapter": ("अध्याय", "Chapter"),
    "Chapters": ("अध्याय", "Chapters"),
    "Verses": ("श्लोक", "Verses"),
    "Verse": ("श्लोक", "Verse"),
    "Veda": ("वेद", "Veda"),
    "Upanishad": ("उपनिषद", "Upanishad"),
    "Purana": ("पुराण", "Purana"),
    "Smriti": ("स्मृति", "Smriti"),
    "Itihasa": ("इतिहास", "Itihasa"),
    "Agama": ("आगम", "Agama"),
    "Darshana Sutra": ("दर्शन सूत्र", "Darshana Sutra"),
    "Stotra": ("स्तोत्र", "Stotra"),

    # ── Verse Reader ──
    "Translation": ("अनुवाद", "Translation"),
    "Word by Word": ("शब्दार्थ", "Word by Word"),
    "Notes": ("टिप्पणी", "Notes"),
    "Audio": ("ऑडियो", "Audio"),
    "Play": ("चलाएँ", "Play"),
    "Pause": ("रोकें", "Pause"),

    # ── Sanskrit ──
    "Sanskrit": ("संस्कृत", "Sanskrit"),
    "Sanskrit Learning": ("संस्कृत सीखना", "Sanskrit Learning"),
    "Devanagari Script": ("देवनागरी लिपि", "Devanagari Script"),
    "Sanskrit Fundamentals": ("संस्कृत मूलभूत", "Sanskrit Fundamentals"),
    "Beginner": ("प्रारंभिक", "Beginner"),
    "Intermediate": ("मध्यवर्ती", "Intermediate"),
    "Advanced": ("उन्नत", "Advanced"),
    "Mastery": ("निपुणता", "Mastery"),
    "Your Progress": ("आपकी प्रगति", "Your Progress"),
    "XP Today": ("आज का XP", "XP Today"),
    "Total": ("कुल", "Total"),
    "Your Streak": ("आपकी लगातार उपस्थिति", "Your Streak"),
    "Exercise": ("अभ्यास", "Exercise"),
    "Exercises": ("अभ्यास", "Exercises"),

    # ── Stotrams ──
    "Stotrams": ("स्तोत्र", "Stotrams"),
    "Stotram": ("स्तोत्र", "Stotram"),
    "Chant": ("जप", "Chant"),
    "Chanting": ("जप", "Chanting"),
    "Meaning": ("अर्थ", "Meaning"),

    # ── Quizzes ──
    "Quizzes": ("प्रश्नोत्तरी", "Quizzes"),
    "Quiz": ("प्रश्नोत्तरी", "Quiz"),
    "Score": ("अंक", "Score"),
    "Time": ("समय", "Time"),
    "Try Again": ("पुनः प्रयास करें", "Try Again"),
    "Back to Quizzes": ("प्रश्नोत्तरी पर वापस", "Back to Quizzes"),
    "Passed": ("उत्तीर्ण", "Passed"),
    "Failed": ("अनुत्तीर्ण", "Failed"),
    "Outstanding!": ("उत्कृष्ट!", "Outstanding!"),
    "Great Job!": ("बहुत अच्छा!", "Great Job!"),
    "Good Effort": ("अच्छा प्रयास", "Good Effort"),
    "Keep Practicing": ("अभ्यास जारी रखें", "Keep Practicing"),
    "Correct": ("सही", "Correct"),
    "Incorrect": ("गलत", "Incorrect"),

    # ── Flashcards ──
    "Flashcards": ("फ्लैशकार्ड", "Flashcards"),
    "Flashcard Decks": ("फ्लैशकार्ड डेक", "Flashcard Decks"),
    "Deck": ("डेक", "Deck"),
    "Review": ("पुनरावलोकन", "Review"),
    "Session Complete!": ("सत्र पूर्ण!", "Session Complete!"),
    "Cards Reviewed": ("समीक्षित कार्ड", "Cards Reviewed"),
    "Needs Review": ("पुनरावलोकन आवश्यक", "Needs Review"),
    "Tap to reveal": ("दिखाने के लिए दबाएँ", "Tap to reveal"),
    "Again": ("फिर से", "Again"),
    "Hard": ("कठिन", "Hard"),
    "Good": ("अच्छा", "Good"),
    "Easy": ("सरल", "Easy"),
    "No cards due": ("कोई कार्ड बकाया नहीं", "No cards due"),
    "Complete!": ("पूर्ण!", "Complete!"),

    # ── Videos ──
    "Video Tutorials": ("वीडियो ट्यूटोरियल", "Video Tutorials"),
    "Videos": ("वीडियो", "Videos"),
    "Video": ("वीडियो", "Video"),
    "Mark Complete": ("पूर्ण चिह्नित करें", "Mark Complete"),
    "Transcript": ("प्रतिलेख", "Transcript"),
    "Instructor": ("शिक्षक", "Instructor"),
    "Duration": ("अवधि", "Duration"),
    "Language": ("भाषा", "Language"),

    # ── Glossary ──
    "Glossary": ("शब्दकोश", "Glossary"),
    "Sanskrit Glossary": ("संस्कृत शब्दकोश", "Sanskrit Glossary"),
    "Recent searches": ("हाल की खोजें", "Recent searches"),
    "Type at least 2 characters to search": ("खोजने के लिए कम से कम 2 अक्षर टाइप करें", ""),
    "Part of Speech": ("शब्दभेद", "Part of Speech"),
    "Root": ("धातु", "Root"),
    "Gender": ("लिंग", "Gender"),
    "Synonyms": ("समानार्थी", "Synonyms"),
    "Antonyms": ("विलोम", "Antonyms"),
    "Usage Examples": ("उपयोग उदाहरण", "Usage Examples"),
    "Tags": ("टैग", "Tags"),
    "No results found": ("कोई परिणाम नहीं मिला", "No results found"),
    "Difficulty": ("कठिनाई स्तर", "Difficulty"),

    # ── Schools ──
    "Philosophical Schools": ("दार्शनिक विद्यालय", "Philosophical Schools"),
    "Darshana": ("दर्शन", "Darshana"),
    "Sampradaya": ("संप्रदाय", "Sampradaya"),
    "Founder": ("संस्थापक", "Founder"),
    "Description": ("विवरण", "Description"),
    "Key Tenets": ("मुख्य सिद्धांत", "Key Tenets"),
    "Core Texts": ("मुख्य ग्रंथ", "Core Texts"),

    # ── Course Detail ──
    "Course Details": ("पाठ्यक्रम विवरण", "Course Details"),
    "Teacher & Lineage": ("शिक्षक और परंपरा", "Teacher & Lineage"),
    "Curriculum": ("पाठ्यक्रम", "Curriculum"),
    "Study Circle": ("अध्ययन मंडल", "Study Circle"),
    "Join the Study Circle": ("अध्ययन मंडल से जुड़ें", "Join the Study Circle"),
    "Learn together with peers and mentors.": ("साथियों और गुरुओं के साथ मिलकर सीखें।", ""),
    "ENROLL IN PROGRAM": ("कार्यक्रम में नामांकन करें", "Enroll in Program"),

    # ── Misc UI ──
    "Not found": ("नहीं मिला", "Not found"),
    "Loading": ("लोड हो रहा है", "Loading"),
    "Error": ("त्रुटि", "Error"),
    "Failed to load": ("लोड करने में विफल", "Failed to load"),
    "Retry": ("पुनः प्रयास", "Retry"),
    "Refresh": ("ताज़ा करें", "Refresh"),
    "Close": ("बंद करें", "Close"),
    "Settings": ("सेटिंग्स", "Settings"),
    "Profile": ("प्रोफ़ाइल", "Profile"),
    "Progress": ("प्रगति", "Progress"),
    "Completed": ("पूर्ण", "Completed"),
    "In Progress": ("प्रगति पर", "In Progress"),
    "Not Started": ("आरंभ नहीं", "Not Started"),

    # ── Verse Reader extras ──
    "All Verses": ("सभी श्लोक", "All Verses"),
}

def bilingual(hindi, english):
    """Return the bilingual text snippet."""
    if not english:
        return f"'{hindi}'"
    if hindi == english:
        return f"bilingual('{hindi}', '')"
    return f"bilingual('{hindi}', '{english}')"

def replace_strings_in_file(filepath, dry_run=False):
    """Replace hardcoded English strings in a dart file with bilingual() calls."""
    with open(filepath, 'r') as f:
        content = f.read()
    
    original = content
    changes = []
    
    # Sort by length descending to match longer strings first
    for eng, (hin, eng_display) in sorted(HINDI_MAP.items(), key=lambda x: -len(x[0])):
        if eng not in content:
            continue
        
        # Pattern 1: Text('english') - but only standalone strings, not in expressions
        # Text widget
        for pattern in [
            f"Text('{eng}')",
            f'Text("{eng}")',
            f"const Text('{eng}')",
            f'const Text("{eng}")',
        ]:
            replacement = f"const BilingualText(hindi: '{hin}', english: '{eng_display}')"
            if pattern in content:
                content = content.replace(pattern, replacement)
                changes.append((eng, hin))
        
        # AppBar title
        for pattern in [
            f"title: const Text('{eng}')",
            f'title: const Text("{eng}")',
            f"title: Text('{eng}')",
            f'title: Text("{eng}")',
        ]:
            replacement = f"title: const BilingualText(hindi: '{hin}', english: '{eng_display}')"
            if pattern in content:
                content = content.replace(pattern, replacement)
                if (eng, hin) not in changes:
                    changes.append((eng, hin))
        
        # Section headers with goldLabelStyle
        for pattern in [
            f"Text('{eng.upper()}', style: AppTheme.goldLabelStyle",
            f'Text("{eng.upper()}", style: AppTheme.goldLabelStyle',
        ]:
            replacement = f"BilingualText(hindi: '{hin}', english: '{eng_display}', style: AppTheme.goldLabelStyle"
            if pattern in content:
                content = content.replace(pattern, replacement)
                if (eng, hin) not in changes:
                    changes.append((eng, hin))
        
        # Button labels
        for pattern in [
            f"const Text('{eng}')",
            f'const Text("{eng}")',
        ]:
            # Avoid double-replacing from Text() replacements above
            pass  # Already handled
    
    if content != original:
        if dry_run:
            print(f"  WOULD CHANGE: {filepath}")
            for eng, hin in changes:
                print(f"    '{eng}' → '{hin}'")
        else:
            with open(filepath, 'w') as f:
                f.write(content)
            print(f"  UPDATED: {filepath} ({len(changes)} changes)")
        return True
    return False

def main():
    views_dir = os.path.join(BASE, 'lib/app/modules/learning/views')
    dart_files = sorted(glob.glob(os.path.join(views_dir, '*.dart')))
    
    print(f"Found {len(dart_files)} view files\n")
    
    total_changed = 0
    for f in dart_files:
        if replace_strings_in_file(f):
            total_changed += 1
    
    print(f"\n{total_changed}/{len(dart_files)} files updated")

if __name__ == '__main__':
    main()
