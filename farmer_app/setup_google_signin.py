#!/usr/bin/env python3
"""
Dharma Kendra - GCP Google Sign-In Setup Script
Run this AFTER creating OAuth clients in GCP Console.
Pass your Web Client ID and Android Client ID as arguments.

Usage:
    python3 setup_google_signin.py <WEB_CLIENT_ID> <ANDROID_CLIENT_ID>

Example:
    python3 setup_google_signin.py \
        "123456789-abcdef.apps.googleusercontent.com" \
        "123456789-android.apps.googleusercontent.com"
"""

import sys, json, os

PROJECT_ID = "hubs-community-v4"
PROJECT_NUMBER = "160407583774"
PACKAGE_NAME = "com.dharmakendra.darshan"
# Debug SHA-1 (without colons, lowercase) for certificate_hash
DEBUG_SHA1_HEX = "251c1e85ef466e7390134b9cdfaa97c28d2a00c3"

def main():
    if len(sys.argv) < 3:
        print("Usage: python3 setup_google_signin.py <WEB_CLIENT_ID> <ANDROID_CLIENT_ID>")
        sys.exit(1)

    web_client_id = sys.argv[1].strip()
    android_client_id = sys.argv[2].strip()

    print(f"✅ Web Client ID:     {web_client_id}")
    print(f"✅ Android Client ID: {android_client_id}")

    # Build google-services.json (minimal, no Firebase, just OAuth)
    google_services = {
        "project_info": {
            "project_number": PROJECT_NUMBER,
            "project_id": PROJECT_ID,
            "storage_bucket": ""
        },
        "client": [
            {
                "client_info": {
                    "mobilesdk_app_id": f"1:{PROJECT_NUMBER}:android:placeholder",
                    "android_client_info": {
                        "package_name": PACKAGE_NAME
                    }
                },
                "oauth_client": [
                    {
                        "client_id": android_client_id,
                        "client_type": 1,
                        "android_info": {
                            "package_name": PACKAGE_NAME,
                            "certificate_hash": DEBUG_SHA1_HEX
                        }
                    },
                    {
                        "client_id": web_client_id,
                        "client_type": 3
                    }
                ],
                "api_key": [],
                "services": {
                    "appinvite_service": {
                        "other_platform_oauth_client": [
                            {
                                "client_id": web_client_id,
                                "client_type": 3
                            }
                        ]
                    }
                }
            }
        ],
        "configuration_version": "1"
    }

    out_path = os.path.join(os.path.dirname(__file__), "android", "app", "google-services.json")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w") as f:
        json.dump(google_services, f, indent=2)

    print(f"\n✅ Written: {out_path}")
    print("\n⚠️  NEXT STEPS:")
    print("  1. Add the google-services plugin to android/app/build.gradle.kts (already done by setup script if you ran it)")
    print(f"  2. Pass serverClientId to GoogleSignIn in auth_controller.dart:")
    print(f'     GoogleSignIn(scopes: ["email"], serverClientId: "{web_client_id}")')
    print("  3. Run: flutter clean && flutter pub get && flutter run")


if __name__ == "__main__":
    main()
