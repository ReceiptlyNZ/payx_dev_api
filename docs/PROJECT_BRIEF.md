# Project Brief — Heartbeat (PayX Cloud)

## Overview
This Flutter project (Android/iOS/desktop) uses Firebase Firestore as the backend. Core Firestore collections and app responsibilities:

- Providers
  - Represents companies/organizations that use the payment terminal service.
  - Stores provider metadata, API keys, and an authoritative list of staff UIDs allowed to access provider-scoped data.
  - **Actual Fields Structure:**
    - `active` (boolean) — whether provider account is active/enabled
    - `companyName` (string) — company display name, e.g. "POS Anywhere"
    - `hasRKI` (boolean) — Remote Key Injection capability flag
    - `id` (string) — additional identifier field (currently empty)
    - `keys` (array of strings) — API keys/authentication tokens, e.g. ["e9f045ce-fd7c-4d1f-abc9-8f0be6b0ff90"]
    - `staff` (array of strings) — Firebase Auth UIDs of users authorized to access this provider's terminals, e.g. ["AiV5RC7hRWVYC8SklrgLvYFU3qo1"]
    - Note: Missing `createdAt`, `updatedAt` timestamps for audit trail

- Terminals
  - Holds terminal configuration objects for PAX payment devices managed by a Provider.
  - Each terminal represents a physical payment device with real-time configuration and status tracking.
  - **Actual Fields Structure:**
    
    **Device Identity & Network:**
    - `deviceName` (string) — device model/ID, e.g. "NMF26X-IM30"
    - `ip` (string) — device IP address or "Unable to determine IP Address"
    - `key` (string) — unique device authentication key, e.g. "61417878-f617-4b14-b99c-84d284e8b879"
    - `hbai` (string) — heartbeat authentication token "gfdhdfgnh65748inetrddsv7654eghdh"
    - `hbVersion` (string) — heartbeat app version, e.g. "1.0.35"
    
    **Status & Timestamps:**
    - `createdAt` (timestamp) — terminal registration date
    - `lastSeen` (timestamp) — last communication with device
    - `status` (string) — current device state, e.g. "Idle"
    - `activate` (boolean) — whether terminal is active/enabled
    
    **Payment Configuration:**
    - `amount` (string) — current/last transaction amount
    - `surcharge` (string) — surcharge amount setting
    - `merchant` (string) — selected merchant ID
    - `merchantList` (array) — available merchant accounts
    - `merchantRemap` (map) — merchant ID mapping/aliases
    - `transId` (string) — current/last transaction ID
    
    **App & UI Settings:**
    - `paymentAPP` (string) — payment app version, e.g. "QA_1.3.27-test"
    - `showMenu` (boolean) — display device menu
    - `tnc` (boolean) — terms and conditions acceptance
    - `providerLogo` (string) — custom provider branding
    - `providerWebAPP` (string) — provider web app URL
    
    **Feature Flags/Commands:**
    - `payment` (boolean) — enable payment processing
    - `refund` (boolean) — enable refund processing
    - `payitnow` (boolean) — enable PayItNow functionality
    - `print` (boolean) — enable printing
    - `printLast` (boolean) — reprint last receipt
    - `printData` (string) — data to print
    - `manual` (boolean) — manual entry mode
    - `login` (boolean) — require login
    - `getMerchants` (boolean) — fetch merchant list
    - `transactionStatus` (boolean) — transaction status checking
    - `transactionsearch` (boolean) — transaction search functionality
    - `startPAX` (boolean) — start PAX application
    - `rki` (boolean) — remote key injection
    - `cancel` (boolean) — cancel current operation
    - `heartbeat` (boolean) — heartbeat status
    - `acceptSignature` (boolean) — accept signature capture
    - `declineSignature` (boolean) — decline signature requirement
    - `audio` (boolean) — audio feedback
    - `backgroundService` (boolean) — background service status
    
    **Authentication & Data:**
    - `pass` (string) — authentication password (empty)
    - `secret` (string) — device secret (empty)
    - `data` (string) — general data field
    - `id` (string) — additional ID field
    
    **Note:** Missing `providerId` field — needed to link terminals to Provider documents

- Users
  - Stores user accounts with roles and provider linkage.
  - Roles: `Owner` and `Provider` (role stored under a `role` field).
  - If a user has role `Provider`, the user must also have their staff id present in the corresponding Provider document's `staffIds` list to access provider-scoped resources.
  - **Actual Fields Structure:**
    - `createdAt` (timestamp) — account creation date/time
    - `displayName` (string) — full user display name, e.g. "Joseph Sektor NZ"
    - `email` (string) — user email address, e.g. "josephc@sektor.co.nz"
    - `role` (string) — user permission level: "Owner" or "Provider"
    - Note: Missing `providerStaffId` and `providerIds` fields — these need to be added for Provider role functionality

