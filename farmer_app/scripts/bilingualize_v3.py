#!/usr/bin/env python3
"""
Direct-replacement bilingualization script.
For each view file, replace known hardcoded English UI strings with BilingualText.
"""

import os

BASE = '/Users/hrithikwins/all-projects/india/mumbai/dharmakendra/mobileapp/dharma_kendra'
VIEWS = os.path.join(BASE, 'lib/app/modules/learning/views')

def s(hindi, english=''):
    """Shortcut for the bilingual replacement string."""
    if not english:
        return f"BilingualText(hindi: '{hindi}', english: '')"
    return f"BilingualText(hindi: '{hindi}', english: '{english}')"

def sc(hindi, english=''):
    """Shortcut for const bilingual replacement."""
    if not english:
        return f"const BilingualText(hindi: '{hindi}', english: '')"
    return f"const BilingualText(hindi: '{hindi}', english: '{english}')"

# Each file: list of (old_string, new_string, is_const)
REPLACEMENTS = {
    'learning_hub_view.dart': [
        ("Text('${identity.streakDays} day streak', style: AppTheme.captionStyle)", s('${identity.streakDays} दिनों की लगातार उपस्थिति', '${identity.streakDays} day streak')),
        ("Text('Lessons', style: AppTheme.captionStyle)", s('पाठ', 'Lessons')),
        ("Text('Programs', style: AppTheme.captionStyle)", s('कार्यक्रम', 'Programs')),
        ("Text('Scriptures')", s('शास्त्र', 'Scriptures')),
        ("Text('Sanskrit')", s('संस्कृत', 'Sanskrit')),
        ("Text('Stotrams')", s('स्तोत्र', 'Stotrams')),
        ("Text('Quizzes')", s('प्रश्नोत्तरी', 'Quizzes')),
        ("Text('Flashcards')", s('फ्लैशकार्ड', 'Flashcards')),
        ("Text('Videos')", s('वीडियो', 'Videos')),
        ("TextButton(\n                onPressed: () => Get.toNamed('/learning/schools'),\n                child: Text('See All'),", 
         "TextButton(\n                onPressed: () => Get.toNamed('/learning/schools'),\n                child: " + s('सभी देखें', 'See All')),
        ("hintText: 'Search words...'", "hintText: 'शब्द खोजें... / Search words...'"),
    ],

    'verse_reader_view.dart': [
        ("Text('No verses found', style: AppTheme.bodyStyle.copyWith(color: AppColors.heritageBrownLight))", s('कोई श्लोक नहीं मिला', 'No verses found')),
        ("const Text('Verse ${v.verseNumber}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.governmentBlue))",
         "BilingualText(hindi: 'श्लोक ${v.verseNumber}', english: 'Verse ${v.verseNumber}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.governmentBlue))"),
        ("Text('WORD BY WORD', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.heritageBrownLight, letterSpacing: 1.5))",
         s('शब्दार्थ', 'WORD BY WORD')),
        ("'Show Translation'", "'अनुवाद दिखाएँ / Show Translation'"),
        ("'Show Word-by-Word'", "'शब्दार्थ दिखाएँ / Show Word-by-Word'"),
    ],

    'scripture_browser_view.dart': [
        ("Text('No scriptures found', style: AppTheme.bodyStyle.copyWith(color: AppColors.heritageBrownLight))", s('कोई शास्त्र नहीं मिला', 'No scriptures found')),
        ("Text('Try a different category', style: AppTheme.captionStyle)", s('दूसरी श्रेणी देखें', 'Try a different category')),
        ("text: 'All'", "text: 'सभी / All'"),
        ("text: 'Veda'", "text: 'वेद / Veda'"),
        ("text: 'Upanishad'", "text: 'उपनिषद / Upanishad'"),
        ("text: 'Purana'", "text: 'पुराण / Purana'"),
        ("text: 'Smriti'", "text: 'स्मृति / Smriti'"),
        ("text: 'Itihasa'", "text: 'इतिहास / Itihasa'"),
        ("text: 'Agama'", "text: 'आगम / Agama'"),
        ("text: 'Darshana Sutra'", "text: 'दर्शन सूत्र / Darshana Sutra'"),
        ("text: 'Stotra'", "text: 'स्तोत्र / Stotra'"),
    ],

    'chapter_list_view.dart': [
        ("hintText: 'Search chapters...'", "hintText: 'अध्याय खोजें... / Search chapters...'"),
        ("Text('No chapters found', style: AppTheme.bodyStyle)", s('कोई अध्याय नहीं मिला', 'No chapters found')),
    ],

    'sanskrit_courses_view.dart': [
        ("Text('COURSES', style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2))", s('पाठ्यक्रम', 'COURSES')),
        ("Text('Your Progress', style: AppTheme.subheadingStyle)", s('आपकी प्रगति', 'Your Progress')),
        ("Text('Keep up the streak!', style: AppTheme.captionStyle)", s('लगातार बने रहें!', 'Keep up the streak!')),
        ("Text('350 XP earned this week', style: AppTheme.captionStyle)", s('इस सप्ताह 350 XP अर्जित', '350 XP earned this week')),
        ("Text('Courses', style: AppTheme.captionStyle)", s('पाठ्यक्रम', 'Courses')),
        ("Text('Lessons', style: AppTheme.captionStyle)", s('पाठ', 'Lessons')),
    ],

    'sanskrit_lesson_view.dart': [
        ("const Text('Course')", sc('पाठ्यक्रम', 'Course')),
        ("Text('Course not found', style: AppTheme.bodyStyle)", s('पाठ्यक्रम नहीं मिला', 'Course not found')),
        ("Text('LESSONS', style: AppTheme.goldLabelStyle.copyWith(letterSpacing: 2))", s('पाठ', 'LESSONS')),
        ("Text('No description available', style: AppTheme.bodyStyle)", s('कोई विवरण उपलब्ध नहीं', 'No description available')),
    ],

    'sanskrit_exercise_view.dart': [
        ("const Text('Exercise')", sc('अभ्यास', 'Exercise')),
        ("Text('No exercises available', style: AppTheme.bodyStyle)", s('कोई अभ्यास उपलब्ध नहीं', 'No exercises available')),
        ("hintText: 'Type your answer...'", "hintText: 'अपना उत्तर लिखें... / Type your answer...'"),
        ("const Text('Submit', style: TextStyle(fontWeight: FontWeight.w600))", sc('जमा करें', 'Submit')),
        ("Text('Correct!', style: TextStyle(color: AppColors.libertyGreen, fontWeight: FontWeight.w600))", s('सही!', 'Correct!')),
        ("Text('Incorrect', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600))", s('गलत', 'Incorrect')),
        ("Text('Complete Lesson', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))", s('पाठ पूर्ण करें', 'Complete Lesson')),
        ("const Text('Next \\u2192', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16))", sc('अगला →', 'Next →')),
        ("Text('Lesson Complete!', style: AppTheme.headlineStyle)", s('पाठ पूर्ण!', 'Lesson Complete!')),
        ("const Text('Back to Lessons', style: TextStyle(fontWeight: FontWeight.w600))", sc('पाठों पर वापस', 'Back to Lessons')),
    ],

    'stotram_browse_view.dart': [
        ("text: 'All'", "text: 'सभी / All'"),
        ("text: 'Shiva'", "text: 'शिव / Shiva'"),
        ("text: 'Vishnu'", "text: 'विष्णु / Vishnu'"),
        ("text: 'Devi'", "text: 'देवी / Devi'"),
        ("text: 'Ganesha'", "text: 'गणेश / Ganesha'"),
        ("text: 'Hanuman'", "text: 'हनुमान / Hanuman'"),
        ("text: 'Other'", "text: 'अन्य / Other'"),
    ],

    'stotram_detail_view.dart': [
        ("const Text('Stotram')", sc('स्तोत्र', 'Stotram')),
        ("Text('1\\u00d7', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color:", "Text('१×', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color:"),
        ("Text('3\\u00d7', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color:", "Text('३×', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color:"),
        ("Text('5\\u00d7', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color:", "Text('५×', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color:"),
    ],

    'quiz_list_view.dart': [
        ("Text('${quiz.questionCount} questions', style: AppTheme.captionStyle)", s('${quiz.questionCount} प्रश्न', '${quiz.questionCount} questions')),
        ("Text('${quiz.timeLimitSec! ~/ 60} min', style: AppTheme.captionStyle)", s('${quiz.timeLimitSec! ~/ 60} मिनट', '${quiz.timeLimitSec! ~/ 60} min')),
        ("Text('Best: ${quiz.bestScore}%', style:", s('श्रेष्ठ: ${quiz.bestScore}%', 'Best: ${quiz.bestScore}%')),
        ("Text('Best: ', style:", s('श्रेष्ठ: ', 'Best: ')),
        ("Text('Attempts: ', style:", s('प्रयास: ', 'Attempts: ')),
    ],

    'quiz_attempt_view.dart': [
        ("const Center(child: Text('No questions'))", "const Center(child: " + s('कोई प्रश्न नहीं', 'No questions') + ")"),
        ("Text('Q${controller.currentIndex.value + 1}'", "BilingualText(hindi: 'प्रश्न ${controller.currentIndex.value + 1}', english: 'Q${controller.currentIndex.value + 1}'"),
        ("Text('Explanation', style: AppTheme.goldLabelStyle)", s('व्याख्या', 'Explanation')),
        ("hintText: 'Type your answer...'", "hintText: 'अपना उत्तर लिखें... / Type your answer...'"),
        ("const Text('Submit', style: TextStyle(fontWeight: FontWeight.w600))", sc('जमा करें', 'Submit')),
        ("Text(controller.isLast ? 'Finish Quiz' : 'Next Question',", "BilingualText(hindi: controller.isLast ? 'प्रश्नोत्तरी समाप्त करें' : 'अगला प्रश्न', english: controller.isLast ? 'Finish Quiz' : 'Next Question',"),
        ("Text(controller.selectedAnswer.value == q.correctAnswer\n                        ? 'Correct!'\n                        : 'Incorrect. Correct answer: ${q.correctAnswer}',",
         "BilingualText(\n                      hindi: controller.selectedAnswer.value == q.correctAnswer ? 'सही!' : 'गलत। सही उत्तर: ${q.correctAnswer}',\n                      english: controller.selectedAnswer.value == q.correctAnswer ? 'Correct!' : 'Incorrect. Correct answer: ${q.correctAnswer}',"),
    ],

    'quiz_results_view.dart': [
        ("const Text('Results')", sc('परिणाम', 'Results')),
        ("const Center(child: Text('No results available'))", "const Center(child: " + s('कोई परिणाम उपलब्ध नहीं', 'No results available') + ")"),
        ("const Text('Quiz Results')", sc('प्रश्नोत्तरी परिणाम', 'Quiz Results')),
        ("Text('Score', style: AppTheme.captionStyle)", s('अंक', 'Score')),
        ("_statItem('${a.score}', 'Correct'", "_statItem('${a.score}', " + s('सही', 'Correct')),
        ("_statItem('${a.totalPossible}', 'Total'", "_statItem('${a.totalPossible}', " + s('कुल', 'Total')),
        ("_statItem('${a.totalPossible - a.score}', 'Wrong'", "_statItem('${a.totalPossible - a.score}', " + s('गलत', 'Wrong')),
        ("_statItem('${minutes}m ${seconds}s', 'Time'", "_statItem('${minutes}m ${seconds}s', " + s('समय', 'Time')),
        ("Text('Answer Review', style: AppTheme.subheadingStyle.copyWith(fontSize: 18))", s('उत्तर समीक्षा', 'Answer Review')),
        ("a.submitted.isNotEmpty ? a.submitted : '(no answer)'", "a.submitted.isNotEmpty ? a.submitted : 'कोई उत्तर नहीं / no answer'"),
        ("const Text('Try Again', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16))", sc('पुनः प्रयास करें', 'Try Again')),
        ("const Text('Back to Quizzes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16))", sc('प्रश्नोत्तरी पर वापस', 'Back to Quizzes')),
        ("passed ? 'PASSED' : 'FAILED'", "passed ? 'उत्तीर्ण / PASSED' : 'अनुत्तीर्ण / FAILED'"),
    ],

    'flashcard_decks_view.dart': [
        ("Text('${deck.cardCount} cards', style: AppTheme.captionStyle)", s('${deck.cardCount} कार्ड', '${deck.cardCount} cards')),
        ("Text('${deck.dueCount} due', style: AppTheme.captionStyle)", s('${deck.dueCount} बकाया', '${deck.dueCount} due')),
        ("Text('All reviewed', style: AppTheme.captionStyle)", s('सभी समीक्षित', 'All reviewed')),
    ],

    'flashcard_review_view.dart': [
        ("title: Obx(() => Text(controller.isComplete ? 'Complete!' : controller.deck.title))", "title: Obx(() => controller.isComplete ? " + s('पूर्ण!', 'Complete!') + " : Text(controller.deck.title))"),
        ("Text('Tap the card to reveal', style: AppTheme.captionStyle)", s('दिखाने के लिए कार्ड दबाएँ', 'Tap the card to reveal')),
        ("_ratingButton('Again'", "_ratingButton('फिर से / Again'"),
        ("_ratingButton('Hard'", "_ratingButton('कठिन / Hard'"),
        ("_ratingButton('Good'", "_ratingButton('अच्छा / Good'"),
        ("_ratingButton('Easy'", "_ratingButton('सरल / Easy'"),
        ("Text('Gita Verse', style: AppTheme.captionStyle)", s('गीता श्लोक', 'Gita Verse')),
        ("Text('Session Complete!', style: AppTheme.headlineStyle)", s('सत्र पूर्ण!', 'Session Complete!')),
        ("_statRow('Cards Reviewed'", "_statRow(" + s('समीक्षित कार्ड', 'Cards Reviewed')),
        ("_statRow('Correct (3-4)'", "_statRow(" + s('सही (3-4)', 'Correct (3-4)')),
        ("_statRow('Needs Review'", "_statRow(" + s('पुनरावलोकन आवश्यक', 'Needs Review')),
        ("const Text('Done', style: TextStyle(color: Colors.white))", sc('पूर्ण', 'Done')),
    ],

    'glossary_search_view.dart': [
        ("hintText: 'Search Sanskrit words...'", "hintText: 'संस्कृत शब्द खोजें... / Search Sanskrit words...'"),
        ("Text('Search for Sanskrit words', style: AppTheme.bodyStyle)", s('संस्कृत शब्द खोजें', 'Search for Sanskrit words')),
        ("Text('Recent Searches', style: AppTheme.goldLabelStyle)", s('हाल की खोजें', 'Recent Searches')),
        ("Text('Clear', style: const TextStyle(color: AppColors.heritageBrownLight, fontSize: 12))", s('साफ़ करें', 'Clear')),
        ("Text('Type at least 2 characters to search', style: AppTheme.captionStyle)", s('खोजने के लिए कम से कम 2 अक्षर टाइप करें', '')),
        ("Text('No results found', style: AppTheme.bodyStyle)", s('कोई परिणाम नहीं मिला', 'No results found')),
    ],

    'glossary_word_view.dart': [
        ("const Text('Glossary')", sc('शब्दकोश', 'Glossary')),
        ("Text('Word not found', style: AppTheme.headlineStyle)", s('शब्द नहीं मिला', 'Word not found')),
        ("Text('Pronounced: ${w.wordPhonetic}', style: AppTheme.captionStyle)", s('उच्चारण: ${w.wordPhonetic}', 'Pronounced: ${w.wordPhonetic}')),
        ("Text('Secondary Meanings', style: AppTheme.goldLabelStyle)", s('द्वितीयक अर्थ', 'Secondary Meanings')),
        ("Text('Grammar', style: AppTheme.goldLabelStyle)", s('व्याकरण', 'Grammar')),
        ("Text('Root', style: AppTheme.captionStyle)", s('धातु', 'Root')),
        ("Text('Part of Speech', style: AppTheme.captionStyle)", s('शब्दभेद', 'Part of Speech')),
        ("Text('Gender', style: AppTheme.captionStyle)", s('लिंग', 'Gender')),
        ("Text('Usage Examples', style: AppTheme.goldLabelStyle)", s('उपयोग उदाहरण', 'Usage Examples')),
    ],

    'school_browse_view.dart': [
        ("Text('No schools found', style: AppTheme.bodyStyle)", s('कोई विद्यालय नहीं मिला', 'No schools found')),
        ("text: 'All'", "text: 'सभी / All'"),
        ("text: 'Darshana'", "text: 'दर्शन / Darshana'"),
        ("text: 'Sampradaya'", "text: 'संप्रदाय / Sampradaya'"),
        ("Text('Founder: ${s.founder}', style: AppTheme.captionStyle)", s('संस्थापक: ${s.founder}', 'Founder: ${s.founder}')),
        ("Text('Key Tenets', style: AppTheme.subheadingStyle)", s('मुख्य सिद्धांत', 'Key Tenets')),
    ],

    'school_detail_view.dart': [
        ("const Text('School')", sc('विद्यालय', 'School')),
        ("Text('School not found', style: AppTheme.headlineStyle)", s('विद्यालय नहीं मिला', 'School not found')),
        ("Text('Founder: ${s.founder}', style: AppTheme.captionStyle)", s('संस्थापक: ${s.founder}', 'Founder: ${s.founder}')),
        ("Text('Description', style: AppTheme.subheadingStyle)", s('विवरण', 'Description')),
        ("Text('Key Tenets', style: AppTheme.subheadingStyle)", s('मुख्य सिद्धांत', 'Key Tenets')),
        ("Text('Core Texts', style: AppTheme.subheadingStyle)", s('मुख्य ग्रंथ', 'Core Texts')),
        ("Text('Core texts coming soon', style: AppTheme.bodyStyle)", s('मुख्य ग्रंथ जल्द आ रहे हैं', 'Core texts coming soon')),
    ],

    'course_detail_view.dart': [
        ("const Text(\"Course Details\")", sc('पाठ्यक्रम विवरण', 'Course Details')),
        ("const Text(\"Teacher & Lineage\")", sc('शिक्षक और परंपरा', 'Teacher & Lineage')),
        ("const Text(\"Curriculum\")", sc('पाठ्यक्रम', 'Curriculum')),
        ("const Text(\"Study Circle\")", sc('अध्ययन मंडल', 'Study Circle')),
        ("const Text(\"ENROLL IN PROGRAM\")", sc('कार्यक्रम में नामांकन', 'ENROLL IN PROGRAM')),
    ],

    'video_tutorials_view.dart': [
        ("Text('No videos available', style: AppTheme.bodyStyle)", s('कोई वीडियो उपलब्ध नहीं', 'No videos available')),
        ("Text('Check back later for new tutorials', style: AppTheme.captionStyle)", s('नए ट्यूटोरियल के लिए बाद में देखें', '')),
    ],

    'video_player_view.dart': [
        ("const Text('Video')", sc('वीडियो', 'Video')),
        ("Text('Could not load video', style: AppTheme.headlineStyle)", s('वीडियो लोड नहीं हो सका', 'Could not load video')),
        ("const Text('Completed', style: TextStyle(color: Colors.white))", sc('पूर्ण', 'Completed')),
        ("const Text('Mark Complete', style: TextStyle(color: Colors.white))", sc('पूर्ण चिह्नित करें', 'Mark Complete')),
        ("const Text('Transcript')", sc('प्रतिलेख', 'Transcript')),
    ],
}

