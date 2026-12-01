"use client";

import React, { useState, useEffect, useRef } from "react";
import {
  Tractor,
  GraduationCap,
  Video,
  TreePine,
  Store,
  Wrench,
  HeartHandshake,
  CheckCircle2,
  ArrowRight,
  ArrowLeft,
  Loader2,
  AlertCircle,
  Building2,
  MapPin,
  Sparkles,
  Phone,
  Mail,
  User,
  ShieldCheck,
  LocateFixed,
  Compass,
  Search,
  Volume2,
  VolumeX,
  Eye,
  Accessibility,
  Footprints,
  Ear,
  Glasses,
  Brain,
  MessageSquare,
  PhoneCall,
  Check,
  FileText,
  Award,
  Type,
  HelpCircle,
} from "lucide-react";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Badge } from "@/components/ui/badge";
import { Stepper, type StepItem } from "@/components/ui/stepper";
import { DigitalPassportCard } from "./digital-passport-card";
import {
  type OnboardingMeta,
  type OnboardingPayload,
  type OnboardingResult,
} from "@/lib/services/onboarding-service";

// 7 Comprehensive & Paced Onboarding Steps
const WIZARD_STEPS: StepItem[] = [
  { id: 1, label: "Role", description: "भूमिका चयन" },
  { id: 2, label: "Identity", description: "पहचान व संपर्क" },
  { id: 3, label: "Inclusion", description: "दिव्यांगजन सुविधा" },
  { id: 4, label: "Sector", description: "कार्य विवरण" },
  { id: 5, label: "Location", description: "भू-क्षेत्र व डाक" },
  { id: 6, label: "Review", description: "समीक्षा व पुष्टि" },
  { id: 7, label: "Passport", description: "डिजिटल पहचान" },
];

interface RoleCardOption {
  code: OnboardingPayload["roleCode"];
  titleEn: string;
  titleHi: string;
  tagline: string;
  domainModule: string;
  audioDescription: string;
  icon: React.ElementType;
}

const ROLES: RoleCardOption[] = [
  {
    code: "farmer",
    titleEn: "Farmer (Kisan)",
    titleHi: "किसान",
    tagline: "Cultivation, crops, irrigation, KCC & Mandi trading",
    domainModule: "domains.farmer_profiles",
    audioDescription: "किसान भूमिका: कृषि कार्य, फसलें, सिंचाई, किसान क्रेडिट कार्ड और मंडी व्यापार।",
    icon: Tractor,
  },
  {
    code: "student",
    titleEn: "Student (Vidya)",
    titleHi: "विद्यार्थी",
    tagline: "College, degree, skills & Rural Development Credits",
    domainModule: "education.student_profiles",
    audioDescription: "विद्यार्थी भूमिका: कॉलेज, उच्च शिक्षा, कौशल प्रशिक्षण और ग्रामीण विकास क्रेडिट।",
    icon: GraduationCap,
  },
  {
    code: "influencer",
    titleEn: "Creator & Ambassador",
    titleHi: "संचारकर्ता एवं राजदूत",
    tagline: "Social media, cultural storytelling & district advocacy",
    domainModule: "media.creator_profiles",
    audioDescription: "संचारकर्ता एवं राजदूत: सोशल मीडिया, क्षेत्रीय संस्कृति, लोक कला और जिला ब्रांडिंग।",
    icon: Video,
  },
  {
    code: "tribal_producer",
    titleEn: "Tribal Producer (Van Dhan)",
    titleHi: "वन धन संग्रहकर्ता",
    tagline: "Minor Forest Produce, Mahua, Wild Honey & FRA rights",
    domainModule: "domains.forest_produce",
    audioDescription: "जनजातीय वन धन संग्रहकर्ता: महुआ, जंगली शहद, वनोपज और वन अधिकार पट्टा।",
    icon: TreePine,
  },
  {
    code: "msme_maker",
    titleEn: "MSME Maker & Artisan",
    titleHi: "उद्यम एवं कारीगर",
    tagline: "Food processing, handloom, spices & rural enterprises",
    domainModule: "enterprise.enterprise_profiles",
    audioDescription: "उद्यम एवं कारीगर: खाद्य प्रसंस्करण, हथकरघा, ग्रामीण उद्योग और सूक्ष्म उद्यम।",
    icon: Store,
  },
  {
    code: "skill_technician",
    titleEn: "Skill & Agritech Provider",
    titleHi: "कौशल एवं कृषि यंत्र सेवा",
    tagline: "Solar pumps, drone spraying & mechanical repair",
    domainModule: "domains.agri_equipment",
    audioDescription: "कौशल एवं कृषि यंत्र सेवा: सोलर पंप, ड्रोन छिड़काव और कृषि उपकरण मरम्मत।",
    icon: Wrench,
  },
  {
    code: "community_volunteer",
    titleEn: "Community Volunteer",
    titleHi: "जन सेवक एवं प्रेरक",
    tagline: "Gram Panchayat coordination & community initiatives",
    domainModule: "access.user_role_assignments",
    audioDescription: "जन सेवक एवं प्रेरक: ग्राम पंचायत समन्वय, जल संरक्षण और सामुदायिक मिशन।",
    icon: HeartHandshake,
  },
];

interface DisabilityCategoryOption {
  id: string;
  titleEn: string;
  titleHi: string;
  description: string;
  icon: React.ElementType;
  amenities: string[];
}

const DISABILITY_CATEGORIES: DisabilityCategoryOption[] = [
  {
    id: "locomotor",
    titleEn: "Locomotor / Mobility",
    titleHi: "अस्थि एवं शारीरिक दिव्यांगता",
    description: "Wheelchair, crutches, walking aids or physical movement support",
    icon: Footprints,
    amenities: [
      "Wheelchair-accessible ground-floor Mandi trade booths",
      "Doorstep crop procurement & physical sample collection",
      "Subsidized battery-operated & adaptive farm implements",
    ],
  },
  {
    id: "visual",
    titleEn: "Visual Impairment",
    titleHi: "दृष्टि दिव्यांगता (कम या पूर्ण दृष्टि)",
    description: "Low vision, partial or complete blindness requiring audio assistance",
    icon: Eye,
    amenities: [
      "Screen-reader optimized portal & voice-first updates",
      "Automated audio Mandi price announcements",
      "WhatsApp voice note advisory in Malwi / Nimadi / Hindi",
    ],
  },
  {
    id: "hearing_speech",
    titleEn: "Hearing & Speech",
    titleHi: "श्रवण एवं वाणी दिव्यांगता",
    description: "Deaf or hard-of-hearing, speech impairment requiring visual communication",
    icon: Ear,
    amenities: [
      "SMS & WhatsApp text-first communication (Zero phone call dependencies)",
      "Video relay with Indian Sign Language (ISL) interpreters",
      "Visual transaction receipts & colored status alerts",
    ],
  },
  {
    id: "intellectual_cognitive",
    titleEn: "Neurodivergent & Cognitive",
    titleHi: "बौद्धिक व संवेदी दिव्यांगता",
    description: "Learning differences, autism spectrum, or assisted decision making",
    icon: Brain,
    amenities: [
      "Simplified pictorial workflows with Easy-Read icon guides",
      "Designated Gram Panchayat Sahayak escort during trade",
      "Caregiver / Nominee joint authorization support",
    ],
  },
  {
    id: "multiple_elderly",
    titleEn: "Multiple / Senior Reduced Mobility",
    titleHi: "बहु-दिव्यांगता एवं वरिष्ठ जन",
    description: "Multiple physical considerations or senior citizen mobility constraints",
    icon: Accessibility,
    amenities: [
      "Doorstep mobile soil testing and biometric verification van",
      "Priority fast-track processing for regional welfare schemes",
      "Dedicated CSC Mitra escort for banking & payments",
    ],
  },
];

