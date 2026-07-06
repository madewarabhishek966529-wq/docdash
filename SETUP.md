# DocDash — Setup & What Changed

## ⚠️ Important: this archive only contained `lib/` + `supabase/`

The zip you uploaded had no `pubspec.yaml`, and no `android/`, `ios/`, or
`web/` platform folders — just the Dart source under `lib/` and the SQL
schema. That means it was never a runnable Flutter project on its own.
I added the missing project files (`pubspec.yaml`, `analysis_options.yaml`,
`.gitignore`, `.env.example`), but **you still need to generate the native
platform folders** before it will build to a device or simulator:

```bash
# from the project root, after unzipping
flutter create . --project-name docdash --org com.yourcompany
flutter pub get
```

This is safe to run even though `lib/` already exists — it only fills in
the platform scaffolding (`android/`, `ios/`, etc.) without touching your
Dart code.

## 1. Configure Supabase

1. Copy `.env.example` to `.env`.
2. In your Supabase dashboard → **Settings → API**, copy the **Project
   URL** and **anon/publishable key** into `SUPABASE_URL` and
   `SUPABASE_ANON_KEY`.
3. In the SQL editor, run `supabase/schema.sql` once. It creates the
   `users` / `appointments` / `availability` tables, RLS policies, and the
   trigger that auto-creates a `public.users` profile row whenever someone
   signs in for the first time (now also pulling the Google profile
   picture into `avatar_url`).
4. In **Authentication → Providers → Google**, turn the provider **on**
   and follow Supabase's instructions to plug in your Google OAuth client
   ID/secret (from step 2 below).
5. In **Authentication → URL Configuration**, add the URL(s) your web app
   is served from (e.g. `http://localhost:PORT` for local dev, plus your
   production domain) to **Redirect URLs**. This is only needed for the
   web build - native (Android/iOS) sign-in doesn't use a browser
   redirect, so it doesn't need this step.

## 2. Configure Google Sign-In

1. In [Google Cloud Console](https://console.cloud.google.com/), create
   (or reuse) a project, then under **APIs & Services → Credentials**
   create:
   - An **OAuth client ID** of type **Web application** — this is your
     `GOOGLE_SERVER_CLIENT_ID` in `.env`, and is also what you paste into
     Supabase's Google provider settings.
   - An **OAuth client ID** of type **Android**, using your app's package
     name and SHA-1 signing fingerprint (`./gradlew signingReport` after
     `flutter create .`).
   - An **OAuth client ID** of type **iOS**, using your app's bundle ID,
     then add the resulting reversed-client-id URL scheme to
     `ios/Runner/Info.plist` (the `google_sign_in` package's docs show the
     exact snippet).
2. Put the Web client ID in `.env` as `GOOGLE_SERVER_CLIENT_ID`.
3. If you're targeting Flutter Web, also open `web/index.html` and replace
   `YOUR_WEB_CLIENT_ID.apps.googleusercontent.com` in the
   `google-signin-client-id` meta tag with that same Web client ID.
   `google_sign_in_web` reads this tag directly and will throw a
   `ClientID not set` assertion on web if it's missing, even though
   `AuthService` also passes `clientId` in code for the same purpose.

None of these three IDs are secrets — they identify your app, they don't
authenticate it — so it's fine that `GOOGLE_SERVER_CLIENT_ID` ships inside
the app the same way `SUPABASE_ANON_KEY` does. Real security comes from
Supabase's Row Level Security policies (already in `schema.sql`), not from
hiding these IDs.

## 3. Run it

```bash
flutter run
```

Cold start → splash screen checks for a persisted Supabase session (no
artificial delay) → Login (Google) if none, or straight to Home if one
exists. Signing out clears the Supabase session and the cached Google
account so the picker reappears next time.

---

## What was fixed / changed

- **Removed the fake auth demo UI** — the old login screen shipped with a
  pre-filled demo email/password (`john@example.com` / `password123`) and
  a "Sign Up" screen. Both are gone.
- **Google Sign-In only** — `AuthService` now exchanges a real Google ID
  token for a real Supabase session via `signInWithIdToken` **on native
  (Android/iOS)**. **On web**, it instead uses Supabase's own
  `signInWithOAuth` full-page-redirect flow, because `google_sign_in`'s
  web implementation frequently returns a null ID token when triggered
  from a plain button tap - it's built around a rendered button / One Tap
  prompt instead. Either way, there is no code path that fabricates a
  session.
- **Removed the hardcoded Supabase URL/key** from `main.dart` — they now
  come from `.env` via `flutter_dotenv`, with a clear startup error if
  they're missing instead of silently pointing at someone else's project.
- **Removed the artificial 2.5s splash delay** — the splash screen now
  navigates the instant the real session check resolves.
- **Fixed a real bug** in `UserModel.formattedPatients` — an escaped `\$`
  meant it was printing the literal text `${...}K+` instead of the
  computed number.
- **Fixed a router redirect bug** — the old redirect logic treated
  `AuthStatus.loading` the same as `initial` and forced navigation back to
  `/` any time a network call was in flight, which would have yanked users
  back to the splash screen mid sign-in. `loading` no longer forces a
  redirect.
- **Updated the `handle_new_user` DB trigger** to also read
  `avatar_url`/`picture` out of the OAuth metadata Google provides, so new
  users get their Google profile photo automatically.
- Added `pubspec.yaml`, `analysis_options.yaml` (flutter_lints), and
  `.gitignore` (keeps `.env` and build output out of version control) —
  none of these existed in the uploaded archive.

## What I did not change

Everything outside the auth flow — home/search/appointments/messages/
notifications/profile/settings screens, the data-access layer in
`supabase_service.dart`, and the mock data used for the messages/
notifications demo content — was already wired up sensibly (Provider +
go_router, no dead imports, proper `mounted` checks around async gaps) and
didn't need surgery for this pass. `mock_data_service.dart` is used only
for in-app chat/notification demo content, not authentication, so it was
left as-is.
