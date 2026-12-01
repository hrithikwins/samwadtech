import { query } from "@/lib/db";

export interface FarmActivity {
  id: string;
  plotName: string;
  activityType: "irrigation" | "fertilizer" | "spraying" | "weeding" | "harvesting" | "sowing";
  title: string;
  date: string;
  costInr: number;
  notes: string;
  status: "completed" | "scheduled";
}

export interface ExpenseSummary {
  category: string;
  amountInr: number;
  percentage: number;
}

export interface DiseaseDiagnosis {
  id: string;
  crop: string;
  diseaseNameHi: string;
  diseaseNameEn: string;
  symptoms: string[];
  severity: "low" | "moderate" | "severe";
  chemicalRemedy: string;
  organicRemedy: string;
  icarProtocolRef: string;
}

export interface SynthesisNutrientResult {
  crop: string;
  targetYieldQtl: number;
  acres: number;
  soilStatus: "low" | "medium" | "high";
  fertilizers: {
    ureaBags: number;
    dapBags: number;
    mopBags: number;
    zincSulphateKg: number;
    sulphurBentoniteKg: number;
  };
  pureNutrientsKg: {
    nitrogen: number;
    phosphorus: number;
    potassium: number;
  };
  schedule: Array<{
    stage: string;
    timing: string;
    application: string;
    instructions: string;
  }>;
  financials: {
    estimatedInputCostInr: number;
    projectedGrossRevenueInr: number;
    projectedNetProfitInr: number;
    expectedYieldTotalQtl: number;
  };
}

// In-memory activity store with initial realistic data for Ramesh Patidar
const inMemoryActivities: FarmActivity[] = [
  {
    id: "act-1",
    plotName: "खसरा 142/2 (नहर वाला खेत)",
    activityType: "sowing",
    title: "शरबती गेहूं C-306 सीड ड्रिल द्वारा बुवाई",
    date: "2026-11-02",
    costInr: 4200,
    notes: "ट्राइकोडर्मा विरिडी से उपचारित। बीज दर 40 किग्रा/एकड़।",
    status: "completed",
  },
  {
    id: "act-2",
    plotName: "खसरा 142/2 (नहर वाला खेत)",
    activityType: "fertilizer",
    title: "बुवाई समय प्रारंभिक खाद (DAP + MOP)",
    date: "2026-11-02",
    costInr: 3900,
    notes: "बुवाई समय 1.5 बोरी DAP + 0.5 बोरी MOP प्रयोग किया।",
    status: "completed",
  },
  {
    id: "act-3",
    plotName: "खसरा 142/2 (नहर वाला खेत)",
    activityType: "irrigation",
    title: "प्रथम सिंचाई (ताज जड़ अवस्था - CRI)",
    date: "2026-11-24",
    costInr: 850,
    notes: "नहर जल + नलकूप माइक्रो-ड्रिप द्वारा सिंचाई।",
    status: "completed",
  },
  {
    id: "act-4",
    plotName: "खसरा 142/2 (नहर वाला खेत)",
    activityType: "spraying",
    title: "पर्णीय जिंक सल्फेट व खरपतवार नियंत्रण",
    date: "2026-12-05",
    costInr: 1200,
    notes: "0.5% जिंक सल्फेट + 0.25% चूना छिड़काव पीलापन रोकथाम हेतु।",
    status: "scheduled",
  },
  {
    id: "act-5",
    plotName: "खसरा 142/2 (नहर वाला खेत)",
    activityType: "irrigation",
    title: "द्वितीय सिंचाई (कल्ले फूटने की अवस्था)",
    date: "2026-12-18",
    costInr: 850,
    notes: "कल्ले विकास और पत्तियों के फैलाव हेतु महत्वपूर्ण अवस्था।",
    status: "scheduled",
  },
];