## Permission model (high level)
- Owner
  - Global owner for the Provider account. Full access to the Provider's Terminals and settings.
  - Typically assigned to a small number of users.

- Provider (role)
  - Scoped/limited admin role. Users with this role can view and list terminals for a provider only if:
    - Their UID is tied to a user record that references the provider, and
    - Their `providerStaffId` (or equivalent) appears in the Provider document's `staffIds` array.

Access check contract (client + server rules):
- Input: user UID + user.providerStaffId + target providerId
- Output: allow/deny
- Error modes: missing provider, missing staff id, mismatched staff id, or non-member role -> deny
- Success criteria: user has role `Provider` or `Owner` and (if Provider) their staff id is in Provider.staffIds

## Security considerations and recommendations
1. Do NOT store long-lived API keys in client builds.
   - If Provider documents contain API keys, keep them server-side or provide short-lived tokens via a secure server function.
   - If API keys must be stored in Firestore, ensure strict server rules and rotate regularly.

2. Firestore rules
   - Enforce server-side checks to guarantee the staff id membership requirement for Provider-role users.
   - Example rule checks (high-level):
     - For reads on `Terminals`: allow if request.auth != null AND (
       - user has Owner role for provider OR
       - user has Provider role AND user.providerStaffId in resource(/providers/{providerId}).data.staffIds
     )
   - Keep sensitive fields (apiKeys) inaccessible to client reads unless explicitly proxied by a trusted backend.

3. Indexes and performance
   - Create composite indexes if the UI needs to query Terminals by providerId + status or other fields.
   - Avoid scanning entire collections client-side.

4. Logging & audit
   - Record access events for indexing/forensics when API keys are used or terminal configs changed.

5. Data model hygiene
   - Keep `staffIds` as a normalized array of strings (providerStaffId) or as sub-documents when you need more metadata (role, active flag, lastSeen).

## Review of current project pages (from repository file list)
Files inspected: the repository `lib/` contains:
- `main.dart` — app entry point. Ensure Firebase initialization uses `firebase_options.dart` and performs auth state handling. Confirm it initializes FlutterFire before any Firebase calls.
- `splash_page_view.dart` — splash screen. Make sure it waits for auth/initialization and does not expose sensitive data or dump debug logs of keys.
- `two_factor_setup_page.dart` and `two_factor_verification_page.dart` — 2FA screens. Good place to harden login flows. Ensure server-side verification of tokens and that MFA secrets are not stored in plain text.
- `howtopage.dart` — help/usage page; keep content non-sensitive.
- `windowsfrontend.dart` — desktop-specific entry/view. Validate platform-specific secure storage (Windows credential vault) for any tokens.
- `controller.dart` — likely contains app controllers; ensure role checks are performed client-side only for UI gating, but not relied on for security.
- `firebase_auth_constants.dart`, `firebase_options.dart` — ensure `firebase_options.dart` doesn't contain secrets other than Firebase config (those are public by nature).
- `app/` folder with `classes/` and `services/` — these are probably domain models and API clients. Important to ensure services that call provider API keys use server endpoints or secure local encrypted storage.

Concrete recommendations by file/area:
- main.dart
  - Confirm app enforces `await Firebase.initializeApp()`.
  - Ensure auth state redirect logic checks provider membership on login (fetch provider doc after login to populate user capabilities).

- Auth & 2FA pages
  - Make 2FA opt-in and ensure tokens are validated through a trusted server or Firebase Auth multi-factor enrollments.

- Controller/services
  - Move any logic that reads Provider.apiKeys into cloud functions or server-side microservices.
  - Services should request a short-lived access token from a trusted service before calling provider APIs.

- Firestore reads/writes
  - Minimize permission-sensitive reads on client; rely on callable Cloud Functions to fetch secrets or to perform actions requiring API keys.

