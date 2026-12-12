# Khadamni: full app (Flutter + Node.js backend)

All 14 screens from the design, plus a backend with real accounts.

## Demo logins (password for both: `password123`)

| Role | Email |
|------|-------|
| Job seeker | `amira@example.com` |
| Employer (North Studio) | `hr@northstudio.com` |

The employer's "Junior Product Designer" post already has 3 applicants with sample CVs.

---

## 1. Run the backend

Node.js 22 or newer. Install the dependencies once (`firebase-admin`, used for push notifications):

```bash
cd backend
npm install
node server.js        # → http://localhost:3000
node test.js          # optional: runs the API test suite
```

- Data: `backend/data/db.json` (created with the demo data on first run)
- Uploaded CVs and photos: `backend/uploads/`
- Reset to demo data: `curl -X POST http://localhost:3000/api/dev/reset`

**Push notifications (optional).** Without extra setup the server starts normally and logs
"Push notifications disabled". To enable them, download a Firebase service-account key (JSON) from your
Firebase project, keep it **outside this repository**, and point to it before starting the server:

```bash
export GOOGLE_APPLICATION_CREDENTIALS=/path/outside/repo/service-account.json   # PowerShell: $env:GOOGLE_APPLICATION_CREDENTIALS="C:\keys\service-account.json"
node server.js
```

The Android app also needs the Firebase configuration of the same project:

1. In the Firebase console, add an Android app with the app's `applicationId`
   (`app/android/app/build.gradle.kts`).
2. Download `google-services.json` and put it in `app/android/app/`. It is private and ignored by Git.
3. Rebuild the app. The Google Services plugin is applied only when that file exists, so without it the
   app still builds and runs, with push notifications turned off.

On Android 13 or newer the app asks for permission to show notifications after login.

## 2. Run the Flutter app

Flutter 3.47 (Dart 3.13) or newer.

```bash
cd app
flutter create . --project-name khadamni   # once: generates android/ios/web folders
flutter pub get
flutter run
```

Server address is picked automatically:
- Android emulator → `http://10.0.2.2:3000`
- iOS simulator / web / desktop → `http://localhost:3000`
- Real phone (same Wi-Fi) → `flutter run --dart-define=API_BASE_URL=http://YOUR-PC-IP:3000`

**Android:** debug and profile builds can use the local `http://` backend (cleartext is allowed
only there). Release builds block plain `http://`, so they need
`--dart-define=API_BASE_URL=https://…`. To open CVs with "View CV" on Android 11+, add inside
`<manifest>`:

```xml
<queries>
  <intent>
    <action android:name="android.intent.action.VIEW" />
    <data android:scheme="http" />
  </intent>
  <intent>
    <action android:name="android.intent.action.VIEW" />
    <data android:scheme="https" />
  </intent>
</queries>
```

**Tests**

```bash
cd app && flutter analyze && flutter test   # app: unit, Cubit and widget tests (no network, no device)
cd backend && node test.js                  # backend: end-to-end API tests on a temporary data folder
```

**Offline cache.** The phone keeps a SQLite copy of the recommended list, opened opportunities and the
employer's own posts. It is used only when the server cannot be reached; the screen then shows a
"You're offline. Showing saved results." banner. The copy is cleared on logout, session expiry, account deletion and before a new
login, so nothing carries over between accounts. The cache is off on web.

**Languages.** English, French and Arabic (right-to-left), following the phone's language; any other
language falls back to English. There is no in-app switch. Server messages, job types and statuses are shown
as the server sends them. The profile, edit-profile and add-opportunity screens stay in English this sprint.

**Notifications** (Android only, needs the Firebase setup above). An employer is notified of a new
application and a job seeker of a status change. Tapping a notification opens the applicants list or the
opportunity, also when the app was closed; in the foreground a snackbar with "View" appears. A notification
opens only for the user it was sent to. Logging out removes that phone's token on the server; deleting the
account removes all of the user's tokens. Delivery on a real phone still has to be checked by hand.