export async function getFarmManagementData(plotId?: string) {
  let plotDetails = {
    id: "01900000-0000-7000-8000-000000006001",
    plotName: "Khasra 142/2 (Nahar Wala Khet)",
    surveyNumber: "142/2",
    areaAcres: 3.8,
    soilType: "Deep Black Cotton Soil (Malwa Region)",
    irrigationSource: "Borewell + Canal Micro-Drip",
    activeCrop: "Sharbati Wheat C-306",
    sowingDate: "2026-11-02",
    cropStage: "Crown Root Initiation (Day 28)",
  };

  try {
    const res = await query<{
      id: string;
      plot_name: string;
      survey_number: string | null;
      area_acres: string | null;
      soil_type: string | null;
      irrigation_source: string | null;
    }>(
      `SELECT id, plot_name, survey_number, area_acres, soil_type, irrigation_source 
       FROM domains.farm_plots 
       LIMIT 1`
    );

    if (res.rows.length > 0) {
      const r = res.rows[0];
      plotDetails = {
        id: r.id,
        plotName: r.plot_name,
        surveyNumber: r.survey_number ?? "142/2",
        areaAcres: Number(r.area_acres ?? 3.8),
        soilType: r.soil_type ?? "Deep Black Cotton Soil",
        irrigationSource: r.irrigation_source ?? "Borewell + Canal Micro-Drip",
        activeCrop: "Sharbati Wheat C-306",
        sowingDate: "2026-11-02",
        cropStage: "Crown Root Initiation (Day 28)",
      };
    }
  } catch (err) {
    console.error("Database query fallback in getFarmManagementData:", err);
  }

  const completedActivities = inMemoryActivities.filter((a) => a.status === "completed");
  const totalExpensesInr = completedActivities.reduce((acc, curr) => acc + curr.costInr, 0);

  const expenses: ExpenseSummary[] = [
    { category: "Seeds & Nursery", amountInr: 4200, percentage: 41 },
    { category: "Fertilizers & Nutrients", amountInr: 3900, percentage: 38 },
    { category: "Irrigation & Power", amountInr: 850, percentage: 9 },
    { category: "Plant Protection & Sprays", amountInr: 1200, percentage: 12 },
  ];

  return {
    plot: plotDetails,
    activities: inMemoryActivities,
    financials: {
      totalExpensesInr,
      projectedHarvestRevenueInr: 136800, // 48 Quintals @ Rs 2,850/Qtl
      projectedNetProfitInr: 136800 - totalExpensesInr - 12000, // minus upcoming costs
      currency: "INR",
    },
    expenses,
    soilHealth: {
      organicCarbonPct: 0.62,
      availableNitrogenKgHa: 210, // Medium-Low
      availablePhosphorusKgHa: 18.5, // Medium
      availablePotassiumKgHa: 340, // High (Typical Malwa black soil)
      phLevel: 7.4,
      electricalConductivity: 0.35,
      zincPpm: 0.58, // Deficient (< 0.6 ppm)
      status: "Verified by Hatod Soil Testing Lab (KVK Indore)",
    },
  };
}

export async function logFarmActivity(activity: Omit<FarmActivity, "id">) {
  const newActivity: FarmActivity = {
    ...activity,
    id: `act-${Date.now()}`,
  };
  inMemoryActivities.unshift(newActivity);
  return newActivity;
}