def process_file(filename):
    filepath = os.path.join(VIEWS, filename)
    if not os.path.exists(filepath):
        print(f"  SKIP (not found): {filename}")
        return False
    
    with open(filepath, 'r') as f:
        content = f.read()
    
    original = content
    changes = []
    
    for old, new in REPLACEMENTS.get(filename, []):
        if old in content:
            content = content.replace(old, new)
            # Extract just the English key for reporting
            eng_part = old.split("'")[1] if "'" in old else old[:40]
            changes.append(eng_part)
        else:
            print(f"  WARN {filename}: pattern not found: {old[:60]}")
    
    if content != original:
        # Add import if needed
        if 'BilingualText' in content and "bilingual_text.dart" not in content:
            content = content.replace(
                "import '../../../core/widgets/skeleton_widgets.dart';",
                "import '../../../core/widgets/skeleton_widgets.dart';\nimport '../../../core/widgets/bilingual_text.dart';"
            )
        
        with open(filepath, 'w') as f:
            f.write(content)
        print(f"  ✓ {filename}: {len(changes)} replacements")
        for c in changes:
            print(f"    → {c}")
        return True
    
    print(f"  - {filename}: no changes")
    return False

def main():
    files = sorted(REPLACEMENTS.keys())
    print(f"Processing {len(files)} files...\n")
    
    count = 0
    for f in files:
        if process_file(f):
            count += 1
    
    print(f"\n{count}/{len(files)} files updated")

if __name__ == '__main__':
    main()
