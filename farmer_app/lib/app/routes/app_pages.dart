import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../modules/activity_center/bindings/activity_center_binding.dart';
import '../modules/activity_center/views/activity_center_view.dart';
import '../modules/announcements/bindings/announcements_binding.dart';
import '../modules/announcements/views/announcements_view.dart';
import '../modules/ashram_management/bindings/ashram_management_binding.dart';
import '../modules/ashram_management/views/ashram_management_view.dart';
import '../modules/trust_management/bindings/trust_management_binding.dart';
import '../modules/trust_management/views/trust_dashboard_view.dart';
import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/signup_view.dart';
import '../modules/communication/bindings/communication_binding.dart';
import '../modules/communication/views/communication_view.dart';
import '../modules/donations/bindings/donations_binding.dart';
import '../modules/donations/views/donations_view.dart';
import '../modules/donations/views/campaign_details_view.dart';
import '../modules/events_programs/bindings/events_programs_binding.dart';
import '../modules/events_programs/views/events_programs_view.dart';
import '../modules/events/views/event_details_view.dart';
import '../modules/events/bindings/events_binding.dart';
import '../modules/explore_listings/bindings/explore_listings_binding.dart';
import '../modules/explore_listings/views/explore_listings_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/passport/bindings/passport_binding.dart';
import '../modules/passport/views/passport_view.dart';
import '../modules/library/bindings/library_binding.dart';
import '../modules/library/views/library_view.dart';
import '../modules/listing_admin/bindings/listing_admin_binding.dart';
import '../modules/listing_admin/views/listing_admin_view.dart';
import '../modules/listing_details/bindings/listing_details_binding.dart';
import '../modules/listing_details/views/listing_details_view.dart';
import '../modules/listing_page/bindings/listing_page_binding.dart';
import '../modules/listing_page/views/listing_page_view.dart';
import '../modules/org_governance/bindings/org_governance_binding.dart';
import '../modules/org_governance/views/org_governance_view.dart';
import '../modules/parent_organization/bindings/parent_organization_binding.dart';
import '../modules/parent_organization/views/parent_organization_view.dart';
import '../modules/platform_admin/bindings/platform_admin_binding.dart';
import '../modules/platform_admin/views/platform_admin_view.dart';
import '../modules/platform_entry/bindings/platform_entry_binding.dart';
import '../modules/platform_entry/views/platform_entry_view.dart';
import '../modules/position_system/bindings/position_system_binding.dart';
import '../modules/position_system/views/position_system_view.dart';
import '../modules/root/bindings/root_binding.dart';
import '../modules/root/views/root_view.dart';
import '../modules/charcha/bindings/charcha_binding.dart';
import '../modules/charcha/views/charcha_view.dart';
import '../modules/sacred/bindings/sacred_binding.dart';
import '../modules/sacred/views/sacred_view.dart';
import '../modules/sacred/views/sacred_store_view.dart';
import '../modules/sacred/views/order_history_view.dart';
import '../modules/learning/bindings/learning_hub_binding.dart';
import '../modules/learning/views/learning_hub_view.dart';
import '../modules/learning/views/course_detail_view.dart';
import '../modules/learning/controllers/course_detail_controller.dart';
import '../modules/learning/views/scripture_browser_view.dart';
import '../modules/learning/controllers/scripture_browser_controller.dart';
import '../modules/learning/views/chapter_list_view.dart';
import '../modules/learning/controllers/chapter_list_controller.dart';
import '../modules/learning/views/verse_reader_view.dart';
import '../modules/learning/controllers/verse_reader_controller.dart';
import '../modules/learning/views/sanskrit_courses_view.dart';
import '../modules/learning/controllers/sanskrit_courses_controller.dart';
import '../modules/learning/views/sanskrit_lesson_view.dart';
import '../modules/learning/controllers/sanskrit_lesson_controller.dart';
import '../modules/learning/views/sanskrit_exercise_view.dart';
import '../modules/learning/controllers/sanskrit_exercise_controller.dart';
import '../modules/learning/views/stotram_browse_view.dart';
import '../modules/learning/controllers/stotram_browse_controller.dart';
import '../modules/learning/views/stotram_detail_view.dart';
import '../modules/learning/controllers/stotram_detail_controller.dart';
import '../modules/learning/views/quiz_list_view.dart';
import '../modules/learning/controllers/quiz_list_controller.dart';
import '../modules/learning/views/quiz_attempt_view.dart';
import '../modules/learning/controllers/quiz_attempt_controller.dart';
import '../modules/learning/views/quiz_results_view.dart';
import '../modules/learning/controllers/quiz_results_controller.dart';
import '../modules/learning/views/flashcard_decks_view.dart';
import '../modules/learning/controllers/flashcard_decks_controller.dart';
import '../modules/learning/views/flashcard_review_view.dart';
import '../modules/learning/controllers/flashcard_review_controller.dart';
import '../modules/learning/views/video_tutorials_view.dart';
import '../modules/learning/controllers/video_tutorials_controller.dart';
import '../modules/learning/views/video_player_view.dart';
import '../modules/learning/controllers/video_player_controller.dart';
import '../modules/learning/views/glossary_search_view.dart';
import '../modules/learning/controllers/glossary_search_controller.dart';
import '../modules/learning/views/glossary_word_view.dart';
import '../modules/learning/controllers/glossary_word_controller.dart';
import '../modules/learning/views/school_browse_view.dart';
import '../modules/learning/controllers/school_browse_controller.dart';
import '../modules/learning/views/school_detail_view.dart';
import '../modules/learning/controllers/school_detail_controller.dart';
import '../modules/school_listing/bindings/school_listing_binding.dart';
import '../modules/school_listing/views/school_listing_view.dart';
import '../modules/volunteer_pool/bindings/volunteer_pool_binding.dart';
import '../modules/volunteer_pool/views/volunteer_pool_view.dart';
import '../modules/temple_hub/bindings/temple_hub_binding.dart';
import '../modules/temple_hub/views/temple_hub_view.dart';
import '../modules/ashram_hub/bindings/ashram_hub_binding.dart';
import '../modules/ashram_hub/views/ashram_hub_view.dart';
import '../modules/gurukul_hub/bindings/gurukul_hub_binding.dart';
import '../modules/gurukul_hub/views/gurukul_hub_view.dart';
import '../modules/event_hub/bindings/event_hub_binding.dart';
import '../modules/event_hub/views/event_hub_view.dart';
import '../modules/study_circle_hub/bindings/study_circle_hub_binding.dart';
import '../modules/study_circle_hub/views/study_circle_hub_view.dart';
import '../modules/teacher_hub/bindings/teacher_hub_binding.dart';
import '../modules/teacher_hub/views/teacher_hub_view.dart';
import '../modules/entity_follow/bindings/follow_binding.dart';
import '../modules/entity_follow/views/follow_view.dart';
import '../modules/consultation/bindings/consultation_binding.dart';
import '../modules/consultation/views/consultation_room_view.dart';
import '../modules/discovery/views/ar_view.dart';
import '../modules/debug/views/debug_view.dart';
import '../modules/hub/bindings/hub_binding.dart';
import '../modules/hub/views/hub_screen.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static String get INITIAL {
    return Routes.ROOT;
  }

  static final routes = [
    GetPage(
      name: _Paths.AUTH_LOGIN,
      page: () => const LoginView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.AUTH_SIGNUP,
      page: () => const SignupView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.ONBOARDING,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.ROOT,
      page: () => const RootView(),
      binding: RootBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.CHARCHA,
      page: () => const CharchaView(),
      binding: CharchaBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.PASSPORT,
      page: () => const PassportView(),
      binding: PassportBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.TRUST_MANAGEMENT,
      page: () => const TrustDashboardView(),
      binding: TrustManagementBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.ASHRAM_MANAGEMENT,
      page: () => const AshramManagementView(),
      binding: AshramManagementBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.PLATFORM_ENTRY,
      page: () => const PlatformEntryView(),
      binding: PlatformEntryBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.EXPLORE_LISTINGS,
      page: () => const ExploreListingsView(),
      binding: ExploreListingsBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.LISTING_PAGE,
      page: () => const ListingPageView(),
      binding: ListingPageBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.LISTING_DETAILS,
      page: () => const ListingDetailsView(),
      binding: ListingDetailsBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.ANNOUNCEMENTS,
      page: () => const AnnouncementsView(),
      binding: AnnouncementsBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.EVENTS_PROGRAMS,
      page: () => const EventsProgramsView(),
      binding: EventsProgramsBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: '/event-details',
      page: () => const EventDetailsView(),
      binding: EventsBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.DONATIONS,
      page: () => const DonationsView(),
      binding: DonationsBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.CAMPAIGN_DETAILS,
      page: () => const CampaignDetailsView(),
      binding: DonationsBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.VOLUNTEER_POOL,
      page: () => const VolunteerPoolView(),
      binding: VolunteerPoolBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.POSITION_SYSTEM,
      page: () => const PositionSystemView(),
      binding: PositionSystemBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.LIBRARY,
      page: () => const LibraryView(),
      binding: LibraryBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.PARENT_ORGANIZATION,
      page: () => const ParentOrganizationView(),
      binding: ParentOrganizationBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.SCHOOL_LISTING,
      page: () => const SchoolListingView(),
      binding: SchoolListingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.LISTING_ADMIN,
      page: () => const ListingAdminView(),
      binding: ListingAdminBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.ORG_GOVERNANCE,
      page: () => const OrgGovernanceView(),
      binding: OrgGovernanceBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.COMMUNICATION,
      page: () => const CommunicationView(),
      binding: CommunicationBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.PLATFORM_ADMIN,
      page: () => const PlatformAdminView(),
      binding: PlatformAdminBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.SACRED,
      page: () => const SacredView(),
      binding: SacredBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.SACRED_STORE,
      page: () => const SacredStoreView(),
      binding: SacredBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.SACRED_ORDERS,
      page: () => const OrderHistoryView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.ACTIVITY_CENTER,
      page: () => const ActivityCenterView(),
      binding: ActivityCenterBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.LEARNING_HUB,
      page: () => const LearningHubView(),
      binding: LearningHubBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.COURSE_DETAIL,
      page: () => const CourseDetailView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CourseDetailController());
      }),
      transition: Transition.fadeIn,
    ),
    // Learning Sub-Routes
    GetPage(
      name: _Paths.SCRIPTURES,
      page: () => ScriptureBrowserView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ScriptureBrowserController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.SCRIPTURE_CHAPTERS,
      page: () => const ChapterListView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ChapterListController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.CHAPTER_VERSES,
      page: () => const VerseReaderView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => VerseReaderController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.SANSKRIT,
      page: () => const SanskritCoursesView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SanskritCoursesController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.SANSKRIT_COURSE,
      page: () => const SanskritLessonView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SanskritLessonController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.SANSKRIT_LESSON,
      page: () => const SanskritExerciseView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SanskritExerciseController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.STOTRAMS,
      page: () => StotramBrowseView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => StotramBrowseController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.STOTRAM_DETAIL,
      page: () => const StotramDetailView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => StotramDetailController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.QUIZZES,
      page: () => QuizListView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => QuizListController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.QUIZ_ATTEMPT,
      page: () => const QuizAttemptView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => QuizAttemptController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.QUIZ_RESULTS,
      page: () => const QuizResultsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => QuizResultsController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.FLASHCARDS,
      page: () => FlashcardDecksView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => FlashcardDecksController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.FLASHCARD_REVIEW,
      page: () => const FlashcardReviewView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => FlashcardReviewController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.VIDEOS,
      page: () => const VideoTutorialsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => VideoTutorialsController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.VIDEO_PLAY,
      page: () => const VideoPlayerView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => VideoPlayerController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.GLOSSARY,
      page: () => const GlossarySearchView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => GlossarySearchController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.GLOSSARY_WORD,
      page: () => const GlossaryWordView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => GlossaryWordController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.SCHOOLS,
      page: () => const SchoolBrowseView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SchoolBrowseController());
      }),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.SCHOOL_DETAIL,
      page: () => const SchoolDetailView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SchoolDetailController());
      }),
      transition: Transition.fadeIn,
    ),
    // Entity Hub Routes
    GetPage(
      name: _Paths.TEMPLE_HUB,
      page: () => const TempleHubView(),
      binding: TempleHubBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.ASHRAM_HUB,
      page: () => const AshramHubView(),
      binding: AshramHubBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.GURUKUL_HUB,
      page: () => const GurukulHubView(),
      binding: GurukulHubBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.EVENT_HUB,
      page: () => const EventHubView(),
      binding: EventHubBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.STUDY_CIRCLE_HUB,
      page: () => const StudyCircleHubView(),
      binding: StudyCircleHubBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.TEACHER_HUB,
      page: () => const TeacherHubView(),
      binding: TeacherHubBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.FOLLOW_LIST,
      page: () => const FollowView(),
      binding: FollowBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.DEBUG,
      page: () => const DebugView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: '/ar-view',
      page: () => const ARView(),
      transition: Transition.circularReveal,
    ),
    GetPage(
      name: _Paths.HUB,
      page: () => const HubScreen(),
      binding: HubBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.CONSULTATION,
      page: () => const ConsultationRoomView(),
      binding: ConsultationBinding(),
      transition: Transition.fadeIn,
    ),
  ];
}