---

## Screens

| # | Screen | File (in `app/lib/`) |
|---|--------|------|
| 01 | Splash | `features/splash/presentation/screens/splash_screen.dart` |
| 02 | Log In | `features/authentication/presentation/screens/login_screen.dart` |
| 03 | Choose Your Role | `features/authentication/presentation/screens/choose_role_screen.dart` |
| 04 | Create Account | `features/authentication/presentation/screens/register_screen.dart` |
| 05 | Job Seeker Home | `features/job_seeker/presentation/screens/job_seeker_home_screen.dart` |
| 06 | Search | `features/opportunities/presentation/screens/search_opportunities_screen.dart` |
| 07 | Opportunity Details | `features/opportunities/presentation/screens/opportunity_details_screen.dart` |
| 08 | Apply | `features/applications/presentation/screens/apply_screen.dart` |
| 09 / 14 | Job Seeker / Employer Profile | `features/profile/presentation/screens/profile_screen.dart` (one screen, adapts to the role) |
| 10 | Employer Home | `features/employer/presentation/screens/employer_home_screen.dart` |
| 11 | My Posts | `features/employer/presentation/screens/my_posts_screen.dart` |
| 12 | Add New Opportunity | `features/employer/presentation/screens/add_opportunity_screen.dart` (also edits a post) |
| 13 | Applicants | `features/applications/presentation/screens/applicants_screen.dart` |

Extras: Edit Profile screen, post options (⋮ on a post: edit, close/reopen, delete), and on
Applicants, tap a card to read the cover message and set the status
(Pending / Reviewed / Accepted / Rejected).

Small additions to the design:
- **Create Account** asks for a Company Name when the role is "I'm Hiring".
- **Add New Opportunity** has a "Work Mode" dropdown (On-site / Hybrid / Remote) so cards
  can show "Tunis · Hybrid" and search filters stay clean.

## Flow

Splash → (already logged in? → Home for your role) → Log In → "Create Account" link →
Choose Role → Create Account → Job Seeker Home or Employer Home. The login is saved on the device, and
when it expires the app returns to Log In.

## API

All endpoints except auth, search and details need `Authorization: Bearer <token>`.

| Method | Path | Who | Purpose |
|--------|------|-----|---------|
| POST | `/api/auth/register` | anyone | Create account → `{token, user}` |
| POST | `/api/auth/login` | anyone | Log in → `{token, user}` |
| POST | `/api/auth/logout` | user | End session |
| GET / PUT / DELETE | `/api/me` | user | Profile view / edit / delete account |
| POST | `/api/me/avatar` | user | Change photo (multipart `avatar`) |
| POST | `/api/me/device-tokens` | user | Register this phone's push token (`{ token }`) → 204 |
| GET | `/api/opportunities?q=&location=&type=` | anyone | Search active posts |
| GET | `/api/opportunities/recommended` | user | Ranked by the user's skills |
| GET | `/api/opportunities/:id` | anyone | Details |
| GET | `/api/options` | anyone | Locations, job types, work modes… |
| POST | `/api/applications` | job seeker | Apply (multipart: `opportunityId`, `fullName`, `email`, `coverMessage`, file `cv`) |
| GET | `/api/applications/mine` | job seeker | My applications |
| GET | `/api/employer/opportunities` | employer | My Posts |
| POST | `/api/opportunities` | employer | Publish |
| PUT / DELETE | `/api/opportunities/:id` | owner | Edit / close (`status: Closed`) / delete |
| GET | `/api/opportunities/:id/applicants` | owner | Applicants |
| PATCH | `/api/applications/:id` | owner | Set status |

Logging out removes that phone's push token; deleting the account removes all of the user's tokens.

Security basics: passwords hashed with scrypt, only token hashes stored, employers can only
see and change their own posts and applicants, CV uploads limited to PDF/DOC/DOCX ≤ 5 MB.
Before a public launch you'd also want HTTPS, a real database, and private CV links
(right now anyone with a CV's random URL can open it).
