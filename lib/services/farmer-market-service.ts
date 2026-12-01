import { query } from "@/lib/db";

export interface MarketItem {
  id: string;
  category: "crop" | "forest" | "equipment" | "msme" | "skill";
  title: string;
  subtitle: string;
  priceDisplay: string;
  benchmarkPrice?: string;
  parityStatus?: "above_msp" | "at_msp" | "fixed_rate";
  location: string;
  availableQuantity?: string;
  isOrganic?: boolean;
}

export async function fetchMarketData(): Promise<{
  mandiTicker: Array<{ commodity: string; modalPrice: number; msp: number; mandi: string }>;
  items: MarketItem[];
}> {
  const produceRes = await query<{
    id: string;
    produce_name: string;
    variety: string | null;
    grade: string | null;
    is_organic: boolean;
    unit: string;
    available_quantity: string;
  }>(
    `SELECT id, produce_name, variety, grade, is_organic, unit, available_quantity 
     FROM domains.agricultural_produce 
     ORDER BY created_at DESC LIMIT 10`
  );

  const equipmentRes = await query<{
    id: string;
    equipment_name: string;
    equipment_type: string;
    hourly_rate_inr: string | null;
  }>(
    `SELECT id, equipment_name, equipment_type, hourly_rate_inr 
     FROM domains.agri_equipment 
     WHERE availability_status = 'available' LIMIT 5`
  );

  const items: MarketItem[] = [];

  for (const row of produceRes.rows) {
    const isForest = row.produce_name.toLowerCase().includes("honey") || 
                    row.produce_name.toLowerCase().includes("mahua");
    items.push({
      id: row.id,
      category: isForest ? "forest" : "crop",
      title: row.produce_name,
      subtitle: `${row.variety ?? "मानक"} • ${row.grade ?? "ग्रेड-A"}`,
      priceDisplay: isForest ? "₹380 / किग्रा" : "₹2,850 / क्विंटल",
      benchmarkPrice: isForest ? "ट्राइफेड एमएसपी: ₹300 / किग्रा" : "सरकारी एमएसपी: ₹2,275 / क्विंटल",
      parityStatus: "above_msp",
      location: isForest ? "मंडला वीडीवीके संग्रहण केंद्र" : "हातोद, इंदौर मंडी",
      availableQuantity: `${row.available_quantity} ${row.unit}`,
      isOrganic: row.is_organic,
    });
  }

  for (const eq of equipmentRes.rows) {
    items.push({
      id: eq.id,
      category: "equipment",
      title: eq.equipment_name,
      subtitle: `यांत्रिकीकृत किराया • प्रकार: ${eq.equipment_type}`,
      priceDisplay: `₹${eq.hourly_rate_inr ?? "650"} / घंटा`,
      benchmarkPrice: "सीएचसी रियायती दर",
      parityStatus: "fixed_rate",
      location: "हातोद कस्टम हायरिंग सेंटर (5 किमी दायरा)",
      availableQuantity: "1 इकाई उपलब्ध",
    });
  }

  // MSME & Skill offerings
  items.push(
    {
      id: "msme-1",
      category: "msme",
      title: "कच्ची घानी शुद्ध सरसों तेल",
      subtitle: "कोल्ड-प्रेस्ड • शून्य परिरक्षक",
      priceDisplay: "₹175 / लीटर",
      benchmarkPrice: "15L थोक पैक: ₹2,400",
      parityStatus: "fixed_rate",
      location: "मालवा ग्रामीण तेल उद्योग, सांवेर",
      availableQuantity: "420 लीटर स्टॉक",
    },
    {
      id: "skill-1",
      category: "skill",
      title: "सोलर पंप व वीएफडी ड्राइव सर्विसिंग",
      subtitle: "प्रमाणित तकनीशियन • 3-बिंदु परीक्षण",
      priceDisplay: "₹450 / निरीक्षण",
      benchmarkPrice: "पुर्जे का मूल्य वास्तविक देय",
      parityStatus: "fixed_rate",
      location: "देपालपुर व बेटमा क्लस्टर",
      availableQuantity: "2 घंटे में ऑन-कॉल",
    }
  );

  return {
    mandiTicker: [
      { commodity: "शरबती गेहूं", modalPrice: 2850, msp: 2275, mandi: "इंदौर मंडी" },
      { commodity: "पीला सोयाबीन", modalPrice: 4620, msp: 4600, mandi: "देवास मंडी" },
      { commodity: "देसी चना", modalPrice: 5850, msp: 5440, mandi: "उज्जैन मंडी" },
      { commodity: "आमलेट लहसुन", modalPrice: 12400, msp: 9500, mandi: "मंदसौर मंडी" },
    ],
    items,
  };
}

export async function createProduceListing(payload: {
  produceName: string;
  variety?: string;
  grade?: string;
  unit: string;
  quantity: number;
  isOrganic?: boolean;
}): Promise<{ success: boolean; id: string }> {
  const insertRes = await query<{ id: string }>(
    `INSERT INTO domains.agricultural_produce 
     (produce_name, variety, grade, is_organic, unit, available_quantity)
     VALUES ($1, $2, $3, $4, $5, $6)
     RETURNING id`,
    [
      payload.produceName,
      payload.variety ?? "Standard",
      payload.grade ?? "Grade A",
      Boolean(payload.isOrganic),
      payload.unit,
      payload.quantity,
    ]
  );

  return {
    success: true,
    id: insertRes.rows[0]?.id ?? "created",
  };
}