// -------------------------------------------------------------
// Crop Monitoring & Diagnostic Solver
// -------------------------------------------------------------
const ICAR_DISEASE_DB: DiseaseDiagnosis[] = [
  {
    id: "dis-wheat-01",
    crop: "wheat",
    diseaseNameHi: "पीला रतुआ (पीली फफूंद)",
    diseaseNameEn: "Yellow Rust (Stripe Rust)",
    symptoms: ["yellow_stripes", "powder_on_leaves", "chlorosis", "drying_leaves"],
    severity: "severe",
    chemicalRemedy: "प्रोपिकोनाजोल 25% ईसी @ 1 मिली प्रति लीटर पानी (200 मिली 200L पानी प्रति एकड़)। शांत सुबह तुरंत छिड़काव करें।",
    organicRemedy: "खट्टी छाछ का छिड़काव (5 लीटर मथी खट्टी लस्सी + 100 ग्राम हींग 150L पानी प्रति एकड़) या ट्राइकोडर्मा विरिडी 2 किग्रा/एकड़।",
    icarProtocolRef: "ICAR-IIWBR करनाल परामर्श कोड YR-2026/04",
  },
  {
    id: "dis-wheat-02",
    crop: "wheat",
    diseaseNameHi: "दीमक एवं जड़ गलन",
    diseaseNameEn: "Termite & Root Rot",
    symptoms: ["drying_plants", "yellowing_tips", "hollow_stem", "wilting"],
    severity: "moderate",
    chemicalRemedy: "क्लोरपायरीफॉस 20% ईसी @ 1.5 लीटर प्रति एकड़ 25 किग्रा सूखी रेत में मिलाकर सिंचाई पूर्व छिड़कें।",
    organicRemedy: "नीम खली 100 किग्रा/एकड़ या मेटाराइजियम एनीसोप्ली बायो-कीटनाशक 2.5 किग्रा/एकड़ सिंचाई जल के साथ दें।",
    icarProtocolRef: "केवीके इंदौर कीट प्रबंधन अनुसूची 2026",
  },
  {
    id: "dis-chana-01",
    crop: "chana",
    diseaseNameHi: "उकठा रोग (विल्ट)",
    diseaseNameEn: "Fusarium Wilt",
    symptoms: ["sudden_wilting", "drooping_branches", "dark_root_vascular"],
    severity: "severe",
    chemicalRemedy: "कार्बेंडाजिम 50% डब्ल्यूपी @ 2 ग्राम प्रति लीटर पानी से पौधों की जड़ों के पास ड्रेन्चिंग करें।",
    organicRemedy: "ट्राइकोडर्मा हारजिएनम 5 किग्रा को 500 किग्रा गोबर खाद में मिलाकर बुवाई पूर्व प्रति एकड़ बुरकाव करें।",
    icarProtocolRef: "ICAR-IIPR कानपुर दलहन सुरक्षा निर्देशिका",
  },
  {
    id: "dis-garlic-01",
    crop: "garlic",
    diseaseNameHi: "बैंगनी धब्बा व थ्रिप्स कीट",
    diseaseNameEn: "Purple Blotch & Thrips Infestation",
    symptoms: ["purple_spots", "curled_leaf_tips", "silvering_leaves"],
    severity: "moderate",
    chemicalRemedy: "फिप्रोनिल 5% एससी (2 मिली/ली) + मैंकोजेब 75% डब्ल्यूपी (2.5 ग्राम/ली) चिपकाने वाले तत्व के साथ।",
    organicRemedy: "5% नीम बीज अर्क (एनएसकेई) या अग्नियास्त्र 5 लीटर प्रति 150 लीटर पानी का छिड़काव।",
    icarProtocolRef: "DOGR राजगुरुनगर लहसुन प्रोटोकॉल 2026",
  },
  {
    id: "dis-wheat-deficiency-01",
    crop: "wheat",
    diseaseNameHi: "जिंक एवं नत्रजन की कमी (खैरा विकार)",
    diseaseNameEn: "Zinc & Nitrogen Deficiency",
    symptoms: ["yellow_leaves", "stunted_growth", "delayed_tillering"],
    severity: "low",
    chemicalRemedy: "0.5% जिंक सल्फेट हेप्टाहाइड्रेट (5 ग्राम/ली) + 2% यूरिया (20 ग्राम/ली) 150 लीटर पानी में मिलाकर प्रति एकड़ छिड़काव।",
    organicRemedy: "संवर्धित जीवामृत 10% घोल या वर्मीवॉश 50 लीटर प्रति एकड़ का पर्णीय छिड़काव करें।",
    icarProtocolRef: "जेएनकेवीवी जबलपुर शस्य विज्ञान निर्देशिका",
  },
];

