import { query } from "@/lib/db";

export interface AssetRecord {
  id: string;
  type: "plot" | "forest_zone" | "equipment" | "enterprise_facility";
  title: string;
  codeOrSurvey: string;
  areaOrSpec: string;
  detail: string;
  badge: string;
  status: string;
}

export async function fetchPlotsAndAssets(role: string = "farmer"): Promise<{
  assets: AssetRecord[];
  timeline: Array<{ stage: string; daysAgo: string; completed: boolean; current: boolean }>;
}> {
  if (role === "agritech") {
    const eqRes = await query<{
      id: string;
      equipment_name: string;
      equipment_type: string;
      hourly_rate_inr: string | null;
      availability_status: string;
    }>(
      `SELECT id, equipment_name, equipment_type, hourly_rate_inr, availability_status 
       FROM domains.agri_equipment`
    );
    const assets: AssetRecord[] = eqRes.rows.map((r) => ({
      id: r.id,
      type: "equipment",
      title: r.equipment_name,
      codeOrSurvey: `TYPE: ${r.equipment_type.toUpperCase()}`,
      areaOrSpec: `Rs ${r.hourly_rate_inr ?? "650"}/hr`,
      detail: "Hatod Custom Hiring Fleet",
      badge: r.availability_status === "available" ? "Ready for Dispatch" : "In Maintenance",
      status: r.availability_status,
    }));
    return {
      assets,
      timeline: [
        { stage: "Fleet Inspection", daysAgo: "Day 1", completed: true, current: false },
        { stage: "Fuel & Lubricant Refill", daysAgo: "Day 3", completed: true, current: false },
        { stage: "Active Booking Deployments", daysAgo: "Today", completed: false, current: true },
        { stage: "Evening Telemetry Log", daysAgo: "Pending", completed: false, current: false },
      ],
    };
  }

  // Default: Farmer Plots
  const plotRes = await query<{
    id: string;
    plot_name: string;
    survey_number: string | null;
    area_acres: string | null;
    soil_type: string | null;
    irrigation_source: string | null;
  }>(
    `SELECT id, plot_name, survey_number, area_acres, soil_type, irrigation_source 
     FROM domains.farm_plots LIMIT 5`
  );

  const assets: AssetRecord[] = plotRes.rows.map((p) => ({
    id: p.id,
    type: "plot",
    title: p.plot_name,
    codeOrSurvey: `खसरा: ${p.survey_number ?? "142/2"}`,
    areaOrSpec: `${p.area_acres ?? "3.80"} एकड़`,
    detail: `${p.soil_type ?? "काली मिट्टी"} • ${p.irrigation_source ?? "माइक्रो-ड्रिप"}`,
    badge: "भूलेख सत्यापित",
    status: "active",
  }));

  return {
    assets: assets.length > 0 ? assets : [
      {
        id: "default-plot",
        type: "plot",
        title: "खसरा 142/2 (नहर वाला खेत)",
        codeOrSurvey: "खसरा: 142/2",
        areaOrSpec: "3.80 एकड़",
        detail: "गहरी काली कपासी मिट्टी • नलकूप व नहर ड्रिप",
        badge: "भूलेख सत्यापित",
        status: "active",
      },
    ],
    timeline: [
      { stage: "खेत की जुताई व रोटावेटर", daysAgo: "दिन 0", completed: true, current: false },
      { stage: "प्रमाणित बीज बुवाई (C-306)", daysAgo: "दिन 7", completed: true, current: false },
      { stage: "प्रथम सिंचाई व जीवामृत छिड़काव", daysAgo: "दिन 21", completed: true, current: false },
      { stage: "वानस्पतिक बढ़वार व कल्ले फूटना", daysAgo: "दिन 45", completed: false, current: true },
      { stage: "झंडा पत्ती व बाली निकलना", daysAgo: "दिन 75", completed: false, current: false },
      { stage: "फसल कटाई व मंडी प्रेषण", daysAgo: "दिन 115", completed: false, current: false },
    ],
  };
}

export async function fetchCommunityNetworks(): Promise<{
  fpo: { name: string; members: number; registration: string; services: string[] };
  supportContacts: Array<{ title: string; person: string; phone: string; role: string }>;
}> {
  return {
    fpo: {
      name: "मालवा कृषि प्रोड्यूसर कंपनी लिमिटेड",
      members: 840,
      registration: "U01100MP2022PTC061245",
      services: [
        "थोक उर्वरक खरीद (-12% छूट)",
        "मंडी सीधी ट्रक लोडिंग",
        "मृदा स्वास्थ्य परीक्षण प्रयोगशाला (हातोद)",
        "कस्टम हायरिंग सेंटर यंत्रीकरण",
      ],
    },
    supportContacts: [
      { title: "कृषि विज्ञान केंद्र (KVK)", person: "डॉ. अरविंद श्रीवास्तव", phone: "+91-731-2527501", role: "मुख्य कृषि वैज्ञानिक" },
      { title: "मालवा एफपीओ प्रबंधक", person: "गोपाल पाटीदार", phone: "+91-9826011223", role: "खरीद प्रभारी" },
      { title: "वन धन केंद्र", person: "सुरेश टेकाम", phone: "+91-7642-251204", role: "लघु वनोपज अधिकारी" },
    ],
  };
}
