import crypto from "crypto";
import { pool, query } from "@/lib/db";
import { type ActiveSession } from "@/lib/auth";

export interface OnboardingMeta {
  districts: Array<{ id: string; name: string; local_name: string; unit_type: string }>;
  institutions: Array<{ id: string; name: string; code: string; type: string }>;
  programmes: Array<{ id: string; institution_id: string; name: string; code: string; degree_level: string }>;
  crops: Array<{ id: string; name: string; category: string }>;
  forestProduce: Array<{ id: string; name: string; category: string }>;
  creatorTypes: string[];
  ambassadorCategories: string[];
}

export interface OnboardingPayload {
  roleCode:
    | "farmer"
    | "student"
    | "influencer"
    | "tribal_producer"
    | "msme_maker"
    | "skill_technician"
    | "community_volunteer";
  fullName: string;
  phone: string;
  email: string;
  districtId: string;
  bio?: string;
  preferredLanguage?: string;

  // Role: Farmer
  farmerCategory?: "small" | "marginal" | "semi_medium" | "medium" | "large" | "landless_tenant";
  totalLandAcres?: number;
  irrigationAccess?: boolean;
  kccHolder?: boolean;
  primaryCropsSummary?: string;
  surveyNumber?: string;
  plotName?: string;

  // Role: Student
  institutionId?: string;
  programmeId?: string;
  enrolmentNumber?: string;
  currentSemester?: number;
  graduationYear?: number;
  careerInterests?: string[];
  interestedInRuralCredits?: boolean;

  // Role: Influencer / Creator
  creatorType?: "video_creator" | "photographer" | "journalist" | "writer" | "folk_artist" | "podcaster" | "multimedia";
  displayHandle?: string;
  primaryPlatform?: "youtube" | "instagram" | "x" | "facebook" | "whatsapp_channel";
  platformHandle?: string;
  followerCount?: number;
  ambassadorCategory?: "district" | "cultural" | "youth" | "agriculture" | "enterprise" | "environment";

  // Role: Tribal Producer
  selectedProduce?: string[];
  vdvkName?: string;
  fraPermitNumber?: string;

  // Role: MSME Maker
  enterpriseName?: string;
  enterpriseKind?: "msme" | "artisan_enterprise" | "producer_enterprise";
  productsSummary?: string;
  udyamRegistration?: string;

  // Role: Skill Technician
  tradeSkill?: string;
  certifiedTrade?: string;
  hourlyRateInr?: number;

  // Role: Community Volunteer
  communityFocus?: string;

  // Postal & Geolocation Telemetry
  pincode?: string;
  blockName?: string;
  postOffice?: string;
  stateName?: string;
  latitude?: number;
  longitude?: number;
  accuracyMeters?: number;
  sourceName?: string;

  // Device Telemetry
  deviceInfo?: {
    deviceName?: string;
    userAgent?: string;
    screenResolution?: string;
    platform?: string;
    ipAddress?: string;
  };
}

export interface OnboardingResult {
  userId: string;
  publicCode: string;
  fullName: string;
  roleCode: string;
  roleName: string;
  roleFamily: string;
  districtName: string;
  participantClassification: string;
  verifiedAt: string;
  pincode?: string;
  blockName?: string;
  latitude?: number;
  longitude?: number;
  deviceName?: string;
  session: ActiveSession;
}