export async function getCropMonitoringData(crop: string = "wheat", selectedSymptoms: string[] = []) {
  const normalizedCrop = crop.toLowerCase().trim();

  // Matched diagnoses based on symptoms
  let matchedDiagnoses = ICAR_DISEASE_DB.filter((d) => d.crop === normalizedCrop);
  if (selectedSymptoms.length > 0) {
    matchedDiagnoses = matchedDiagnoses.filter((d) =>
      d.symptoms.some((s) => selectedSymptoms.includes(s))
    );
  }

  // Canopy telemetry data based on current Malwa weather & crop cycle
  const telemetry = {
    crop: "शरबती गेहूं C-306",
    daysAfterSowing: 28,
    growthStage: "ताज जड़ अवस्था (CRI)",
    stageProgressPct: 35,
    estimatedHarvestDate: "2027-03-25",
    canopyVegetationIndexNdvi: 0.72,
    canopyStatus: "उत्कृष्ट विकास",
    canopyTempDepressionC: -2.8,
    soilMoistureStatus: "पर्याप्त नमी (68%)",
    stressRisk: "निम्न",
    nextCriticalMilestone: {
      stage: "सक्रिय कल्ले फूटना व द्वितीयक जड़ विकास",
      expectedDate: "2026-12-10",
      requiredAction: "प्रति एकड़ 30 किग्रा यूरिया टॉप ड्रेसिंग व हल्की सिंचाई करें",
    },
    sensorReadings: [
      { name: "पत्ती गीलापन", value: "3.2 घंटे/दिन", status: "safe" },
      { name: "वाष्प दाब घाटा (VPD)", value: "1.1 kPa", status: "optimal" },
      { name: "जड़ क्षेत्र तापमान", value: "21.4°C", status: "optimal" },
      { name: "सौर विकिरण", value: "18.4 MJ/m²", status: "high" },
    ],
  };

  return {
    telemetry,
    availableSymptoms: [
      { id: "yellow_leaves", label: "पत्तियां पीली पड़ना" },
      { id: "yellow_stripes", label: "पत्तियों पर पीली धारियां" },
      { id: "powder_on_leaves", label: "पत्तियों पर पीला पाउडर" },
      { id: "stunted_growth", label: "बढ़वार रुकना" },
      { id: "drying_plants", label: "पौधों का सूखना" },
      { id: "curled_leaf_tips", label: "पत्तियों का मुड़ना" },
      { id: "purple_spots", label: "बैंगनी या कत्थई धब्बे" },
    ],
    diagnoses: matchedDiagnoses.length > 0 ? matchedDiagnoses : [ICAR_DISEASE_DB[0]],
  };
}

