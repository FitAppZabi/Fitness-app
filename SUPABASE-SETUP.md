# FitApp Zabi — Supabase Setup (for Zabi)

Supabase is the cloud database that will power **sign-in** and **cloud sync**
in FitApp Zabi. The app code is already prepared — it stays switched OFF
until you create a free Supabase project and send Muse two public values.
Follow these steps exactly.

---

## ⚠️ Read this first — what is safe to share, and what is NOT

**SAFE to send to Muse (these are public by design):**
- ✅ Project URL
- ✅ `anon` public key

**NEVER share with anyone — not Muse, not in GitHub, not in chat:**
- ❌ The **service-role** key (it can bypass all security)
- ❌ Your **database password**
- ❌ Your Supabase account password

If anyone ever asks you for those three, refuse.

---

## Step 1 — Create your Supabase account

1. Go to **https://supabase.com**
2. Click **Start your project** / **Sign up**.
3. Sign up with your email (or GitHub) and verify your email if asked.

## Step 2 — Create the project

1. Click **New Project**.
2. **Name:** `FitApp Zabi`
3. **Database password:** create a **strong** password (long, mixed letters
   and numbers). **Write it down somewhere safe that only you can see.**
   You will not need it day-to-day, but losing it is a problem — and you
   must never send it to anyone.
4. **Region:** choose **Singapore** or **Mumbai** (closest fast regions).
5. **Plan:** Free.
6. Click **Create new project** and wait 1–2 minutes while it provisions.

## Step 3 — Copy the two public values

1. In your project, go to **Settings** (gear icon) → **API**.
2. Find **Project URL** — it looks like `https://abcdefgh.supabase.co`
3. Find **Project API keys → `anon` `public`** — a long key starting with
   `eyJ...`
4. Send **only these two** to Muse in chat:
   - Project URL
   - anon public key

Muse will put them into the app's config (they are safe to be in the app —
user data is protected by the security rules in Step 4, not by hiding
these values).

## Step 4 — Create the database tables (one-time, 2 minutes)

Muse will confirm when he is ready for this step. Then:

1. In your Supabase project, open **SQL Editor** → **New query**.
2. Muse will give you the SQL (it is the file
   `supabase/migrations/001_init.sql` in this repository — you can also
   open that file on GitHub, copy everything, and paste it yourself).
3. Paste it all and click **Run**. You should see **Success**.
4. This creates the tables (`profiles`, `workout_logs`, `weight_logs`,
   `personal_records`, `water_logs`) with **Row Level Security** switched
   on, so every user can only ever see their own data.

## Step 5 — Email settings (so Register / Forgot password work well)

Supabase's built-in email sender works for testing but is rate-limited.
Before real users sign up, in **Authentication → Emails** you can connect
your own email provider (SMTP). This is optional at the start — Muse will
remind you before launch.

---

## What happens after you send the two values

1. Muse fills the app config and pushes it to **MyNewBranch**.
2. The **Account** card on the My Profile screen becomes active:
   Register, Log in, Log out and Forgot password will work for real.
3. After logging in, you (and later, users) will see an opt-in switch:
   **"Sync my data to my account"** — OFF by default. Only when a user
   turns it ON do their **new** workouts, weight, water and personal
   records also save to the cloud. **Existing on-device history is never
   uploaded automatically.**
4. Everything keeps working with no account and no sync — the app stays
   fully usable offline, exactly as it is today.

## What Supabase does NOT give us

- It does not put the app on Google Play or the App Store (that is the
  separate Play Console step).
- It does not show ads (that is AdSense/AdMob — see `MONETIZATION.md`).