/** Retrieve dynamic lookup lists for frontend onboarding form. */
export async function getOnboardingMeta(): Promise<OnboardingMeta> {
  const [districtsRes, instRes, progRes, cropsRes, forestRes] = await Promise.all([
    query<{ id: string; name: string; local_name: string; unit_type: string }>(
      `SELECT id, name, COALESCE(local_name, name) as local_name, unit_type
       FROM geography.administrative_units
       WHERE unit_type = 'district' AND is_active = true
       ORDER BY name ASC`
    ),
    query<{ id: string; name: string; code: string; type: string }>(
      `SELECT o.id, o.name, o.public_code as code, d.institution_type as type
       FROM organisations.organisations o
       JOIN education.institution_details d ON d.organisation_id = o.id
       WHERE o.organisation_status = 'active'
       ORDER BY o.name ASC`
    ),
    query<{ id: string; institution_id: string; name: string; code: string; degree_level: string }>(
      `SELECT id, institution_organisation_id as institution_id, programme_name as name, COALESCE(code, '') as code, degree_level
       FROM education.academic_programmes
       WHERE is_active = true
       ORDER BY programme_name ASC`
    ),
    query<{ id: string; name: string; category: string }>(
      `SELECT id, name, crop_category as category
       FROM domains.crop_catalogue
       ORDER BY name ASC`
    ),
    query<{ id: string; name: string; category: string }>(
      `SELECT id, name, ntfp_category as category
       FROM domains.forest_produce
       ORDER BY name ASC`
    ),
  ]);

  return {
    districts: districtsRes.rows,
    institutions: instRes.rows,
    programmes: progRes.rows,
    crops: cropsRes.rows,
    forestProduce: forestRes.rows,
    creatorTypes: [
      "video_creator",
      "photographer",
      "journalist",
      "writer",
      "folk_artist",
      "podcaster",
      "multimedia",
    ],
    ambassadorCategories: [
      "district",
      "cultural",
      "youth",
      "agriculture",
      "enterprise",
      "environment",
    ],
  };
}