// -------------------------------------------------------------
// Scientific Crop Synthesis Engine
// -------------------------------------------------------------
export function calculateCropSynthesis(
  crop: string = "wheat",
  targetYieldQtlPerAcre: number = 20,
  acres: number = 3.8,
  soilStatus: "low" | "medium" | "high" = "medium"
): SynthesisNutrientResult {
  const normalizedCrop = crop.toLowerCase();

  // Nutrient uptake coefficients (kg N, P2O5, K2O needed per Quintal grain produced)
  let nPerQtl = 2.5; // Wheat: ~2.5 kg N per Quintal
  let pPerQtl = 0.85; // ~0.85 kg P2O5 per Quintal
  let kPerQtl = 1.6; // ~1.6 kg K2O per Quintal
  let cropPricePerQtl = 2850;

  if (normalizedCrop === "soybean") {
    nPerQtl = 1.2; // Soybean fixes its own atmospheric nitrogen
    pPerQtl = 1.1;
    kPerQtl = 1.8;
    cropPricePerQtl = 4620;
  } else if (normalizedCrop === "chana") {
    nPerQtl = 0.9;
    pPerQtl = 1.0;
    kPerQtl = 1.5;
    cropPricePerQtl = 5850;
  } else if (normalizedCrop === "garlic") {
    nPerQtl = 3.2;
    pPerQtl = 1.4;
    kPerQtl = 2.8;
    cropPricePerQtl = 12400;
  }

  // Soil fertility correction factors
  let fertilityFactor = 1.0;
  if (soilStatus === "low") fertilityFactor = 1.25;
  if (soilStatus === "high") fertilityFactor = 0.8;

  // Total pure nutrient requirement per acre
  const pureNitrogenPerAcre = targetYieldQtlPerAcre * nPerQtl * fertilityFactor;
  const purePhosphorusPerAcre = targetYieldQtlPerAcre * pPerQtl * fertilityFactor;
  const purePotassiumPerAcre = targetYieldQtlPerAcre * kPerQtl * fertilityFactor;

  // Commercial bag conversions (50kg bag)
  // DAP (18% N, 46% P2O5)
  const dapKgPerAcre = (purePhosphorusPerAcre / 0.46);
  const dapBagsPerAcre = dapKgPerAcre / 50;

  // Nitrogen supplied by DAP
  const nitrogenFromDapPerAcre = dapKgPerAcre * 0.18;
  const remainingNitrogenPerAcre = Math.max(0, pureNitrogenPerAcre - nitrogenFromDapPerAcre);

  // Urea (46% N)
  const ureaKgPerAcre = remainingNitrogenPerAcre / 0.46;
  const ureaBagsPerAcre = ureaKgPerAcre / 50;

  // MOP (60% K2O)
  const mopKgPerAcre = (purePotassiumPerAcre / 0.60);
  const mopBagsPerAcre = mopKgPerAcre / 50;

  // Total for entire acreage
  const totalUreaBags = Math.round(ureaBagsPerAcre * acres * 10) / 10;
  const totalDapBags = Math.round(dapBagsPerAcre * acres * 10) / 10;
  const totalMopBags = Math.round(mopBagsPerAcre * acres * 10) / 10;
  const zincSulphateTotalKg = Math.round(10 * acres); // 10 kg/acre
  const sulphurBentoniteTotalKg = Math.round(15 * acres); // 15 kg/acre

  // Estimated costs
  // Govt subsidized prices: Urea ~ ₹266/bag, DAP ~ ₹1350/bag, MOP ~ ₹1700/bag
  const ureaCost = totalUreaBags * 266;
  const dapCost = totalDapBags * 1350;
  const mopCost = totalMopBags * 1700;
  const micronutrientsCost = zincSulphateTotalKg * 65 + sulphurBentoniteTotalKg * 35;
  const seedAndLaborCost = acres * 3500;
  const totalInputCost = Math.round(ureaCost + dapCost + mopCost + micronutrientsCost + seedAndLaborCost);

  const totalHarvestQtl = Math.round(targetYieldQtlPerAcre * acres * 10) / 10;
  const projectedGross = Math.round(totalHarvestQtl * cropPricePerQtl);
  const projectedNet = projectedGross - totalInputCost;

  return {
    crop: normalizedCrop.toUpperCase(),
    targetYieldQtl: targetYieldQtlPerAcre,
    acres,
    soilStatus,
    fertilizers: {
      ureaBags: totalUreaBags,
      dapBags: totalDapBags,
      mopBags: totalMopBags,
      zincSulphateKg: zincSulphateTotalKg,
      sulphurBentoniteKg: sulphurBentoniteTotalKg,
    },
    pureNutrientsKg: {
      nitrogen: Math.round(pureNitrogenPerAcre * acres),
      phosphorus: Math.round(purePhosphorusPerAcre * acres),
      potassium: Math.round(purePotassiumPerAcre * acres),
    },
    schedule: [
      {
        stage: "बुवाई के समय (प्रारंभिक खाद)",
        timing: "बुवाई के समय (बीज से 5 सेमी नीचे ड्रिल द्वारा)",
        application: `पूरा डीएपी (${totalDapBags} बोरी) + पूरा पोटाश (${totalMopBags} बोरी) + 1/3 यूरिया (${Math.round(totalUreaBags * 0.33 * 10) / 10} बोरी) + सल्फर (${sulphurBentoniteTotalKg} किग्रा)`,
        instructions: "जिंक को सीधे डीएपी के साथ न मिलाएं; अघुलनशील जिंक फॉस्फेट बनने से रोकने हेतु अलग डालें।",
      },
      {
        stage: "प्रथम सिंचाई (ताज जड़ अवस्था)",
        timing: "बुवाई के 20-25 दिन बाद (प्रथम सिंचाई के साथ)",
        application: `1/3 यूरिया (${Math.round(totalUreaBags * 0.33 * 10) / 10} बोरी) + जिंक सल्फेट (${zincSulphateTotalKg} किग्रा)`,
        instructions: "सिंचाई के बाद इष्टतम नमी रहने पर पूरे खेत में समान रूप से बुरकाव करें।",
      },
      {
        stage: "द्वितीय सिंचाई (कल्ले फूटने की अवस्था)",
        timing: "बुवाई के 40-45 दिन बाद (द्वितीय सिंचाई के साथ)",
        application: `शेष 1/3 यूरिया (${Math.round(totalUreaBags * 0.34 * 10) / 10} बोरी)`,
        instructions: "दोपहर बाद प्रयोग करें। झंडा पत्ती का आकार और बालियों में दानों की संख्या बढ़ाता है।",
      },
    ],
    financials: {
      estimatedInputCostInr: totalInputCost,
      projectedGrossRevenueInr: projectedGross,
      projectedNetProfitInr: projectedNet,
      expectedYieldTotalQtl: totalHarvestQtl,
    },
  };
}
