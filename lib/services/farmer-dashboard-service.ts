import { query } from "@/lib/db";

export interface DashboardTelemetry {
  role: string;
  user: { name: string; location: string; verified: boolean };
  weather: {
    tempC: number;
    condition: string;
    humidity: number;
    rainChancePct: number;
  };
  metrics: Array<{ label: string; value: string; hint: string }>;
  nextBestAction: { title: string; subtitle: string; actionType: string };
  alerts: Array<{ id: string; severity: string; text: string }>;
}

export async function fetchDashboardData(
  role: string = "farmer"
): Promise<DashboardTelemetry> {
  const plotsRes = await query<{ count: string }>(
    "SELECT count(*) FROM domains.farm_plots"
  );
  const produceRes = await query<{ count: string }>(
    "SELECT count(*) FROM domains.agricultural_produce"
  );
  const plotsCount = Number(plotsRes.rows[0]?.count ?? 0);
  const produceCount = Number(produceRes.rows[0]?.count ?? 0);

  if (role === "tribal") {
    return {
      role: "tribal",
      user: { name: "मांगीलाल मरावी", location: "मंडला, म.प्र.", verified: true },
      weather: { tempC: 27, condition: "आंशिक बादल", humidity: 55, rainChancePct: 10 },
      metrics: [
        { label: "वन धन केंद्र", value: "नर्मदा वीडीवीके", hint: "320 सदस्य" },
        { label: "सक्रिय उपज", value: "जंगली शहद", hint: "प्रमुख मौसम" },
        { label: "एमएफपी ट्राइफेड मूल्य", value: "+14%", hint: "न्यूनतम मूल्य से अधिक" },
      ],
      nextBestAction: {
        title: "छायादार सुखाया महुआ बैच जमा करें",
        subtitle: "ग्रेड-A तौल हेतु नर्मदा संग्रहण केंद्र शाम 4 बजे तक खुला है।",
        actionType: "submit_harvest",
      },
      alerts: [
        { id: "t-1", severity: "info", text: "मंडला जिले में ट्राइफेड ने महुआ एमएसपी संशोधित कर ₹35/किग्रा किया।" },
      ],
    };
  }

  if (role === "agritech") {
    return {
      role: "agritech",
      user: { name: "विक्रम सिंह", location: "हातोद, इंदौर", verified: true },
      weather: { tempC: 28, condition: "साफ मौसम", humidity: 48, rainChancePct: 0 },
      metrics: [
        { label: "सीएचसी बेड़ा", value: "3 इकाइयां", hint: "ट्रैक्टर, ड्रोन, थ्रेशर" },
        { label: "सक्रिय बुकिंग", value: "4 आज", hint: "28 एकड़ कतारबद्ध" },
        { label: "दैनिक आय", value: "₹14,200", hint: "यूपीआई द्वारा प्राप्त" },
      ],
      nextBestAction: {
        title: "धार रोड हेतु एग्रास ड्रोन रवाना करें",
        subtitle: "12 एकड़ हेतु नैनो-यूरिया पर्णीय छिड़काव दोपहर 03:30 बजे निर्धारित।",
        actionType: "dispatch_asset",
      },
      alerts: [
        { id: "a-1", severity: "warning", text: "40 कार्य घंटों के बाद थ्रेशर का रखरखाव परीक्षण देय है।" },
      ],
    };
  }

  if (role === "msme") {
    return {
      role: "msme",
      user: { name: "राधा बाई पाटीदार", location: "सांवेर, इंदौर", verified: true },
      weather: { tempC: 28, condition: "साफ मौसम", humidity: 48, rainChancePct: 0 },
      metrics: [
        { label: "स्टोर ऑर्डर", value: "18 ऑर्डर", hint: "कोल्ड-प्रेस तेल" },
        { label: "उपलब्ध स्टॉक", value: "420 लीटर", hint: "सरसों व मूंगफली" },
        { label: "एफएसएसएआई स्थिति", value: "सक्रिय", hint: "पंजीकरण #2142201000045" },
      ],
      nextBestAction: {
        title: "थोक कंसाइनमेंट रवाना करें",
        subtitle: "इंदौर खुदरा नेटवर्क हेतु 50 पेटी कोल्ड-प्रेस्ड सरसों तेल।",
        actionType: "ship_consignment",
      },
      alerts: [
        { id: "m-1", severity: "info", text: "सरकारी एमएसएमई क्लस्टर सब्सिडी विंडो 15 दिसंबर तक खुली है।" },
      ],
    };
  }

  if (role === "skill") {
    return {
      role: "skill",
      user: { name: "सुनील शर्मा", location: "देपालपुर, इंदौर", verified: true },
      weather: { tempC: 28, condition: "साफ मौसम", humidity: 48, rainChancePct: 0 },
      metrics: [
        { label: "सेवा अनुरोध", value: "3 लंबित", hint: "सोलर पंप" },
        { label: "सत्यापित रेटिंग", value: "4.9 / 5.0", hint: "42 समीक्षाएं" },
        { label: "साप्ताहिक भुगतान", value: "₹8,600", hint: "सीधे बैंक खाते में" },
      ],
      nextBestAction: {
        title: "सोलर पंप इन्वर्टर सेवा हेतु जाएं",
        subtitle: "किसान दिनेश वर्मा, बेटमा गांव - वीएफडी त्रुटि कोड E-04।",
        actionType: "start_repair",
      },
      alerts: [
        { id: "s-1", severity: "info", text: "म.प्र. ऊर्जा विकास निगम नवीनीकरण प्रमाणन ऑनलाइन उपलब्ध।" },
      ],
    };
  }

  // Default: Farmer Role
  return {
    role: "farmer",
    user: { name: "रामेश पाटीदार", location: "हातोद, इंदौर", verified: true },
    weather: { tempC: 28, condition: "धूप", humidity: 45, rainChancePct: 0 },
    metrics: [
      { label: "कुल भूमि", value: "3.80 एकड़", hint: "खसरा 142/2" },
      { label: "सक्रिय खेत", value: `${plotsCount || 2} पंजीकृत`, hint: "काली मिट्टी" },
      { label: "सक्रिय सूचियां", value: `${produceCount || 5} सूचीबद्ध`, hint: "मंडी संबद्ध" },
    ],
    nextBestAction: {
      title: "शरबती गेहूं हेतु द्वितीय सिंचाई करें",
      subtitle: "ताज जड़ अवस्था (दिन 22)। दोपहर 04:00 बजे से पूर्व करें।",
      actionType: "irrigation_advisory",
    },
    alerts: [
      { id: "f-1", severity: "info", text: "इंदौर मंडी में गेहूं का भाव ₹2,850/क्विंटल पहुंचा, जो एमएसपी से अधिक है।" },
      { id: "f-2", severity: "warning", text: "देवास नहर चक्र का पानी शुक्रवार सुबह खुलना निर्धारित है।" },
    ],
  };
}
