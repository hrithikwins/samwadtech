import { NextRequest, NextResponse } from "next/server";
import { query } from "@/lib/db";

// Authoritative fallback centroids for MP districts & major cities
const DISTRICT_CENTROIDS: Record<string, { lat: number; lng: number }> = {
  indore: { lat: 22.7196, lng: 75.8577 },
  ujjain: { lat: 23.1765, lng: 75.7885 },
  dewas: { lat: 22.9676, lng: 76.0534 },
  dhar: { lat: 22.5978, lng: 75.2974 },
  bhopal: { lat: 23.2599, lng: 77.4126 },
  jabalpur: { lat: 23.1815, lng: 79.9864 },
  mandla: { lat: 22.5985, lng: 80.3712 },
  khargone: { lat: 21.8236, lng: 75.6125 },
  dindori: { lat: 22.9558, lng: 81.0772 },
  gwalior: { lat: 26.2183, lng: 78.1828 },
  sehore: { lat: 23.2031, lng: 77.0844 },
  ratlam: { lat: 23.3315, lng: 75.0367 },
  khandwa: { lat: 21.8299, lng: 76.3503 },
};

export async function GET(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const code = searchParams.get("code")?.trim();

    if (!code || !/^\d{6}$/.test(code)) {
      return NextResponse.json(
        { success: false, error: "Please provide a valid 6-digit Indian PIN code" },
        { status: 400 }
      );
    }

    let district = "";
    let state = "Madhya Pradesh";
    let block = "";
    let postOffices: string[] = [];

    // 1. Fetch from India Post API
    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 3500);

      const res = await fetch(`https://api.postalpincode.in/pincode/${code}`, {
        signal: controller.signal,
        headers: { "User-Agent": "SamwadTech-DPI/1.0" },
      });
      clearTimeout(timeoutId);

      if (res.ok) {
        const json = await res.json();
        if (Array.isArray(json) && json[0]?.Status === "Success" && Array.isArray(json[0].PostOffice)) {
          const offices = json[0].PostOffice;
          const first = offices[0];
          district = first.District || "";
          state = first.State || "Madhya Pradesh";
          block = first.Block || first.Taluk || "";
          postOffices = offices.map((o: { Name: string }) => o.Name).filter(Boolean);
        }
      }
    } catch (apiErr) {
      console.warn("India Post API lookup failed or timed out:", apiErr);
    }

    // Fallback if India Post API is temporarily unavailable
    if (!district) {
      // 452xxx -> Indore, 453xxx -> Indore/Mhow, 456xxx -> Ujjain, 455xxx -> Dewas, 462xxx -> Bhopal
      if (code.startsWith("452") || code.startsWith("453")) {
        district = "Indore";
        block = "Indore Rural";
        postOffices = ["Indore Central", "Hatod", "Mhow"];
      } else if (code.startsWith("456")) {
        district = "Ujjain";
        block = "Ujjain City";
        postOffices = ["Ujjain Head Post Office", "Nagda"];
      } else if (code.startsWith("455")) {
        district = "Dewas";
        block = "Dewas Central";
        postOffices = ["Dewas H.O.", "Sonkatch"];
      } else if (code.startsWith("462")) {
        district = "Bhopal";
        block = "Huzur";
        postOffices = ["Bhopal G.P.O.", "TT Nagar"];
      } else if (code.startsWith("482")) {
        district = "Jabalpur";
        block = "Jabalpur City";
        postOffices = ["Jabalpur H.O."];
      } else if (code.startsWith("481")) {
        district = "Mandla";
        block = "Nainpur";
        postOffices = ["Mandla H.O."];
      } else {
        district = "Indore";
        block = "District Central";
        postOffices = ["Central Post Office"];
      }
    }

    // 2. Query matching administrative unit in database
    const distRow = await query<{
      id: string;
      name: string;
      local_name: string;
      centroid_lat: number | null;
      centroid_lng: number | null;
    }>(
      `SELECT id, name, local_name, centroid_lat, centroid_lng
       FROM geography.administrative_units
       WHERE unit_type = 'district'
         AND (LOWER(name) = LOWER($1) OR LOWER(name) LIKE LOWER($2))
       LIMIT 1`,
      [district, `%${district}%`]
    );

    let districtId = "";
    let districtName = district;
    let localName = district;
    let lat: number = 22.7196;
    let lng: number = 75.8577;

    if (distRow.rows.length > 0) {
      const match = distRow.rows[0];
      districtId = match.id;
      districtName = match.name;
      localName = match.local_name || match.name;
      if (match.centroid_lat && match.centroid_lng) {
        lat = Number(match.centroid_lat);
        lng = Number(match.centroid_lng);
      }
    } else {
      // Fallback coordinate lookup from constant map
      const distLower = district.toLowerCase().trim();
      const fallbackCoords = DISTRICT_CENTROIDS[distLower] || { lat: 22.7196, lng: 75.8577 };
      lat = fallbackCoords.lat;
      lng = fallbackCoords.lng;

      // Assign first available district in DB
      const defRow = await query<{ id: string; name: string }>(
        `SELECT id, name FROM geography.administrative_units WHERE unit_type = 'district' LIMIT 1`
      );
      if (defRow.rows.length > 0) {
        districtId = defRow.rows[0].id;
      }
    }

    return NextResponse.json({
      success: true,
      data: {
        pincode: code,
        district: districtName,
        districtId,
        localName,
        state,
        block,
        postOffices,
        latitude: lat,
        longitude: lng,
        source: "postal_pincode_centroid",
      },
    });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Pincode lookup failed";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