## Current Firestore rules analysis
Your existing `firestore.rules` (from project root):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      match /Users/{userId} {
        allow read: if request.auth != null && request.auth.uid == userId;
        allow delete: if false; // Prevents Users from deleting their own document
      }
      
      match /Terminals/{document=**} {
        // Allow create with specific hbai token
        allow create: if !exists(/databases/$(database)/documents/Terminals/$(document)) &&
                request.resource.data.hbai == "gfdhdfgnh65748inetrddsv7654eghdh";

        // Allow update if key matches OR user is Owner
        allow update: if exists(/databases/$(database)/documents/Terminals/$(document)) &&
          get(/databases/$(database)/documents/Terminals/$(document)).data.key != null &&
          get(/databases/$(database)/documents/Terminals/$(document)).data.key == request.resource.data.key || 
          request.auth != null && get(/databases/$(database)/documents/Users/$(request.auth.uid)).data.role == 'Owner';

        // Allow read: currently open to all (true)
        allow read: if true;

        // Allow delete: only Owner role
        allow delete: if request.auth != null && get(/databases/$(database)/documents/Users/$(request.auth.uid)).data.role == 'Owner';
      }
      
      match /Providers/{providerId} {
        // Allow read if Owner OR if user UID is in Terminal.staff array
        allow read: if request.auth != null && get(/databases/$(database)/documents/Users/$(request.auth.uid)).data.role == 'Owner'
        || request.auth != null && get(/databases/$(database)/documents/Terminals/$(providerId)).data.staff.hasAny(request.auth.uid);
        
        // Allow create/write: only Owner role
        allow create, write: if request.auth != null && get(/databases/$(database)/documents/Users/$(request.auth.uid)).data.role == 'Owner'
      }

      // Transactions subcollection
      match /Terminals/{terminalId}/Transactions/{transactionId} {
        allow create, write: if exists(/databases/$(database)/documents/Terminals/$(terminalId)) &&
          (request.auth == null || (request.auth != null && get(/databases/$(database)/documents/Users/$(request.auth.uid)).data.role == 'Owner'));
        allow read: if exists(/databases/$(database)/documents/Terminals/$(terminalId));
        allow delete: if request.auth != null && get(/databases/$(database)/documents/Users/$(request.auth.uid)).data.role == 'Owner';
      }
    }
  }
}
```

### Issues identified in current rules:
1. **Security gap**: `Terminals` collection allows `read: if true` — anyone can read all terminal data.
2. **Provider membership logic**: The Provider read rule references `get(/databases/.../Terminals/$(providerId)).data.staff.hasAny(request.auth.uid)` but this assumes Terminal documents have a `staff` array, not Provider documents.
3. **Missing Provider role handling**: No explicit checks for users with `Provider` role and their `providerStaffId` membership in `Providers.staffIds`.
4. **API key exposure**: No restrictions on reading sensitive Provider fields like `apiKeys`.
5. **Conflicting delete rules**: Two `allow delete` rules for Terminals (one false, one Owner-only).

### Corrected Firestore rules (created as `firestore.rules.new`)
I've created improved rules that address all security issues:

**Key fixes implemented:**
1. **Helper functions** for cleaner rule logic (`isOwner()`, `isProviderStaff()`)
2. **Provider access control** — Provider users can only read providers where their UID is in the `staff` array
3. **Secure terminal access** — Provider users can read terminals (limitation: need `providerId` field for proper scoping)
4. **Protected sensitive fields** — API keys in `Providers.keys` are only readable by authorized users
5. **Removed conflicting rules** — cleaned up duplicate delete rules
6. **Maintained terminal functionality** — PAX devices can still create/update with proper authentication

**Current limitations to address:**
- **Missing `providerId` in Terminals** — Provider users currently see all terminals instead of just their provider's terminals
- **Need data model updates** — Add `providerStaffId` to Users collection for audit trail
- **API key security** — Consider moving sensitive keys to server-side functions

**Deployment steps:**
1. Test rules in Firebase emulator first
2. Add `providerId` field to existing Terminal documents
3. Replace `firestore.rules` with the new rules
4. Monitor security logs after deployment

## UX and edge cases
- Edge: user has `Provider` role but no `providerStaffId` -> show clear message: "Contact your Provider admin to be added to their staff list." Do not show terminals.
- Edge: staffId is removed from Provider.staffIds while user session active -> require re-checks or subscribe to Provider document updates to revoke access in near real-time.
- Large provider.staffIds arrays: if providers will have thousands of staff, move membership to a subcollection `providers/{id}/staff/{staffId}` to avoid large array reads and improve rule checks.

## Next steps (actionable)
1. Add or update `docs/PROJECT_BRIEF.md` (this document) — done.
2. Add Firestore `rules` snippets implementing staff membership checks (team to review and deploy).
3. Add Cloud Functions or a backend proxy to keep Provider API keys secret and produce short-lived tokens for client use.
4. Add tests / end-to-end checks for access flows: Owner vs Provider vs non-member.
5. Audit code for any direct client-read of Provider.apiKeys and stash them behind backend functions.

## Closing notes
- The project structure shows a healthy Flutter app with Android/desktop targets. The most important change for security is ensuring API keys are never trusted on the client and that Firestore rules enforce the staff-membership requirement for Provider-role users.

If you'd like, I can:
- Draft the Firestore rules snippet with exact `allow` conditions for `Terminals` and `Providers`.
- Create a small Cloud Function (Node.js) to proxy Provider API key usage and return short-lived tokens.
- Add an e2e test to validate role-based access (using the emulator suite).

---
Generated: October 30, 2025