/** Execute full atomic onboarding for any role. */
export async function processOnboarding(
  payload: OnboardingPayload
): Promise<OnboardingResult> {
  const client = await pool.connect();
  try {
    await client.query("BEGIN");

    const email = payload.email.trim().toLowerCase();
    const phone = payload.phone.trim();
    const fullName = payload.fullName.trim();
    const nameParts = fullName.split(" ");
    const firstName = nameParts[0] || fullName;
    const lastName = nameParts.slice(1).join(" ") || "";
    const username =
      email.split("@")[0].replace(/[^a-z0-9_]/gi, "_") +
      "_" +
      Math.floor(100 + Math.random() * 900);

    // 1. Upsert identity.users
    let userRes = await client.query<{ id: string; public_code: string; email: string }>(
      `SELECT id, public_code, email FROM identity.users
       WHERE LOWER(email) = $1 OR phone = $2 LIMIT 1`,
      [email, phone]
    );

    let userId: string;
    let publicCode: string;

    if (userRes.rows.length > 0) {
      userId = userRes.rows[0].id;
      publicCode = userRes.rows[0].public_code;
      await client.query(
        `UPDATE identity.users
         SET phone = COALESCE($2, phone),
             account_status = 'active',
             updated_at = NOW()
         WHERE id = $1`,
        [userId, phone]
      );
    } else {
      const insUser = await client.query<{ id: string; public_code: string }>(
        `INSERT INTO identity.users (username, email, phone, account_status, email_verified_at, phone_verified_at)
         VALUES ($1, $2, $3, 'active', NOW(), NOW())
         RETURNING id, public_code`,
        [username, email, phone]
      );
      userId = insUser.rows[0].id;
      publicCode = insUser.rows[0].public_code;
    }

    // 2. Upsert identity.person_profiles
    const bioText =
      payload.bio?.trim() ||
      `${fullName} onboarded as verified ${payload.roleCode.replace(/_/g, " ")}.`;

    await client.query(
      `INSERT INTO identity.person_profiles
         (user_id, first_name, last_name, display_name, participant_classification, bio)
       VALUES ($1, $2, $3, $4, $5, $6)
       ON CONFLICT (user_id) DO UPDATE SET
         first_name = EXCLUDED.first_name,
         last_name = EXCLUDED.last_name,
         display_name = EXCLUDED.display_name,
         participant_classification = EXCLUDED.participant_classification,
         bio = EXCLUDED.bio,
         updated_at = NOW()`,
      [userId, firstName, lastName, fullName, payload.roleCode, bioText]
    );

    // 3. Upsert identity.user_contacts
    await client.query(
      `INSERT INTO identity.user_contacts (user_id, contact_type, contact_value, label, is_primary)
       VALUES ($1, 'mobile', $2, 'Primary Mobile', true)
       ON CONFLICT DO NOTHING`,
      [userId, phone]
    );
    await client.query(
      `INSERT INTO identity.user_contacts (user_id, contact_type, contact_value, label, is_primary)
       VALUES ($1, 'email', $2, 'Official Email', false)
       ON CONFLICT DO NOTHING`,
      [userId, email]
    );

    // 4. Resolve Scope Node
    let scopeId: string;
    const scopeRes = await client.query<{ id: string }>(
      `SELECT id FROM access.scope_nodes
       WHERE resource_id = $1 LIMIT 1`,
      [payload.districtId]
    );
    if (scopeRes.rows.length > 0) {
      scopeId = scopeRes.rows[0].id;
    } else {
      // Fallback to platform or state scope
      const defScope = await client.query<{ id: string }>(
        `SELECT id FROM access.scope_nodes WHERE scope_type IN ('state', 'platform') ORDER BY id LIMIT 1`
      );
      scopeId = defScope.rows[0].id;
    }

    // 5. Resolve Role and RBAC assignment
    let targetRoleCode = "community_member";
    let roleName = "Community Member";
    let roleFamily = "community";

    if (payload.roleCode === "farmer" || payload.roleCode === "tribal_producer") {
      targetRoleCode = "community_member";
      roleName = payload.roleCode === "tribal_producer" ? "Tribal Producer (Van Dhan)" : "Farmer (Kisan)";
      roleFamily = "community";
    } else if (payload.roleCode === "student") {
      targetRoleCode = "student";
      roleName = "Student";
      roleFamily = "education";
    } else if (payload.roleCode === "influencer") {
      targetRoleCode = payload.ambassadorCategory ? "district_ambassador" : "content_creator";
      roleName = payload.ambassadorCategory ? "District Ambassador" : "Content Creator";
      roleFamily = "influencer_media";
    } else if (payload.roleCode === "msme_maker") {
      targetRoleCode = "business_owner";
      roleName = "Business Owner";
      roleFamily = "business";
    } else if (payload.roleCode === "skill_technician") {
      targetRoleCode = "task_assignee";
      roleName = "Skill Technician";
      roleFamily = "mission_execution";
    } else {
      targetRoleCode = "community_volunteer";
      roleName = "Community Volunteer";
      roleFamily = "community";
    }

    const roleRes = await client.query<{ id: string; name: string }>(
      `SELECT id, name FROM access.roles WHERE code = $1 LIMIT 1`,
      [targetRoleCode]
    );

    if (roleRes.rows.length > 0) {
      const roleId = roleRes.rows[0].id;
      roleName = roleRes.rows[0].name;

      // Ensure assignment
      await client.query(
        `INSERT INTO access.user_role_assignments (user_id, role_id, scope_id, status)
         VALUES ($1, $2, $3, 'active')
         ON CONFLICT DO NOTHING`,
        [userId, roleId, scopeId]
      );
    }
    // Resolve Geocoordinates & District Info
    const distRow = await client.query<{ name: string; centroid_lat: number | null; centroid_lng: number | null }>(
      `SELECT name, centroid_lat, centroid_lng FROM geography.administrative_units WHERE id = $1 LIMIT 1`,
      [payload.districtId]
    );
    const districtName = distRow.rows[0]?.name || "Madhya Pradesh";

    let lat = payload.latitude;
    let lng = payload.longitude;
    if (lat === undefined || lng === undefined || isNaN(lat) || isNaN(lng)) {
      lat = distRow.rows[0]?.centroid_lat ? Number(distRow.rows[0].centroid_lat) : 22.7196;
      lng = distRow.rows[0]?.centroid_lng ? Number(distRow.rows[0].centroid_lng) : 75.8577;
    }

    // 6. Handle Role-Specific Domains
    switch (payload.roleCode) {
      case "farmer": {
        await client.query(
          `INSERT INTO domains.farmer_profiles
             (user_id, farmer_category, primary_administrative_unit_id, total_land_acres, irrigation_access, kcc_holder, primary_crops_summary)
           VALUES ($1, $2, $3, $4, $5, $6, $7)
           ON CONFLICT (user_id) DO UPDATE SET
             farmer_category = EXCLUDED.farmer_category,
             primary_administrative_unit_id = EXCLUDED.primary_administrative_unit_id,
             total_land_acres = EXCLUDED.total_land_acres,
             irrigation_access = EXCLUDED.irrigation_access,
             kcc_holder = EXCLUDED.kcc_holder,
             primary_crops_summary = EXCLUDED.primary_crops_summary,
             updated_at = NOW()`,
          [
            userId,
            payload.farmerCategory || "small",
            payload.districtId,
            payload.totalLandAcres || 2.5,
            Boolean(payload.irrigationAccess),
            Boolean(payload.kccHolder),
            payload.primaryCropsSummary || "Soybean, Wheat, Chana",
          ]
        );

        if (payload.surveyNumber || payload.plotName) {
          await client.query(
            `INSERT INTO domains.farm_plots
               (farmer_user_id, administrative_unit_id, plot_name, survey_number, area_acres, irrigation_source, latitude, longitude)
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
             ON CONFLICT DO NOTHING`,
            [
              userId,
              payload.districtId,
              payload.plotName || `Khasra ${payload.surveyNumber || "Field 1"}`,
              payload.surveyNumber || "101/1",
              payload.totalLandAcres || 2.5,
              payload.irrigationAccess ? "Canal / Borewell" : "Rainfed",
              lat,
              lng,
            ]
          );
        }
        break;
      }

      case "tribal_producer": {
        const forestProduceSummary =
          payload.selectedProduce && payload.selectedProduce.length > 0
            ? payload.selectedProduce.join(", ")
            : "Mahua, Wild Honey, Amla";

        await client.query(
          `INSERT INTO domains.farmer_profiles
             (user_id, farmer_category, primary_administrative_unit_id, total_land_acres, irrigation_access, kcc_holder, primary_crops_summary)
           VALUES ($1, 'landless_tenant', $2, 0.0, false, false, $3)
           ON CONFLICT (user_id) DO UPDATE SET
             primary_crops_summary = EXCLUDED.primary_crops_summary,
             updated_at = NOW()`,
          [userId, payload.districtId, `Forest Produce (NTFP): ${forestProduceSummary}`]
        );
        break;
      }

      case "student": {
        await client.query(
          `INSERT INTO education.student_profiles
             (user_id, enrolment_number, current_institution_id, current_programme_id, current_semester, graduation_year, career_interests)
           VALUES ($1, $2, $3, $4, $5, $6, $7)
           ON CONFLICT (user_id) DO UPDATE SET
             enrolment_number = EXCLUDED.enrolment_number,
             current_institution_id = EXCLUDED.current_institution_id,
             current_programme_id = EXCLUDED.current_programme_id,
             current_semester = EXCLUDED.current_semester,
             graduation_year = EXCLUDED.graduation_year,
             career_interests = EXCLUDED.career_interests,
             updated_at = NOW()`,
          [
            userId,
            payload.enrolmentNumber || `ENR-${Math.floor(100000 + Math.random() * 900000)}`,
            payload.institutionId || null,
            payload.programmeId || null,
            payload.currentSemester || 1,
            payload.graduationYear || new Date().getFullYear() + 2,
            payload.careerInterests || ["Rural Tech", "Agriculture", "AI"],
          ]
        );
        break;
      }

      case "influencer": {
        const creatorType = payload.creatorType || "video_creator";
        const displayHandle =
          payload.displayHandle?.trim() || `@${username}`;

        await client.query(
          `INSERT INTO media.creator_profiles
             (user_id, creator_type, display_handle, bio, home_unit_id, is_verified)
           VALUES ($1, $2, $3, $4, $5, true)
           ON CONFLICT (user_id) DO UPDATE SET
             creator_type = EXCLUDED.creator_type,
             display_handle = EXCLUDED.display_handle,
             bio = EXCLUDED.bio,
             home_unit_id = EXCLUDED.home_unit_id,
             updated_at = NOW()`,
          [userId, creatorType, displayHandle, bioText, payload.districtId]
        );

        if (payload.platformHandle) {
          const platformName = payload.primaryPlatform || "youtube";
          await client.query(
            `INSERT INTO media.creator_platform_accounts
               (creator_user_id, platform_name, handle, profile_url, follower_count, is_verified)
             VALUES ($1, $2, $3, $4, $5, true)
             ON CONFLICT (creator_user_id, platform_name, handle) DO UPDATE SET
               follower_count = EXCLUDED.follower_count`,
            [
              userId,
              platformName,
              payload.platformHandle,
              `https://${platformName}.com/${payload.platformHandle.replace(/^@/, "")}`,
              payload.followerCount || 1000,
            ]
          );
        }

        if (payload.ambassadorCategory) {
          await client.query(
            `INSERT INTO media.ambassador_profiles
               (user_id, ambassador_category, bio, status, appointed_at)
             VALUES ($1, $2, $3, 'active', NOW())
             ON CONFLICT (user_id) DO UPDATE SET
               ambassador_category = EXCLUDED.ambassador_category,
               status = 'active',
               updated_at = NOW()`,
            [userId, payload.ambassadorCategory, bioText]
          );
        }
        break;
      }

      case "msme_maker": {
        const entName = payload.enterpriseName?.trim() || `${fullName}'s Rural Enterprises`;
        const entKind = payload.enterpriseKind || "msme";
        await client.query(
          `INSERT INTO enterprise.enterprise_profiles
             (owner_user_id, enterprise_name, enterprise_kind, description, status)
           VALUES ($1, $2, $3, $4, 'active')
           ON CONFLICT DO NOTHING`,
          [
            userId,
            entName,
            entKind,
            payload.productsSummary || "Regional Agro-Processing and Handloom crafts.",
          ]
        );
        break;
      }

      case "skill_technician": {
        // Equipment or service provider entry
        const rate = payload.hourlyRateInr || 500;
        await client.query(
          `INSERT INTO domains.agri_equipment
             (equipment_name, equipment_type, hourly_rate_inr, availability_status, administrative_unit_id)
           VALUES ($1, 'other', $2, 'available', $3)
           ON CONFLICT DO NOTHING`,
          [
            `${fullName} - ${payload.tradeSkill || "General Technician"}`,
            rate,
            payload.districtId,
          ]
        );
        break;
      }

      default:
        break;
    }

    // 7. Persist User Address & Postal Code (identity.user_addresses)
    const addr1 = payload.postOffice || payload.blockName || `${districtName} Central`;
    const addr2 = payload.blockName ? `${payload.blockName}, ${districtName}` : districtName;

    await client.query(
      `INSERT INTO identity.user_addresses
         (user_id, address_type, address_line_1, address_line_2, pincode, administrative_unit_id, latitude, longitude, is_primary)
       VALUES ($1, 'residential', $2, $3, $4, $5, $6, $7, true)
       ON CONFLICT DO NOTHING`,
      [userId, addr1, addr2, payload.pincode || null, payload.districtId, lat, lng]
    );

    // 8. Persist Geolocation Point (geography.geo_points)
    const geoSource = `${payload.deviceInfo?.deviceName || 'Web Device'} via ${payload.sourceName || 'Postal Geocode'}`;
    await client.query(
      `INSERT INTO geography.geo_points
         (entity_type, entity_id, administrative_unit_id, label, latitude, longitude, accuracy_meters, source_name, captured_at)
       VALUES ('user', $1, $2, $3, $4, $5, $6, $7, NOW())
       ON CONFLICT DO NOTHING`,
      [
        userId,
        payload.districtId,
        `${fullName} (${payload.roleCode}) Registered Device Location`,
        lat,
        lng,
        payload.accuracyMeters || 25.0,
        geoSource,
      ]
    );

    // 9. Persist Device Session (identity.user_sessions)
    const refreshTokenHash = crypto.createHash("sha256").update(userId + Date.now().toString()).digest("hex");
    const deviceName = payload.deviceInfo?.deviceName || "Web Client";
    const userAgent = payload.deviceInfo?.userAgent || "Browser";
    const ipAddress =
      payload.deviceInfo?.ipAddress && /^[0-9a-fA-F:.]+$/.test(payload.deviceInfo.ipAddress)
        ? payload.deviceInfo.ipAddress
        : null;

    await client.query(
      `INSERT INTO identity.user_sessions
         (user_id, refresh_token_hash, device_name, user_agent, ip_address, expires_at)
       VALUES ($1, $2, $3, $4, $5, NOW() + INTERVAL '30 days')`,
      [userId, refreshTokenHash, deviceName, userAgent, ipAddress]
    );

    await client.query("COMMIT");

    const session: ActiveSession = {
      userId,
      displayName: fullName,
      email,
      roleCode: targetRoleCode,
      roleName,
      roleFamily,
      scopeType: "district",
    };

    return {
      userId,
      publicCode,
      fullName,
      roleCode: payload.roleCode,
      roleName,
      roleFamily,
      districtName,
      participantClassification: payload.roleCode,
      verifiedAt: new Date().toISOString(),
      pincode: payload.pincode,
      blockName: payload.blockName,
      latitude: lat,
      longitude: lng,
      deviceName,
      session,
    };
  } catch (err) {
    await client.query("ROLLBACK");
    throw err;
  } finally {
    client.release();
  }
}