export function OnboardingWizard() {
  const [currentStep, setCurrentStep] = useState(1);
  const [meta, setMeta] = useState<OnboardingMeta | null>(null);
  const [loadingMeta, setLoadingMeta] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [passportData, setPassportData] = useState<OnboardingResult | null>(null);

  // ----------------------------------------------------
  // ACCESSIBILITY & ASSISTIVE TOOLBAR STATE
  // ----------------------------------------------------
  const [isSpeaking, setIsSpeaking] = useState(false);
  const [speakingText, setSpeakingText] = useState<string | null>(null);
  const [textSize, setTextSize] = useState<"normal" | "large" | "xlarge">("normal");
  const [highContrast, setHighContrast] = useState(false);
  const [easyRead, setEasyRead] = useState(false);

  // ----------------------------------------------------
  // STEP 1 & 2: ROLE & PERSONAL IDENTITY
  // ----------------------------------------------------
  const [roleCode, setRoleCode] = useState<OnboardingPayload["roleCode"]>("farmer");
  const [fullName, setFullName] = useState("");
  const [phone, setPhone] = useState("+91 ");
  const [email, setEmail] = useState("");
  const [preferredLanguage, setPreferredLanguage] = useState("hi");
  const [bio, setBio] = useState("");

  // ----------------------------------------------------
  // STEP 3: INCLUSION & DIVYANGJAN FACILITATION
  // ----------------------------------------------------
  const [hasDisabilityOrNeedsSupport, setHasDisabilityOrNeedsSupport] = useState<boolean>(false);
  const [selectedDisabilityCategory, setSelectedDisabilityCategory] = useState<string>("locomotor");
  const [udidNumber, setUdidNumber] = useState<string>("");
  const [disabilityPercentage, setDisabilityPercentage] = useState<string>("40_to_60");
  const [hasSahayak, setHasSahayak] = useState<boolean>(false);
  const [sahayakName, setSahayakName] = useState<string>("");
  const [sahayakPhone, setSahayakPhone] = useState<string>("");
  const [sahayakRelation, setSahayakRelation] = useState<string>("Family Nominee");
  const [communicationPreference, setCommunicationPreference] = useState<string>("whatsapp_voice");
  const [selectedWelfareSchemes, setSelectedWelfareSchemes] = useState<string[]>([
    "Divyang Kisan Samman Bonus (+₹2,000/yr)",
    "Subsidized Adaptive Farm Implements Grant",
    "Accessible Mandi Priority Gate Pass",
  ]);

  // ----------------------------------------------------
  // STEP 4: SECTOR CREDENTIALS
  // ----------------------------------------------------
  // Role: Farmer
  const [farmerCategory, setFarmerCategory] = useState<NonNullable<OnboardingPayload["farmerCategory"]>>("small");
  const [totalLandAcres, setTotalLandAcres] = useState<number>(3.0);
  const [irrigationAccess, setIrrigationAccess] = useState(true);
  const [kccHolder, setKccHolder] = useState(true);
  const [primaryCropsSummary, setPrimaryCropsSummary] = useState("Sharbati Wheat, Yellow Soybean");
  const [surveyNumber, setSurveyNumber] = useState("142/2");

  // Role: Student
  const [institutionId, setInstitutionId] = useState("");
  const [programmeId, setProgrammeId] = useState("");
  const [enrolmentNumber, setEnrolmentNumber] = useState("");
  const [currentSemester, setCurrentSemester] = useState(3);
  const [graduationYear, setGraduationYear] = useState(2027);
  const [interestedInRuralCredits, setInterestedInRuralCredits] = useState(true);

  // Role: Influencer
  const [creatorType, setCreatorType] = useState<NonNullable<OnboardingPayload["creatorType"]>>("video_creator");
  const [displayHandle, setDisplayHandle] = useState("");
  const [primaryPlatform, setPrimaryPlatform] = useState<NonNullable<OnboardingPayload["primaryPlatform"]>>("youtube");
  const [platformHandle, setPlatformHandle] = useState("");
  const [followerCount, setFollowerCount] = useState<number>(5000);
  const [ambassadorCategory, setAmbassadorCategory] = useState<NonNullable<OnboardingPayload["ambassadorCategory"]>>("district");

  // Role: Tribal
  const [selectedProduce, setSelectedProduce] = useState<string[]>(["Mahua Flowers", "Wild Forest Honey"]);
  const [vdvkName, setVdvkName] = useState("Narmada Van Dhan Vikas Kendra");
  const [fraPermitNumber, setFraPermitNumber] = useState("");

  // Role: MSME
  const [enterpriseName, setEnterpriseName] = useState("");
  const [enterpriseKind, setEnterpriseKind] = useState<NonNullable<OnboardingPayload["enterpriseKind"]>>("msme");
  const [productsSummary, setProductsSummary] = useState("");
  const [udyamRegistration, setUdyamRegistration] = useState("");

  // Role: Skill
  const [tradeSkill, setTradeSkill] = useState("Solar Pump Automation & Electrical Repair");
  const [certifiedTrade, setCertifiedTrade] = useState("ITI Certified Electrician");
  const [hourlyRateInr, setHourlyRateInr] = useState<number>(500);

  // Role: Community
  const [communityFocus, setCommunityFocus] = useState("Gram Panchayat Liaison & Youth Mobilization");

  // ----------------------------------------------------
  // STEP 5: GEOGRAPHY & TELEMETRY
  // ----------------------------------------------------
  const [districtId, setDistrictId] = useState("");
  const [pincode, setPincode] = useState("452001");
  const [pincodeLoading, setPincodeLoading] = useState(false);
  const [pincodeResolved, setPincodeResolved] = useState(false);
  const [pincodeError, setPincodeError] = useState<string | null>(null);
  const [districtNameResolved, setDistrictNameResolved] = useState("Indore");
  const [blockName, setBlockName] = useState("Indore Central");
  const [postOffice, setPostOffice] = useState("Indore G.P.O.");
  const [postOfficesList, setPostOfficesList] = useState<string[]>(["Indore G.P.O.", "Indore City"]);
  const [latitude, setLatitude] = useState<number | null>(22.7196);
  const [longitude, setLongitude] = useState<number | null>(75.8577);
  const [accuracyMeters, setAccuracyMeters] = useState<number | null>(null);
  const [geoSourceName, setGeoSourceName] = useState("Postal PIN Centroid");
  const [gpsDetecting, setGpsDetecting] = useState(false);

  // ----------------------------------------------------
  // STEP 6: DECLARATION & REVIEW
  // ----------------------------------------------------
  const [declarationConfirmed, setDeclarationConfirmed] = useState(true);

  // Device Telemetry
  const [deviceInfo, setDeviceInfo] = useState({
    deviceName: "Web Client",
    userAgent: "",
    platform: "",
    screenResolution: "",
  });

  // Capture device telemetry on mount
  useEffect(() => {
    if (typeof window !== "undefined") {
      const ua = navigator.userAgent;
      let dev = "Desktop Browser";
      if (/android/i.test(ua)) dev = "Android Mobile Device";
      else if (/iphone|ipad|ipod/i.test(ua)) dev = "Apple iOS Device";
      else if (/macintosh|mac os x/i.test(ua)) dev = "Apple Mac Workstation";
      else if (/windows/i.test(ua)) dev = "Windows PC";
      else if (/linux/i.test(ua)) dev = "Linux Workstation";

      setDeviceInfo({
        deviceName: dev,
        userAgent: ua,
        platform: navigator.platform || "Web",
        screenResolution: `${window.screen?.width || 0}x${window.screen?.height || 0}`,
      });
    }
  }, []);

  // Text to Speech (TTS) Assistant
  const speakText = (text: string) => {
    if (typeof window === "undefined" || !("speechSynthesis" in window)) return;

    if (window.speechSynthesis.speaking) {
      window.speechSynthesis.cancel();
      if (speakingText === text) {
        setIsSpeaking(false);
        setSpeakingText(null);
        return;
      }
    }

    const utterance = new SpeechSynthesisUtterance(text);
    utterance.lang = preferredLanguage === "en" ? "en-IN" : "hi-IN";
    utterance.rate = 0.95;

    utterance.onstart = () => {
      setIsSpeaking(true);
      setSpeakingText(text);
    };

    utterance.onend = () => {
      setIsSpeaking(false);
      setSpeakingText(null);
    };

    utterance.onerror = () => {
      setIsSpeaking(false);
      setSpeakingText(null);
    };

    window.speechSynthesis.speak(utterance);
  };

  const speakCurrentStep = () => {
    const stepAudios: Record<number, string> = {
      1: "चरण 1: क्षेत्रीय नेटवर्क में अपनी प्राथमिक भूमिका चुनें। आप किसान, विद्यार्थी, संचारकर्ता, वन धन संग्रहकर्ता, उद्यम, या तकनीकी सेवा प्रदाता में से एक चुन सकते हैं। Step 1: Choose your primary regional capacity.",
      2: "चरण 2: व्यक्तिगत पहचान एवं संपर्क। अपना पूरा कानूनी नाम, मोबाइल नंबर और ईमेल दर्ज करें। Step 2: Enter personal identity and mobile number.",
      3: "चरण 3: दिव्यांगजन एवं समावेशी सहायता। यदि आपको चलने-फिरने, देखने, सुनने या समझने में किसी विशेष सहायता की आवश्यकता है, तो यहाँ स्वावलंबन यूडीआईडी कार्ड और अपनी प्राथमिकताएं चुनें। Step 3: Inclusive accommodations and Divyangjan support.",
      4: "चरण 4: क्षेत्रीय कार्य विवरण। अपनी चुनी हुई भूमिका के कार्य और योग्यता विवरण भरें। Step 4: Sector credentials and profile records.",
      5: "चरण 5: भू-क्षेत्र व डाक पता। अपना छह अंकों का पिन कोड दर्ज करें या डिवाइस जीपीएस का उपयोग करें। Step 5: Postal pin code and geographic jurisdiction.",
      6: "चरण 6: संपूर्ण विवरण की समीक्षा करें और पुष्टि करें। इसके बाद आपका आधिकारिक डिजिटल पहचान पत्र जारी किया जाएगा। Step 6: Review and verify before issuing your digital passport.",
      7: "बधाई हो! आपका आधिकारिक डिजिटल पासपोर्ट सफलतापूर्वक जारी हो चुका है। Congratulations! Your verified digital identity passport is active.",
    };

    speakText(stepAudios[currentStep] || "कृपया अगले चरण पर आगे बढ़ें।");
  };

  // Stop speech when unmounting or changing steps
  useEffect(() => {
    if (typeof window !== "undefined" && "speechSynthesis" in window) {
      window.speechSynthesis.cancel();
      setIsSpeaking(false);
      setSpeakingText(null);
    }
  }, [currentStep]);

  // Pincode lookup function
  const lookupPincode = async (code: string) => {
    if (!/^\d{6}$/.test(code)) return;
    setPincodeLoading(true);
    setPincodeError(null);
    try {
      const res = await fetch(`/api/geography/pincode?code=${code}`);
      const json = await res.json();
      if (json.success && json.data) {
        const d = json.data;
        setPincodeResolved(true);
        setDistrictNameResolved(d.district);
        if (d.districtId) {
          setDistrictId(d.districtId);
        }
        if (d.block) {
          setBlockName(d.block);
        }
        if (d.postOffices && d.postOffices.length > 0) {
          setPostOfficesList(d.postOffices);
          setPostOffice(d.postOffices[0]);
        }
        if (d.latitude && d.longitude) {
          setLatitude(d.latitude);
          setLongitude(d.longitude);
          setGeoSourceName("Postal PIN Centroid");
        }
      } else {
        setPincodeError(json.error || "Pincode lookup failed");
      }
    } catch (err) {
      console.error("Pincode lookup error:", err);
      setPincodeError("Unable to reach postal lookup API");
    } finally {
      setPincodeLoading(false);
    }
  };

  const handlePincodeChange = (val: string) => {
    const cleaned = val.replace(/\D/g, "").slice(0, 6);
    setPincode(cleaned);
    if (cleaned.length === 6) {
      lookupPincode(cleaned);
    } else {
      setPincodeResolved(false);
    }
  };

  const detectLiveGPS = () => {
    if (!navigator.geolocation) {
      setErrorMsg("Geolocation is not supported by your browser.");
      return;
    }
    setGpsDetecting(true);
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        setLatitude(pos.coords.latitude);
        setLongitude(pos.coords.longitude);
        setAccuracyMeters(pos.coords.accuracy);
        setGeoSourceName("Live Device GPS");
        setGpsDetecting(false);
      },
      (err) => {
        console.warn("GPS error:", err.message);
        setGpsDetecting(false);
      },
      { enableHighAccuracy: true, timeout: 10000, maximumAge: 60000 }
    );
  };

  // Load Metadata
  useEffect(() => {
    async function fetchMeta() {
      try {
        const res = await fetch("/api/onboarding/meta");
        const json = await res.json();
        if (json.success && json.data) {
          setMeta(json.data);
          if (json.data.districts?.length > 0) {
            setDistrictId(json.data.districts[0].id);
          }
          if (json.data.institutions?.length > 0) {
            setInstitutionId(json.data.institutions[0].id);
          }
          if (json.data.programmes?.length > 0) {
            setProgrammeId(json.data.programmes[0].id);
          }
        }
      } catch (err) {
        console.error("Failed to fetch meta", err);
      } finally {
        setLoadingMeta(false);
      }
    }
    fetchMeta();
  }, []);

  // Step Validations
  const validateStep2 = () => {
    setErrorMsg(null);
    if (!fullName.trim()) {
      setErrorMsg("Please enter your full legal name / पूरा नाम दर्ज करें.");
      return false;
    }
    if (!phone.trim() || phone.trim().length < 10) {
      setErrorMsg("Please enter a valid 10-digit mobile number / मान्य 10 अंकों का मोबाइल नंबर दर्ज करें.");
      return false;
    }
    if (!email.trim() || !email.includes("@")) {
      setErrorMsg("Please enter a valid email address / मान्य ईमेल पता दर्ज करें.");
      return false;
    }
    return true;
  };

  const validateStep3 = () => {
    setErrorMsg(null);
    if (hasDisabilityOrNeedsSupport && hasSahayak) {
      if (!sahayakName.trim()) {
        setErrorMsg("Please enter the name of your Caregiver or Sahayak / सहायक का नाम दर्ज करें.");
        return false;
      }
    }
    return true;
  };

  const validateStep4 = () => {
    setErrorMsg(null);
    if (roleCode === "farmer") {
      if (totalLandAcres <= 0) {
        setErrorMsg("Please enter a valid land holding in acres / कुल भूमि (एकड़) दर्ज करें.");
        return false;
      }
    } else if (roleCode === "student") {
      if (!enrolmentNumber.trim()) {
        setErrorMsg("Please enter your college enrollment / roll number.");
        return false;
      }
    } else if (roleCode === "influencer") {
      if (!displayHandle.trim()) {
        setErrorMsg("Please enter your channel/creator handle.");
        return false;
      }
    } else if (roleCode === "msme_maker") {
      if (!enterpriseName.trim()) {
        setErrorMsg("Please enter your enterprise business name.");
        return false;
      }
    }
    return true;
  };

  const validateStep5 = () => {
    setErrorMsg(null);
    if (!districtId) {
      setErrorMsg("Please select your operational district in Madhya Pradesh.");
      return false;
    }
    return true;
  };

  const handleNext = () => {
    if (currentStep === 1) {
      setCurrentStep(2);
      return;
    }
    if (currentStep === 2 && !validateStep2()) return;
    if (currentStep === 3 && !validateStep3()) return;
    if (currentStep === 4 && !validateStep4()) return;
    if (currentStep === 5 && !validateStep5()) return;

    setCurrentStep((prev) => Math.min(prev + 1, 7));
  };

  const handlePrev = () => {
    setErrorMsg(null);
    setCurrentStep((prev) => Math.max(prev - 1, 1));
  };

  const handleStepClick = (stepId: number) => {
    if (stepId < currentStep) {
      setErrorMsg(null);
      setCurrentStep(stepId);
    }
  };

  // Submit Handler
  const handleSubmit = async () => {
    if (!validateStep5()) return;
    if (!declarationConfirmed) {
      setErrorMsg("Please confirm the digital consent declaration before activating identity.");
      return;
    }

    setSubmitting(true);
    setErrorMsg(null);

    // Build accessibility facilitation summary into bio
    let inclusionSummary = "";
    if (hasDisabilityOrNeedsSupport) {
      const cat = DISABILITY_CATEGORIES.find((c) => c.id === selectedDisabilityCategory);
      inclusionSummary = `[Divyangjan Facilitation: ${cat?.titleEn || selectedDisabilityCategory}${
        udidNumber ? ` (UDID: ${udidNumber}, ${disabilityPercentage}%)` : ""
      }${hasSahayak ? ` · Assisted by Sahayak: ${sahayakName} (${sahayakRelation})` : ""} · Mode: ${communicationPreference}]`;
    }

    const finalBio = [bio.trim(), inclusionSummary].filter(Boolean).join(" ");

    const payload: OnboardingPayload = {
      roleCode,
      fullName: fullName.trim(),
      phone: phone.trim(),
      email: email.trim(),
      districtId,
      bio: finalBio || undefined,
      preferredLanguage,
      pincode: pincode.trim() || undefined,
      blockName: blockName.trim() || undefined,
      postOffice: postOffice.trim() || undefined,
      latitude: latitude ?? undefined,
      longitude: longitude ?? undefined,
      accuracyMeters: accuracyMeters ?? undefined,
      sourceName: geoSourceName,
      deviceInfo,
      farmerCategory,
      totalLandAcres,
      irrigationAccess,
      kccHolder,
      primaryCropsSummary,
      surveyNumber,
      institutionId: institutionId || undefined,
      programmeId: programmeId || undefined,
      enrolmentNumber: enrolmentNumber.trim() || undefined,
      currentSemester,
      graduationYear,
      interestedInRuralCredits,
      creatorType,
      displayHandle: displayHandle.trim() || undefined,
      primaryPlatform,
      platformHandle: platformHandle.trim() || undefined,
      followerCount,
      ambassadorCategory,
      selectedProduce,
      vdvkName: vdvkName.trim() || undefined,
      fraPermitNumber: fraPermitNumber.trim() || undefined,
      enterpriseName: enterpriseName.trim() || undefined,
      enterpriseKind,
      productsSummary: productsSummary.trim() || undefined,
      udyamRegistration: udyamRegistration.trim() || undefined,
      tradeSkill: tradeSkill.trim() || undefined,
      certifiedTrade: certifiedTrade.trim() || undefined,
      hourlyRateInr,
      communityFocus: communityFocus.trim() || undefined,
    };

    try {
      const res = await fetch("/api/onboarding", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });

      const json = await res.json();
      if (!res.ok || !json.success) {
        throw new Error(json.error || "Onboarding failed. Please try again.");
      }

      setPassportData(json.data);
      setCurrentStep(7);
    } catch (err: unknown) {
      const message = err instanceof Error ? err.message : "Onboarding failed";
      setErrorMsg(message);
    } finally {
      setSubmitting(false);
    }
  };

  const handleReset = () => {
    setPassportData(null);
    setCurrentStep(1);
    setFullName("");
    setPhone("+91 ");
    setEmail("");
    setBio("");
    setHasDisabilityOrNeedsSupport(false);
    setUdidNumber("");
  };

  // Dynamic Text Scaling classes
  const textScaleClass =
    textSize === "large"
      ? "text-base [&_label]:text-sm [&_input]:text-base [&_select]:text-base"
      : textSize === "xlarge"
      ? "text-lg [&_label]:text-base [&_input]:text-lg [&_select]:text-lg"
      : "text-sm";

  return (
    <div className={`space-y-6 ${textScaleClass}`}>
      {/* ---------------------------------------------------- */}
      {/* ACCESSIBLE ASSISTIVE TOOLBAR (दिव्यांगजन व सुगम्यता साधन) */}
      {/* ---------------------------------------------------- */}
      <div
        role="region"
        aria-label="Accessibility Toolbar"
        className={`rounded-2xl border transition-all p-3.5 sm:p-4 backdrop-blur shadow-sm flex flex-wrap items-center justify-between gap-3 ${
          highContrast
            ? "border-[#1f4e5b] bg-[#1f4e5b]/10 ring-2 ring-[#1f4e5b]"
            : "border-[#ebdcd9] bg-white/90"
        }`}
      >
        {/* Left: Audio Voice Narration Assistant */}
        <div className="flex items-center gap-2">
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={speakCurrentStep}
            className={`font-mono text-xs rounded-xl flex items-center gap-2 h-10 px-3.5 transition-colors ${
              isSpeaking
                ? "bg-[#1f4e5b] text-[#D4AF37] border-[#1f4e5b] animate-pulse"
                : "border-[#1f4e5b]/30 text-[#1f4e5b] hover:bg-[#1f4e5b]/10 bg-white"
            }`}
            aria-pressed={isSpeaking}
            title="Listen to this step's instructions / आवाज़ में निर्देश सुनें"
          >
            {isSpeaking ? (
              <>
                <VolumeX className="h-4 w-4 text-[#D4AF37]" />
                <span className="font-bold">Stop Audio / रोकें</span>
                <span className="flex gap-0.5 items-end h-3 ml-1">
                  <span className="w-0.5 h-3 bg-[#D4AF37] animate-bounce" />
                  <span className="w-0.5 h-2 bg-[#D4AF37] animate-bounce delay-75" />
                  <span className="w-0.5 h-3.5 bg-[#D4AF37] animate-bounce delay-150" />
                </span>
              </>
            ) : (
              <>
                <Volume2 className="h-4 w-4 text-[#1f4e5b]" />
                <span className="font-bold">Listen / आवाज़ सुनें</span>
              </>
            )}
          </Button>

          <Badge variant="outline" className="hidden sm:inline-flex font-mono text-[10px] text-[#5a4632] border-[#ebdcd9] bg-white">
            <Accessibility className="h-3 w-3 mr-1 text-[#198754]" />
            सुगम्य भारत Aligned
          </Badge>
        </div>

        {/* Right: Text Size & Contrast & Language Controls */}
        <div className="flex items-center flex-wrap gap-2">
          {/* Font Resizing (A- / A / A+) */}
          <div className="flex items-center border border-[#ebdcd9] rounded-xl bg-white p-0.5">
            <button
              type="button"
              onClick={() => setTextSize("normal")}
              className={`px-2 py-1 font-mono text-xs rounded-lg transition-colors ${
                textSize === "normal"
                  ? "bg-[#1f4e5b] text-white font-bold"
                  : "text-[#5a4632] hover:bg-[#ebdcd9]/30"
              }`}
              title="Standard Text Size (सामान्य)"
            >
              A
            </button>
            <button
              type="button"
              onClick={() => setTextSize("large")}
              className={`px-2 py-1 font-mono text-sm rounded-lg transition-colors ${
                textSize === "large"
                  ? "bg-[#1f4e5b] text-white font-bold"
                  : "text-[#5a4632] hover:bg-[#ebdcd9]/30"
              }`}
              title="Large Text Size (बड़ा)"
            >
              A+
            </button>
            <button
              type="button"
              onClick={() => setTextSize("xlarge")}
              className={`px-2 py-1 font-mono text-base rounded-lg transition-colors ${
                textSize === "xlarge"
                  ? "bg-[#1f4e5b] text-white font-bold"
                  : "text-[#5a4632] hover:bg-[#ebdcd9]/30"
              }`}
              title="Extra Large Text Size (अति बड़ा)"
            >
              A++
            </button>
          </div>

          {/* High Contrast Toggle */}
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={() => setHighContrast(!highContrast)}
            className={`font-mono text-xs rounded-xl h-10 px-3 transition-colors ${
              highContrast
                ? "bg-[#1f4e5b] text-white border-[#1f4e5b] font-bold"
                : "border-[#ebdcd9] text-[#5a4632] hover:bg-[#ebdcd9]/30 bg-white"
            }`}
            title="Toggle High Contrast for clearer visual distinction"
          >
            <Eye className="h-3.5 w-3.5 mr-1" />
            Contrast
          </Button>

          {/* Easy-Read Mode Toggle */}
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={() => setEasyRead(!easyRead)}
            className={`font-mono text-xs rounded-xl h-10 px-3 transition-colors ${
              easyRead
                ? "bg-[#198754] text-white border-[#198754] font-bold"
                : "border-[#ebdcd9] text-[#5a4632] hover:bg-[#ebdcd9]/30 bg-white"
            }`}
            title="Simplified language instructions / सरल भाषा मोड"
          >
            सरल भाषा
          </Button>
        </div>
      </div>

      {/* ---------------------------------------------------- */}
      {/* 7-STEP PROGRESS STEPPER */}
      {/* ---------------------------------------------------- */}
      <div
        className={`rounded-2xl border transition-all p-4 shadow-sm backdrop-blur ${
          highContrast
            ? "border-[#1f4e5b] bg-[#1f4e5b]/5 border-2"
            : "border-[#ebdcd9] bg-white/80"
        }`}
      >
        <Stepper
          steps={WIZARD_STEPS}
          currentStep={currentStep}
          onStepClick={handleStepClick}
        />
      </div>

      {/* Error Banner */}
      {errorMsg && (
        <div
          role="alert"
          aria-live="assertive"
          className="rounded-xl border border-red-300 bg-red-50 p-4 text-sm text-red-800 flex items-center gap-3 animate-shake"
        >
          <AlertCircle className="h-5 w-5 text-red-600 shrink-0" />
          <span className="font-medium">{errorMsg}</span>
        </div>
      )}

      {/* ==================================================== */}
      {/* STEP 1: ROLE SELECTION (भूमिका चयन) */}
      {/* ==================================================== */}
      {currentStep === 1 && (
        <div className="space-y-6">
          <div className="space-y-2">
            <span className="font-mono text-xs uppercase tracking-[0.2em] text-[#D4AF37] font-bold block">
              Step 01 / चरण ०१ · Primary Capacity
            </span>
            <h2 className="font-heading text-2xl sm:text-3xl font-bold text-[#1f4e5b]">
              Choose Your Primary Capacity in the Regional Network
            </h2>
            <p className="font-mono text-xs text-[#5a4632]">
              {easyRead
                ? "आप इस मंच पर किस रूप में जुड़ना चाहते हैं? अपना मुख्य कार्य चुनें।"
                : "Select your foundational capacity. An official sovereign identity will be issued in the Unified Citizen Registry."}
            </p>
          </div>

          {/* Role Cards Grid */}
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
            {ROLES.map((r) => {
              const Icon = r.icon;
              const isSelected = roleCode === r.code;
              return (
                <div
                  key={r.code}
                  className={`relative text-left p-5 rounded-2xl border-2 transition-all flex flex-col justify-between h-48 cursor-pointer ${
                    isSelected
                      ? highContrast
                        ? "border-[#1f4e5b] bg-[#1f4e5b]/10 ring-4 ring-[#1f4e5b]"
                        : "border-[#1f4e5b] bg-[#1f4e5b]/5 shadow-md ring-2 ring-[#1f4e5b]/20"
                      : "border-[#ebdcd9] bg-white hover:border-[#1f4e5b]/40 hover:bg-white/80"
                  }`}
                  onClick={() => setRoleCode(r.code)}
                >
                  <div className="flex items-start justify-between w-full">
                    <div
                      className={`h-11 w-11 rounded-xl flex items-center justify-center transition-colors ${
                        isSelected
                          ? "bg-[#1f4e5b] text-[#D4AF37]"
                          : "bg-[#1f4e5b]/10 text-[#1f4e5b]"
                      }`}
                    >
                      <Icon className="h-6 w-6" />
                    </div>

                    <div className="flex items-center gap-1.5">
                      {/* Audio listen button for each role */}
                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          speakText(r.audioDescription);
                        }}
                        className="p-1.5 rounded-lg border border-[#ebdcd9] hover:bg-[#1f4e5b]/10 text-[#5a4632] hover:text-[#1f4e5b] transition-colors"
                        title={`Listen description of ${r.titleEn}`}
                        aria-label={`Listen to ${r.titleEn} description`}
                      >
                        <Volume2 className="h-3.5 w-3.5" />
                      </button>

                      {isSelected && (
                        <span className="flex h-6 w-6 items-center justify-center rounded-full bg-[#1f4e5b] text-white">
                          <CheckCircle2 className="h-4 w-4 text-[#D4AF37]" />
                        </span>
                      )}
                    </div>
                  </div>

                  <div className="space-y-1">
                    <div className="flex items-center gap-2">
                      <span className="font-heading text-lg font-bold text-[#1f4e5b]">
                        {r.titleEn}
                      </span>
                    </div>
                    <span className="font-mono text-xs text-[#D4AF37] font-semibold block">
                      {r.titleHi}
                    </span>
                    <p className="font-mono text-[11px] text-[#5a4632] line-clamp-2">
                      {r.tagline}
                    </p>
                  </div>
                </div>
              );
            })}
          </div>

          {/* Navigation Controls */}
          <div className="flex justify-end pt-4 border-t border-[#ebdcd9]">
            <Button
              variant="gold"
              onClick={handleNext}
              className="h-14 px-8 font-mono text-xs uppercase tracking-wider flex items-center gap-2 shadow-sm"
            >
              Continue to Personal Identity
              <ArrowRight className="h-4 w-4 ml-1" />
            </Button>
          </div>
        </div>
      )}

      {/* ==================================================== */}
      {/* STEP 2: PERSONAL IDENTITY & CONTACT (व्यक्तिगत पहचान) */}
      {/* ==================================================== */}
      {currentStep === 2 && (
        <Card className="p-6 sm:p-8 space-y-6 bg-white border-[#ebdcd9]">
          <div className="border-b border-[#ebdcd9] pb-3 flex items-center justify-between flex-wrap gap-2">
            <div>
              <span className="font-mono text-xs uppercase tracking-[0.2em] text-[#D4AF37] font-bold block">
                Step 02 / चरण ०२ · Identity & Contact
              </span>
              <h3 className="font-heading text-2xl font-bold text-[#1f4e5b]">
                Personal Identity & Regional Contact
              </h3>
              <p className="font-mono text-xs text-[#5a4632]">
                {easyRead
                  ? "अपना पूरा नाम, फ़ोन नंबर और ईमेल दर्ज करें। यह विवरण सुरक्षित रहेगा।"
                  : "Your core identity record will be encrypted and housed in the Unified Citizen Registry."}
              </p>
            </div>
            <Badge variant="outline" className="font-mono text-xs border-[#1f4e5b]/40 text-[#1f4e5b]">
              Selected Role: {roleCode.toUpperCase()}
            </Badge>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
            <div className="space-y-2">
              <Label className="font-mono text-xs uppercase tracking-wider text-[#1f4e5b]">
                Full Legal Name / पूरा नाम *
              </Label>
              <div className="relative">
                <User className="absolute left-3.5 top-4 h-4 w-4 text-[#5a4632]" />
                <Input
                  className="h-14 pl-10 text-sm font-sans border-[#ebdcd9] bg-[#fbf7f6] focus:border-[#1f4e5b]"
                  placeholder="e.g. Ramesh Patidar"
                  value={fullName}
                  onChange={(e) => setFullName(e.target.value)}
                  autoFocus
                />
              </div>
            </div>

            <div className="space-y-2">
              <Label className="font-mono text-xs uppercase tracking-wider text-[#1f4e5b]">
                Mobile Phone / मोबाइल नंबर *
              </Label>
              <div className="relative">
                <Phone className="absolute left-3.5 top-4 h-4 w-4 text-[#5a4632]" />
                <Input
                  className="h-14 pl-10 text-sm font-mono border-[#ebdcd9] bg-[#fbf7f6] focus:border-[#1f4e5b]"
                  placeholder="+91 98260 12345"
                  value={phone}
                  onChange={(e) => setPhone(e.target.value)}
                />
              </div>
            </div>

            <div className="space-y-2">
              <Label className="font-mono text-xs uppercase tracking-wider text-[#1f4e5b]">
                Email Address / ईमेल पता *
              </Label>
              <div className="relative">
                <Mail className="absolute left-3.5 top-4 h-4 w-4 text-[#5a4632]" />
                <Input
                  className="h-14 pl-10 text-sm font-mono border-[#ebdcd9] bg-[#fbf7f6] focus:border-[#1f4e5b]"
                  placeholder="name@samwadtech.in"
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                />
              </div>
            </div>

            <div className="space-y-2">
              <Label className="font-mono text-xs uppercase tracking-wider text-[#1f4e5b]">
                Preferred Regional Dialect / संपर्क भाषा
              </Label>
              <select
                value={preferredLanguage}
                onChange={(e) => setPreferredLanguage(e.target.value)}
                className="w-full h-14 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-4 font-mono text-sm text-charcoal focus:border-[#1f4e5b] focus:outline-none"
              >
                <option value="hi">हिन्दी (Hindi Standard)</option>
                <option value="malwi">मालवी (Malwi Dialect - Indore / Ujjain / Dhar)</option>
                <option value="nimadi">निमाड़ी (Nimadi Dialect - Khargone / Khandwa)</option>
                <option value="bundeli">बुंदेली (Bundeli Dialect - Sagar / Damoh)</option>
                <option value="en">English (Institutional)</option>
              </select>
            </div>

            <div className="sm:col-span-2 space-y-2">
              <Label className="font-mono text-xs uppercase tracking-wider text-[#1f4e5b]">
                Personal Bio & Background / परिचय (वैकल्पिक)
              </Label>
              <Input
                className="h-14 text-sm font-sans border-[#ebdcd9] bg-[#fbf7f6] focus:border-[#1f4e5b]"
                placeholder="e.g. Farmer cultivating Sharbati Wheat in Sanwer / Organic cultivator..."
                value={bio}
                onChange={(e) => setBio(e.target.value)}
              />
            </div>
          </div>

          <div className="flex items-center justify-between pt-4 border-t border-[#ebdcd9]">
            <Button
              variant="outline"
              onClick={handlePrev}
              className="h-14 px-6 font-mono text-xs border-[#1f4e5b]/30 text-[#1f4e5b]"
            >
              <ArrowLeft className="h-4 w-4 mr-2" />
              Previous
            </Button>
            <Button
              variant="gold"
              onClick={handleNext}
              className="h-14 px-8 font-mono text-xs uppercase tracking-wider"
            >
              Continue to Inclusive Support
              <ArrowRight className="h-4 w-4 ml-2" />
            </Button>
          </div>
        </Card>
      )}

      {/* ==================================================== */}
      {/* STEP 3: INCLUSION & DIVYANGJAN FACILITATION */}
      {/* ==================================================== */}
      {currentStep === 3 && (
        <Card className="p-6 sm:p-8 space-y-6 bg-white border-[#ebdcd9]">
          <div className="border-b border-[#ebdcd9] pb-3 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div>
              <span className="font-mono text-xs uppercase tracking-[0.2em] text-[#D4AF37] font-bold block">
                Step 03 / चरण ०३ · Inclusive Accessibility & Divyangjan
              </span>
              <h3 className="font-heading text-2xl font-bold text-[#1f4e5b] flex items-center gap-2">
                <Accessibility className="h-6 w-6 text-[#198754]" />
                Inclusion & Specially / Differently Abled Facilitation
              </h3>
              <p className="font-mono text-xs text-[#5a4632]">
                {easyRead
                  ? "यदि आपको किसी विशेष सहायता या दिव्यांगजन सुविधा की आवश्यकता है, तो यहाँ चुनें।"
                  : "Empowering every citizen with dignity, priority welfare schemes, and tailored accommodations."}
              </p>
            </div>
            <Badge variant="gold" className="font-mono text-xs uppercase">
              सुगम्य भारत · PwD Priority
            </Badge>
          </div>

          {/* Primary Inclusion Mode Choice */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div
              onClick={() => setHasDisabilityOrNeedsSupport(true)}
              className={`p-5 rounded-2xl border-2 transition-all cursor-pointer flex flex-col justify-between ${
                hasDisabilityOrNeedsSupport
                  ? "border-[#198754] bg-[#198754]/5 shadow-sm ring-2 ring-[#198754]/20"
                  : "border-[#ebdcd9] bg-white hover:border-[#198754]/50"
              }`}
            >
              <div className="flex items-start justify-between">
                <div className="h-10 w-10 rounded-xl bg-[#198754]/10 text-[#198754] flex items-center justify-center">
                  <Accessibility className="h-5 w-5" />
                </div>
                {hasDisabilityOrNeedsSupport && (
                  <span className="flex h-5 w-5 items-center justify-center rounded-full bg-[#198754] text-white">
                    <Check className="h-3 w-3" />
                  </span>
                )}
              </div>
              <div className="mt-3 space-y-1">
                <h4 className="font-heading text-lg font-bold text-[#1f4e5b]">
                  Yes, I require Divyangjan Support
                </h4>
                <p className="font-mono text-xs text-[#D4AF37] font-bold">
                  हाँ, मुझे विशेष / दिव्यांगजन सहायता चाहिए
                </p>
                <p className="font-mono text-[11px] text-[#5a4632]">
                  Wheelchair mandi booths, audio updates, doorstep sample collection, or UDID priority welfare matching.
                </p>
              </div>
            </div>

            <div
              onClick={() => setHasDisabilityOrNeedsSupport(false)}
              className={`p-5 rounded-2xl border-2 transition-all cursor-pointer flex flex-col justify-between ${
                !hasDisabilityOrNeedsSupport
                  ? "border-[#1f4e5b] bg-[#1f4e5b]/5 shadow-sm ring-2 ring-[#1f4e5b]/20"
                  : "border-[#ebdcd9] bg-white hover:border-[#1f4e5b]/40"
              }`}
            >
              <div className="flex items-start justify-between">
                <div className="h-10 w-10 rounded-xl bg-[#1f4e5b]/10 text-[#1f4e5b] flex items-center justify-center">
                  <User className="h-5 w-5" />
                </div>
                {!hasDisabilityOrNeedsSupport && (
                  <span className="flex h-5 w-5 items-center justify-center rounded-full bg-[#1f4e5b] text-white">
                    <Check className="h-3 w-3" />
                  </span>
                )}
              </div>
              <div className="mt-3 space-y-1">
                <h4 className="font-heading text-lg font-bold text-[#1f4e5b]">
                  Standard Citizen Profile
                </h4>
                <p className="font-mono text-xs text-[#5a4632] font-semibold">
                  सामान्य नागरिक प्रोफ़ाइल (विशेष सहायता नहीं)
                </p>
                <p className="font-mono text-[11px] text-[#5a4632]">
                  Continue without physical, visual, auditory, or mobility assistance services.
                </p>
              </div>
            </div>
          </div>

          {/* Conditional Expanded Section for Specially / Differently Abled Citizens */}
          {hasDisabilityOrNeedsSupport && (
            <div className="space-y-6 pt-4 border-t border-[#ebdcd9]">
              {/* Category of Accommodation */}
              <div className="space-y-3">
                <Label className="font-mono text-xs uppercase tracking-wider text-[#1f4e5b] block">
                  Select Disability & Accommodation Category / दिव्यांगता श्रेणी चुनें *
                </Label>
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3">
                  {DISABILITY_CATEGORIES.map((cat) => {
                    const CatIcon = cat.icon;
                    const isCatSelected = selectedDisabilityCategory === cat.id;
                    return (
                      <div
                        key={cat.id}
                        onClick={() => setSelectedDisabilityCategory(cat.id)}
                        className={`p-4 rounded-xl border-2 transition-all cursor-pointer flex flex-col justify-between ${
                          isCatSelected
                            ? "border-[#198754] bg-[#198754]/10 shadow-sm ring-2 ring-[#198754]/20"
                            : "border-[#ebdcd9] bg-[#fbf7f6] hover:border-[#198754]/40"
                        }`}
                      >
                        <div className="flex items-center justify-between pb-2">
                          <div className="flex items-center gap-2">
                            <CatIcon className="h-4 w-4 text-[#198754]" />
                            <span className="font-heading text-sm font-bold text-[#1f4e5b]">
                              {cat.titleEn}
                            </span>
                          </div>
                          {isCatSelected && (
                            <CheckCircle2 className="h-4 w-4 text-[#198754]" />
                          )}
                        </div>

                        <span className="font-mono text-[11px] text-[#D4AF37] font-semibold block mb-1">
                          {cat.titleHi}
                        </span>

                        <ul className="space-y-1 font-mono text-[10px] text-[#5a4632] pt-1 border-t border-[#ebdcd9]/60">
                          {cat.amenities.map((am, idx) => (
                            <li key={idx} className="flex items-start gap-1">
                              <span className="text-[#198754] font-bold">✓</span>
                              <span>{am}</span>
                            </li>
                          ))}
                        </ul>
                      </div>
                    );
                  })}
                </div>
              </div>

              {/* UDID / Swavlamban Card Information */}
              <div className="rounded-2xl border border-[#ebdcd9] bg-[#fbf7f6] p-5 space-y-4">
                <div className="flex items-center justify-between flex-wrap gap-2">
                  <div>
                    <h4 className="font-heading text-base font-bold text-[#1f4e5b]">
                      Unique Disability ID (UDID) / स्वावलंबन कार्ड विवरण
                    </h4>
                    <p className="font-mono text-xs text-[#5a4632]">
                      Optional: Providing your UDID unlocks direct verification with Central & MP State welfare schemes.
                    </p>
                  </div>
                  <Badge variant="outline" className="font-mono text-[10px] text-[#198754] border-[#198754]">
                    swavlambancard.gov.in
                  </Badge>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                  <div className="space-y-2">
                    <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                      UDID Card Number / यूडीआईडी नंबर (वैकल्पिक)
                    </Label>
                    <Input
                      placeholder="e.g. MP2310123456789012"
                      value={udidNumber}
                      onChange={(e) => setUdidNumber(e.target.value.toUpperCase())}
                      className="h-12 font-mono text-sm border-[#ebdcd9] bg-white"
                    />
                  </div>

                  <div className="space-y-2">
                    <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                      Disability Percentage Range / दिव्यांगता प्रतिशत
                    </Label>
                    <select
                      value={disabilityPercentage}
                      onChange={(e) => setDisabilityPercentage(e.target.value)}
                      className="w-full h-12 rounded-xl border border-[#ebdcd9] bg-white px-3 font-mono text-sm text-charcoal focus:border-[#1f4e5b] focus:outline-none"
                    >
                      <option value="under_40">Under 40% (Mild Assistance)</option>
                      <option value="40_to_60">40% - 60% (Moderate Support · Eligible for Welfare)</option>
                      <option value="60_to_80">60% - 80% (Significant Support · Priority Subsidy)</option>
                      <option value="above_80">Above 80% (Profound / High Priority Doorstep)</option>
                    </select>
                  </div>
                </div>
              </div>

              {/* Caregiver / Sahayak Assistance */}
              <div className="rounded-2xl border border-[#ebdcd9] bg-white p-5 space-y-4">
                <label className="flex items-center gap-3 cursor-pointer">
                  <input
                    type="checkbox"
                    checked={hasSahayak}
                    onChange={(e) => setHasSahayak(e.target.checked)}
                    className="h-5 w-5 accent-[#1f4e5b] rounded"
                  />
                  <div>
                    <span className="font-heading text-sm font-bold text-[#1f4e5b] block">
                      Assisted by Caregiver, Family Nominee or Gram Panchayat Sahayak
                    </span>
                    <span className="font-mono text-[11px] text-[#5a4632]">
                      क्या कोई सहायक, परिजन या पंचायत मित्र आपके साथ सहायता कर रहे हैं?
                    </span>
                  </div>
                </label>

                {hasSahayak && (
                  <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 pt-2 border-t border-[#ebdcd9]">
                    <div className="space-y-1">
                      <Label className="font-mono text-[11px] uppercase text-[#1f4e5b]">
                        Sahayak / Caregiver Name *
                      </Label>
                      <Input
                        placeholder="e.g. Suresh Patidar"
                        value={sahayakName}
                        onChange={(e) => setSahayakName(e.target.value)}
                        className="h-11 font-sans text-xs border-[#ebdcd9] bg-[#fbf7f6]"
                      />
                    </div>
                    <div className="space-y-1">
                      <Label className="font-mono text-[11px] uppercase text-[#1f4e5b]">
                        Sahayak Contact Phone
                      </Label>
                      <Input
                        placeholder="+91 98260 00000"
                        value={sahayakPhone}
                        onChange={(e) => setSahayakPhone(e.target.value)}
                        className="h-11 font-mono text-xs border-[#ebdcd9] bg-[#fbf7f6]"
                      />
                    </div>
                    <div className="space-y-1">
                      <Label className="font-mono text-[11px] uppercase text-[#1f4e5b]">
                        Relationship / संबंध
                      </Label>
                      <select
                        value={sahayakRelation}
                        onChange={(e) => setSahayakRelation(e.target.value)}
                        className="w-full h-11 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-3 font-mono text-xs text-charcoal focus:border-[#1f4e5b] focus:outline-none"
                      >
                        <option value="Family Nominee">Family Member / परिजन</option>
                        <option value="Gram Panchayat Sahayak">Gram Panchayat Sahayak / पंचायत मित्र</option>
                        <option value="CSC VLE Mitra">CSC VLE Mitra / सेवा केंद्र</option>
                        <option value="Authorized Caregiver">Authorized Caregiver / देखभालकर्ता</option>
                      </select>
                    </div>
                  </div>
                )}
              </div>

              {/* Communication & Delivery Mode Preference */}
              <div className="space-y-2">
                <Label className="font-mono text-xs uppercase tracking-wider text-[#1f4e5b] block">
                  Preferred Communication & Assistance Delivery Mode / संपर्क का पसंदीदा माध्यम *
                </Label>
                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3">
                  {[
                    {
                      id: "whatsapp_voice",
                      title: "WhatsApp Voice Notes",
                      sub: "वॉट्सऐप ऑडियो संदेश",
                      icon: MessageSquare,
                    },
                    {
                      id: "voice_call",
                      title: "Direct Regional Phone Call",
                      sub: "मालवी / हिन्दी में कॉल",
                      icon: PhoneCall,
                    },
                    {
                      id: "sms_text",
                      title: "SMS / Text Only (Deaf Friendly)",
                      sub: "केवल लिखित संदेश",
                      icon: FileText,
                    },
                    {
                      id: "doorstep_visit",
                      title: "Panchayat Sahayak Home Visit",
                      sub: "घर पर सहायक आगमन",
                      icon: HeartHandshake,
                    },
                  ].map((mode) => (
                    <button
                      type="button"
                      key={mode.id}
                      onClick={() => setCommunicationPreference(mode.id)}
                      className={`p-3.5 rounded-xl border text-left transition-all ${
                        communicationPreference === mode.id
                          ? "border-[#198754] bg-[#198754]/10 ring-2 ring-[#198754]/20"
                          : "border-[#ebdcd9] bg-white hover:border-[#198754]/40"
                      }`}
                    >
                      <mode.icon className="h-4 w-4 text-[#198754] mb-1.5" />
                      <span className="font-heading text-xs font-bold text-[#1f4e5b] block">
                        {mode.title}
                      </span>
                      <span className="font-mono text-[10px] text-[#5a4632]">
                        {mode.sub}
                      </span>
                    </button>
                  ))}
                </div>
              </div>

              {/* Matched Welfare Schemes & Entitlements Preview */}
              <div className="rounded-2xl border border-[#198754]/30 bg-[#198754]/5 p-4 space-y-2 font-mono text-xs">
                <div className="flex items-center gap-1.5 font-bold text-[#198754] uppercase tracking-wide">
                  <Award className="h-4 w-4" />
                  <span>Matched Regional Entitlements & Welfare Programs</span>
                </div>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 pt-1 text-[#5a4632]">
                  {selectedWelfareSchemes.map((scheme, i) => (
                    <div key={i} className="flex items-center gap-2 bg-white/80 p-2 rounded-lg border border-[#198754]/20">
                      <CheckCircle2 className="h-3.5 w-3.5 text-[#198754] shrink-0" />
                      <span className="truncate">{scheme}</span>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          )}

          {/* Navigation Controls */}
          <div className="flex items-center justify-between pt-4 border-t border-[#ebdcd9]">
            <Button
              variant="outline"
              onClick={handlePrev}
              className="h-14 px-6 font-mono text-xs border-[#1f4e5b]/30 text-[#1f4e5b]"
            >
              <ArrowLeft className="h-4 w-4 mr-2" />
              Previous
            </Button>
            <Button
              variant="gold"
              onClick={handleNext}
              className="h-14 px-8 font-mono text-xs uppercase tracking-wider"
            >
              Continue to Sector Credentials
              <ArrowRight className="h-4 w-4 ml-2" />
            </Button>
          </div>
        </Card>
      )}

      {/* ==================================================== */}
      {/* STEP 4: SECTOR CREDENTIALS (क्षेत्रीय कार्य विवरण) */}
      {/* ==================================================== */}
      {currentStep === 4 && (
        <Card className="p-6 sm:p-8 space-y-6 bg-white border-[#ebdcd9]">
          <div className="border-b border-[#ebdcd9] pb-3 flex items-center justify-between flex-wrap gap-2">
            <div>
              <span className="font-mono text-xs uppercase tracking-[0.2em] text-[#D4AF37] font-bold block">
                Step 04 / चरण ०४ · Sector Credentials
              </span>
              <h3 className="font-heading text-2xl font-bold text-[#1f4e5b]">
                {roleCode === "farmer" && "Farmer & Land Records (domains.farmer_profiles)"}
                {roleCode === "student" && "Academic Enrolment & Rural Credits (education.student_profiles)"}
                {roleCode === "influencer" && "Creator Channels & Ambassador Track (media.creator_profiles)"}
                {roleCode === "tribal_producer" && "Forest Produce Harvester Profile (domains.forest_produce)"}
                {roleCode === "msme_maker" && "MSME Enterprise & Artisanal Facility (enterprise.enterprise_profiles)"}
                {roleCode === "skill_technician" && "Technical Equipment & Service Profile (domains.agri_equipment)"}
                {roleCode === "community_volunteer" && "Grassroots Community Engagement (access.user_role_assignments)"}
              </h3>
            </div>
            <Badge variant="outline" className="font-mono text-xs border-[#1f4e5b]/40 text-[#1f4e5b]">
              {roleCode.replace(/_/g, " ").toUpperCase()}
            </Badge>
          </div>

          {/* FARMER FORM */}
          {roleCode === "farmer" && (
            <div className="space-y-6">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Farmer Category / श्रेणी
                  </Label>
                  <select
                    value={farmerCategory}
                    onChange={(e) => setFarmerCategory(e.target.value as any)}
                    className="w-full h-14 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-4 font-mono text-sm text-charcoal focus:border-[#1f4e5b] focus:outline-none"
                  >
                    <option value="marginal">Marginal Farmer (&lt; 1 Hectare / 2.5 Acres)</option>
                    <option value="small">Small Farmer (1 - 2 Hectares / 2.5 - 5 Acres)</option>
                    <option value="semi_medium">Semi-Medium (2 - 4 Hectares)</option>
                    <option value="medium">Medium (4 - 10 Hectares)</option>
                    <option value="large">Large (&gt; 10 Hectares)</option>
                    <option value="landless_tenant">Landless Tenant / Sharecropper</option>
                  </select>
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Total Land Area (Acres) / कुल भूमि (एकड़) *
                  </Label>
                  <Input
                    type="number"
                    step="0.1"
                    min="0"
                    value={totalLandAcres}
                    onChange={(e) => setTotalLandAcres(parseFloat(e.target.value) || 0)}
                    className="h-14 font-mono text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Khasra / Survey Number / खसरा नंबर
                  </Label>
                  <Input
                    placeholder="e.g. 142/2"
                    value={surveyNumber}
                    onChange={(e) => setSurveyNumber(e.target.value)}
                    className="h-14 font-mono text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Primary Crops / मुख्य फसलें
                  </Label>
                  <Input
                    placeholder="e.g. Sharbati Wheat, Yellow Soybean, Desi Chana"
                    value={primaryCropsSummary}
                    onChange={(e) => setPrimaryCropsSummary(e.target.value)}
                    className="h-14 font-sans text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 pt-2">
                <label className="flex items-center gap-3 p-4 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] cursor-pointer hover:border-[#1f4e5b]/40">
                  <input
                    type="checkbox"
                    checked={irrigationAccess}
                    onChange={(e) => setIrrigationAccess(e.target.checked)}
                    className="h-5 w-5 accent-[#1f4e5b] rounded"
                  />
                  <div>
                    <span className="font-heading text-sm font-bold text-[#1f4e5b] block">
                      Irrigation Access / सिंचाई सुविधा
                    </span>
                    <span className="font-mono text-[11px] text-[#5a4632]">
                      Canal, borewell, or micro-drip system
                    </span>
                  </div>
                </label>

                <label className="flex items-center gap-3 p-4 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] cursor-pointer hover:border-[#1f4e5b]/40">
                  <input
                    type="checkbox"
                    checked={kccHolder}
                    onChange={(e) => setKccHolder(e.target.checked)}
                    className="h-5 w-5 accent-[#1f4e5b] rounded"
                  />
                  <div>
                    <span className="font-heading text-sm font-bold text-[#1f4e5b] block">
                      KCC Holder / किसान क्रेडिट कार्ड
                    </span>
                    <span className="font-mono text-[11px] text-[#5a4632]">
                      Active institutional agri-credit account
                    </span>
                  </div>
                </label>
              </div>
            </div>
          )}

          {/* STUDENT FORM */}
          {roleCode === "student" && (
            <div className="space-y-6">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Educational Institution / संस्थान *
                  </Label>
                  <select
                    value={institutionId}
                    onChange={(e) => setInstitutionId(e.target.value)}
                    className="w-full h-14 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-4 font-mono text-sm text-charcoal focus:border-[#1f4e5b] focus:outline-none"
                  >
                    {meta?.institutions.map((inst) => (
                      <option key={inst.id} value={inst.id}>
                        {inst.name} ({inst.type})
                      </option>
                    ))}
                  </select>
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Degree Programme / पाठ्यक्रम *
                  </Label>
                  <select
                    value={programmeId}
                    onChange={(e) => setProgrammeId(e.target.value)}
                    className="w-full h-14 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-4 font-mono text-sm text-charcoal focus:border-[#1f4e5b] focus:outline-none"
                  >
                    {meta?.programmes.map((prg) => (
                      <option key={prg.id} value={prg.id}>
                        {prg.name} ({prg.degree_level})
                      </option>
                    ))}
                  </select>
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Enrollment / Roll Number / नामांकन क्रमांक *
                  </Label>
                  <Input
                    placeholder="e.g. 21BCSE042"
                    value={enrolmentNumber}
                    onChange={(e) => setEnrolmentNumber(e.target.value)}
                    className="h-14 font-mono text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Current Semester / वर्तमान सेमेस्टर
                  </Label>
                  <Input
                    type="number"
                    min="1"
                    max="10"
                    value={currentSemester}
                    onChange={(e) => setCurrentSemester(parseInt(e.target.value, 10) || 1)}
                    className="h-14 font-mono text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>
              </div>
            </div>
          )}

          {/* INFLUENCER FORM */}
          {roleCode === "influencer" && (
            <div className="space-y-6">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Creator Specialization / विधा
                  </Label>
                  <select
                    value={creatorType}
                    onChange={(e) => setCreatorType(e.target.value as any)}
                    className="w-full h-14 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-4 font-mono text-sm text-charcoal focus:border-[#1f4e5b] focus:outline-none"
                  >
                    <option value="video_creator">Video & Reels Creator</option>
                    <option value="folk_artist">Regional Folk Artist & Musician</option>
                    <option value="journalist">Community Rural Journalist</option>
                    <option value="photographer">Heritage & Agri Photographer</option>
                  </select>
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Channel Handle / हैंडल *
                  </Label>
                  <Input
                    placeholder="@malwa_stories"
                    value={displayHandle}
                    onChange={(e) => setDisplayHandle(e.target.value)}
                    className="h-14 font-mono text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Primary Platform / मुख्य मंच
                  </Label>
                  <select
                    value={primaryPlatform}
                    onChange={(e) => setPrimaryPlatform(e.target.value as any)}
                    className="w-full h-14 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-4 font-mono text-sm text-charcoal focus:border-[#1f4e5b] focus:outline-none"
                  >
                    <option value="youtube">YouTube</option>
                    <option value="instagram">Instagram</option>
                    <option value="whatsapp_channel">WhatsApp Channel</option>
                  </select>
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Audience Reach / अनुयायी संख्या
                  </Label>
                  <Input
                    type="number"
                    value={followerCount}
                    onChange={(e) => setFollowerCount(parseInt(e.target.value, 10) || 0)}
                    className="h-14 font-mono text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>
              </div>
            </div>
          )}

          {/* TRIBAL PRODUCER FORM */}
          {roleCode === "tribal_producer" && (
            <div className="space-y-6">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Van Dhan Vikas Kendra (VDVK) Center
                  </Label>
                  <Input
                    value={vdvkName}
                    onChange={(e) => setVdvkName(e.target.value)}
                    className="h-14 font-sans text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    FRA Permit Number / वन अधिकार पट्टा
                  </Label>
                  <Input
                    placeholder="FRA-MP-23-4567"
                    value={fraPermitNumber}
                    onChange={(e) => setFraPermitNumber(e.target.value)}
                    className="h-14 font-mono text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>
              </div>
            </div>
          )}

          {/* MSME MAKER FORM */}
          {roleCode === "msme_maker" && (
            <div className="space-y-6">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Enterprise / Producer Name *
                  </Label>
                  <Input
                    placeholder="Narmada Spices & Handloom"
                    value={enterpriseName}
                    onChange={(e) => setEnterpriseName(e.target.value)}
                    className="h-14 font-sans text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Udyam Registration Number
                  </Label>
                  <Input
                    placeholder="UDYAM-MP-23-0012345"
                    value={udyamRegistration}
                    onChange={(e) => setUdyamRegistration(e.target.value)}
                    className="h-14 font-mono text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>
              </div>
            </div>
          )}

          {/* SKILL TECHNICIAN FORM */}
          {roleCode === "skill_technician" && (
            <div className="space-y-6">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Primary Trade & Service Specialization *
                  </Label>
                  <Input
                    placeholder="e.g. Solar Pump Automation, Submersible Repair"
                    value={tradeSkill}
                    onChange={(e) => setTradeSkill(e.target.value)}
                    className="h-14 font-sans text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Certification / Training
                  </Label>
                  <Input
                    placeholder="e.g. NCVT ITI Electrician, Surya Mitra"
                    value={certifiedTrade}
                    onChange={(e) => setCertifiedTrade(e.target.value)}
                    className="h-14 font-sans text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>

                <div className="space-y-2">
                  <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                    Standard Hourly Rate (INR ₹)
                  </Label>
                  <Input
                    type="number"
                    min="100"
                    step="50"
                    value={hourlyRateInr}
                    onChange={(e) => setHourlyRateInr(parseInt(e.target.value, 10) || 500)}
                    className="h-14 font-mono text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                  />
                </div>
              </div>
            </div>
          )}

          {/* COMMUNITY VOLUNTEER FORM */}
          {roleCode === "community_volunteer" && (
            <div className="space-y-6">
              <div className="space-y-2">
                <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                  Grassroots Focus Area / कार्यक्षेत्र
                </Label>
                <Input
                  placeholder="e.g. Village Water Conservation & Gram Sabha Mobilization"
                  value={communityFocus}
                  onChange={(e) => setCommunityFocus(e.target.value)}
                  className="h-14 font-sans text-sm border-[#ebdcd9] bg-[#fbf7f6]"
                />
              </div>
            </div>
          )}

          {/* Navigation Controls */}
          <div className="flex items-center justify-between pt-4 border-t border-[#ebdcd9]">
            <Button
              variant="outline"
              onClick={handlePrev}
              className="h-14 px-6 font-mono text-xs border-[#1f4e5b]/30 text-[#1f4e5b]"
            >
              <ArrowLeft className="h-4 w-4 mr-2" />
              Previous
            </Button>
            <Button
              variant="gold"
              onClick={handleNext}
              className="h-14 px-8 font-mono text-xs uppercase tracking-wider"
            >
              Continue to Geography
              <ArrowRight className="h-4 w-4 ml-2" />
            </Button>
          </div>
        </Card>
      )}

      {/* ==================================================== */}
      {/* STEP 5: GEOGRAPHY & LOCATION (भू-क्षेत्र व डाक पता) */}
      {/* ==================================================== */}
      {currentStep === 5 && (
        <Card className="p-6 sm:p-8 space-y-6 bg-white border-[#ebdcd9]">
          <div className="border-b border-[#ebdcd9] pb-3">
            <span className="font-mono text-xs uppercase tracking-[0.2em] text-[#D4AF37] font-bold block">
              Step 05 / चरण ०५ · Geographic Jurisdiction
            </span>
            <h3 className="font-heading text-2xl font-bold text-[#1f4e5b]">
              Anchor Your Identity in Geography & RBAC Scopes
            </h3>
            <p className="font-mono text-xs text-[#5a4632]">
              All mission assignments, local markets, and administrative authorizations operate within this scope.
            </p>
          </div>

          {/* Postal Code Real-Time Auto-Resolver */}
          <div className="rounded-2xl border-2 border-[#1f4e5b]/20 bg-[#1f4e5b]/5 p-6 space-y-4">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
              <div>
                <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
                  Postal PIN Code Auto-Lookup · India Post API
                </span>
                <h4 className="font-heading text-lg font-bold text-[#1f4e5b]">
                  Enter Postal PIN Code / पिन कोड दर्ज करें
                </h4>
                <p className="font-mono text-xs text-[#5a4632]">
                  Type your 6-digit PIN code. District, sub-district, post office, and spatial coordinates are resolved automatically.
                </p>
              </div>

              <Button
                type="button"
                variant="outline"
                size="sm"
                onClick={detectLiveGPS}
                disabled={gpsDetecting}
                className="font-mono text-xs border-[#1f4e5b]/40 text-[#1f4e5b] bg-white hover:bg-[#1f4e5b]/10 shrink-0 h-11"
              >
                {gpsDetecting ? (
                  <>
                    <Loader2 className="h-3.5 w-3.5 mr-1.5 animate-spin" />
                    Detecting GPS...
                  </>
                ) : (
                  <>
                    <LocateFixed className="h-3.5 w-3.5 mr-1.5 text-[#1f4e5b]" />
                    Use Device GPS
                  </>
                )}
              </Button>
            </div>

            <div className="relative">
              <Search className="absolute left-4 top-4 h-5 w-5 text-[#5a4632]" />
              <Input
                type="text"
                maxLength={6}
                value={pincode}
                onChange={(e) => handlePincodeChange(e.target.value)}
                placeholder="e.g. 452001 or 453111"
                className="h-14 pl-12 font-mono text-lg font-bold tracking-widest border-[#1f4e5b]/30 bg-white text-[#1f4e5b]"
              />
              {pincodeLoading && (
                <div className="absolute right-4 top-4 flex items-center gap-2 text-xs font-mono text-[#5a4632]">
                  <Loader2 className="h-4 w-4 animate-spin text-[#1f4e5b]" />
                  <span>Resolving PIN...</span>
                </div>
              )}
            </div>

            {pincodeError && (
              <div className="rounded-xl border border-red-200 bg-red-50 p-3 text-xs text-red-700 flex items-center gap-2">
                <AlertCircle className="h-4 w-4 shrink-0" />
                <span>{pincodeError}</span>
              </div>
            )}

            {/* Resolved Geolocation & Coordinates Pill */}
            {latitude !== null && longitude !== null && (
              <div className="rounded-xl border border-[#ebdcd9] bg-white p-4 space-y-2 font-mono text-xs">
                <div className="flex flex-wrap items-center justify-between gap-2 border-b border-[#ebdcd9] pb-2">
                  <span className="flex items-center gap-1.5 font-bold text-[#1f4e5b]">
                    <CheckCircle2 className="h-4 w-4 text-[#198754]" />
                    Location Auto-Resolved: {districtNameResolved}, Madhya Pradesh
                  </span>
                  <Badge variant="gold" className="text-[10px]">
                    {geoSourceName}
                  </Badge>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 pt-1 text-[#5a4632]">
                  <div>
                    <span className="block text-[10px] uppercase">Coordinates</span>
                    <span className="font-semibold text-charcoal">
                      {latitude.toFixed(4)}° N, {longitude.toFixed(4)}° E
                    </span>
                  </div>
                  <div>
                    <span className="block text-[10px] uppercase">Registered Device</span>
                    <span className="font-semibold text-charcoal truncate block" title={deviceInfo.deviceName}>
                      {deviceInfo.deviceName}
                    </span>
                  </div>
                  <div>
                    <span className="block text-[10px] uppercase">Screen & Telemetry</span>
                    <span className="font-semibold text-charcoal">
                      {deviceInfo.screenResolution || "Desktop"} ({deviceInfo.platform || "Web"})
                    </span>
                  </div>
                </div>
              </div>
            )}
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-6">
            <div className="space-y-2">
              <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                State / राज्य
              </Label>
              <div className="h-14 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-4 flex items-center font-heading text-base font-bold text-[#1f4e5b]">
                Madhya Pradesh / मध्य प्रदेश
              </div>
            </div>

            <div className="space-y-2">
              <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                Operational District / जिला *
              </Label>
              <select
                value={districtId}
                onChange={(e) => setDistrictId(e.target.value)}
                className="w-full h-14 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-4 font-mono text-sm text-charcoal focus:border-[#1f4e5b] focus:outline-none"
              >
                {meta?.districts.map((d) => (
                  <option key={d.id} value={d.id}>
                    {d.name} ({d.local_name})
                  </option>
                ))}
              </select>
            </div>

            <div className="space-y-2">
              <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                Sub-District / Block / तहसील
              </Label>
              <Input
                value={blockName}
                onChange={(e) => setBlockName(e.target.value)}
                placeholder="e.g. Hatod / Sanwer"
                className="h-14 font-mono text-sm border-[#ebdcd9] bg-[#fbf7f6]"
              />
            </div>
          </div>

          {postOfficesList.length > 0 && (
            <div className="space-y-2">
              <Label className="font-mono text-xs uppercase text-[#1f4e5b]">
                Local Post Office Branch / डाकघर
              </Label>
              <select
                value={postOffice}
                onChange={(e) => setPostOffice(e.target.value)}
                className="w-full h-14 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-4 font-mono text-sm text-charcoal focus:border-[#1f4e5b] focus:outline-none"
              >
                {postOfficesList.map((po) => (
                  <option key={po} value={po}>
                    {po}
                  </option>
                ))}
              </select>
            </div>
          )}

          {/* Navigation Controls */}
          <div className="flex items-center justify-between pt-4 border-t border-[#ebdcd9]">
            <Button
              variant="outline"
              onClick={handlePrev}
              className="h-14 px-6 font-mono text-xs border-[#1f4e5b]/30 text-[#1f4e5b]"
            >
              <ArrowLeft className="h-4 w-4 mr-2" />
              Previous
            </Button>
            <Button
              variant="gold"
              onClick={handleNext}
              className="h-14 px-8 font-mono text-xs uppercase tracking-wider"
            >
              Continue to Review & Confirm
              <ArrowRight className="h-4 w-4 ml-2" />
            </Button>
          </div>
        </Card>
      )}

      {/* ==================================================== */}
      {/* STEP 6: REVIEW & VERIFICATION (समीक्षा एवं पुष्टि) */}
      {/* ==================================================== */}
      {currentStep === 6 && (
        <Card className="p-6 sm:p-8 space-y-6 bg-white border-[#ebdcd9]">
          <div className="border-b border-[#ebdcd9] pb-3 flex items-center justify-between flex-wrap gap-2">
            <div>
              <span className="font-mono text-xs uppercase tracking-[0.2em] text-[#D4AF37] font-bold block">
                Step 06 / चरण ०६ · Verification & Consent
              </span>
              <h3 className="font-heading text-2xl font-bold text-[#1f4e5b]">
                Review Your Information Before Identity Issuance
              </h3>
              <p className="font-mono text-xs text-[#5a4632]">
                Please review the details below. Once verified, your official Digital Passport will be issued.
              </p>
            </div>
            <Badge variant="gold" className="text-xs font-mono uppercase">
              Ready for Verification
            </Badge>
          </div>

          {/* Detailed Summary Cards */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {/* Identity & Contact Card */}
            <div className="rounded-2xl border border-[#ebdcd9] bg-[#fbf7f6] p-4 space-y-2">
              <span className="font-mono text-[10px] uppercase tracking-wider text-[#D4AF37] font-bold block">
                01 · Personal Identity
              </span>
              <h4 className="font-heading text-lg font-bold text-[#1f4e5b]">
                {fullName || "—"}
              </h4>
              <div className="space-y-1 font-mono text-xs text-[#5a4632]">
                <div><span className="font-semibold text-charcoal">Mobile:</span> {phone}</div>
                <div><span className="font-semibold text-charcoal">Email:</span> {email}</div>
                <div><span className="font-semibold text-charcoal">Language:</span> {preferredLanguage.toUpperCase()}</div>
              </div>
            </div>

            {/* Role & Sector Card */}
            <div className="rounded-2xl border border-[#ebdcd9] bg-[#fbf7f6] p-4 space-y-2">
              <span className="font-mono text-[10px] uppercase tracking-wider text-[#D4AF37] font-bold block">
                02 · Primary Role
              </span>
              <h4 className="font-heading text-lg font-bold text-[#1f4e5b] capitalize">
                {roleCode.replace(/_/g, " ")}
              </h4>
              <div className="space-y-1 font-mono text-xs text-[#5a4632]">
                {roleCode === "farmer" && (
                  <>
                    <div><span className="font-semibold text-charcoal">Land Area:</span> {totalLandAcres} Acres ({farmerCategory})</div>
                    <div><span className="font-semibold text-charcoal">Crops:</span> {primaryCropsSummary}</div>
                  </>
                )}
                {roleCode === "student" && (
                  <div><span className="font-semibold text-charcoal">Enrolment:</span> {enrolmentNumber} (Sem {currentSemester})</div>
                )}
                {roleCode === "influencer" && (
                  <div><span className="font-semibold text-charcoal">Channel:</span> {displayHandle} ({primaryPlatform})</div>
                )}
                {roleCode === "msme_maker" && (
                  <div><span className="font-semibold text-charcoal">Enterprise:</span> {enterpriseName}</div>
                )}
                {roleCode === "skill_technician" && (
                  <div><span className="font-semibold text-charcoal">Trade:</span> {tradeSkill} (₹{hourlyRateInr}/hr)</div>
                )}
              </div>
            </div>

            {/* Accessibility & Inclusion Card */}
            <div className="rounded-2xl border border-[#ebdcd9] bg-[#fbf7f6] p-4 space-y-2">
              <span className="font-mono text-[10px] uppercase tracking-wider text-[#198754] font-bold block">
                03 · Inclusion & Accommodations
              </span>
              <div className="flex items-center gap-2">
                <Accessibility className="h-4 w-4 text-[#198754]" />
                <h4 className="font-heading text-base font-bold text-[#1f4e5b]">
                  {hasDisabilityOrNeedsSupport
                    ? "Divyangjan Priority Active"
                    : "Standard Citizen Profile"}
                </h4>
              </div>
              <div className="space-y-1 font-mono text-xs text-[#5a4632]">
                {hasDisabilityOrNeedsSupport ? (
                  <>
                    <div>
                      <span className="font-semibold text-charcoal">Category:</span>{" "}
                      {DISABILITY_CATEGORIES.find((c) => c.id === selectedDisabilityCategory)?.titleEn}
                    </div>
                    {udidNumber && <div><span className="font-semibold text-charcoal">UDID:</span> {udidNumber}</div>}
                    {hasSahayak && <div><span className="font-semibold text-charcoal">Sahayak:</span> {sahayakName} ({sahayakRelation})</div>}
                    <div><span className="font-semibold text-charcoal">Mode:</span> {communicationPreference.replace(/_/g, " ")}</div>
                  </>
                ) : (
                  <p className="text-[11px] text-[#5a4632]">
                    Universal access enabled. No specialized accommodations requested.
                  </p>
                )}
              </div>
            </div>

            {/* Geographic Scope Card */}
            <div className="rounded-2xl border border-[#ebdcd9] bg-[#fbf7f6] p-4 space-y-2">
              <span className="font-mono text-[10px] uppercase tracking-wider text-[#D4AF37] font-bold block">
                04 · Geographic Jurisdiction
              </span>
              <h4 className="font-heading text-lg font-bold text-[#1f4e5b]">
                {meta?.districts.find((d) => d.id === districtId)?.name || districtNameResolved}, MP
              </h4>
              <div className="space-y-1 font-mono text-xs text-[#5a4632]">
                <div><span className="font-semibold text-charcoal">PIN Code:</span> {pincode}</div>
                {blockName && <div><span className="font-semibold text-charcoal">Block / Tehsil:</span> {blockName}</div>}
                {latitude && (
                  <div><span className="font-semibold text-charcoal">GPS:</span> {latitude.toFixed(2)}°N, {longitude?.toFixed(2)}°E</div>
                )}
              </div>
            </div>
          </div>

          {/* Legal Declaration Consent Checkbox */}
          <div className="rounded-2xl border border-[#ebdcd9] bg-[#fbf7f6] p-5">
            <label className="flex items-start gap-3 cursor-pointer">
              <input
                type="checkbox"
                checked={declarationConfirmed}
                onChange={(e) => setDeclarationConfirmed(e.target.checked)}
                className="h-5 w-5 mt-0.5 accent-[#1f4e5b] rounded"
              />
              <div className="space-y-1">
                <span className="font-heading text-sm font-bold text-[#1f4e5b] block">
                  Self-Declaration & Digital Consent / स्व-घोषणा एवं डिजिटल सहमति
                </span>
                <p className="font-mono text-xs text-[#5a4632] leading-relaxed">
                  I solemnly declare that the information provided is accurate and authentic. I grant digital consent for verified inclusion under the SamwadTech Digital Public Infrastructure framework of Madhya Pradesh.
                </p>
              </div>
            </label>
          </div>

          {/* Action Buttons */}
          <div className="flex items-center justify-between pt-4 border-t border-[#ebdcd9]">
            <Button
              variant="outline"
              onClick={handlePrev}
              disabled={submitting}
              className="h-14 px-6 font-mono text-xs border-[#1f4e5b]/30 text-[#1f4e5b]"
            >
              <ArrowLeft className="h-4 w-4 mr-2" />
              Previous
            </Button>
            <Button
              variant="gold"
              onClick={handleSubmit}
              disabled={submitting}
              className="h-14 px-8 font-mono text-xs uppercase tracking-wider flex items-center gap-2 shadow-md"
            >
              {submitting ? (
                <>
                  <Loader2 className="h-4 w-4 animate-spin mr-2" />
                  Generating Passport...
                </>
              ) : (
                <>
                  <ShieldCheck className="h-4 w-4 mr-2 text-[#1f4e5b]" />
                  Verify & Activate Identity
                </>
              )}
            </Button>
          </div>
        </Card>
      )}

      {/* ==================================================== */}
      {/* STEP 7: DIGITAL PASSPORT SUCCESS (सत्यापित पहचान) */}
      {/* ==================================================== */}
      {currentStep === 7 && passportData && (
        <div className="space-y-6">
          <div className="text-center space-y-2">
            <Badge variant="gold" className="font-mono text-xs uppercase tracking-widest">
              <Sparkles className="h-3.5 w-3.5 mr-1 text-[#1f4e5b]" />
              Onboarding Complete · Identity Active
            </Badge>
            <h2 className="font-heading text-3xl sm:text-4xl font-bold text-[#1f4e5b]">
              Official Digital Passport Issued
            </h2>
            <p className="font-mono text-xs text-[#5a4632] max-w-lg mx-auto">
              Welcome to SamwadTech. Your identity has been recorded in the Unified Citizen Registry with verifiable digital credentials.
            </p>
          </div>

          <DigitalPassportCard
            data={passportData}
            onReset={handleReset}
            inclusionInfo={{
              isDivyangjan: hasDisabilityOrNeedsSupport,
              udidNumber: udidNumber || undefined,
              disabilityCategory: DISABILITY_CATEGORIES.find((c) => c.id === selectedDisabilityCategory)?.titleEn,
              sahayakName: sahayakName || undefined,
              communicationPreference,
            }}
          />
        </div>
      )}
    </div>
  );
}
