# FitApp Zabi — Technical Review (2026-11-29)

**Branch:** `MyNewBranch` only. `main` (the live site) was not touched — verified at
e63ee097c0453cbf024c627abea3e45b0351209a before and after this work.
**Scope:** engineering quality of the single-file app `app/index.html` — correctness,
code quality, performance, accessibility, responsive behaviour, PWA/meta, data layer,
security hygiene, GitHub Pages specifics. This is distinct from this morning's
content/programme/video audit (`AUDIT.md`, `QA-REPORT.md`, which describe the `main`
build). Three independent read-only review passes fed this document; their full texts
are kept locally in `review/findings-code.md`, `review/findings-perf-pwa.md`,
`review/findings-a11y.md`.
**Method:** static analysis, `node --check`, a 29-case headless test suite (Node +
DOM/localStorage stubs) run against the app's real script, computed WCAG contrast
ratios. **No live-browser or on-device testing is available in this environment** —
layout and media behaviour were verified at code/network level only, and items that
need a device are marked as such. A 5-minute phone check is recommended before this
branch is merged anywhere.

---

## 0. Cricket section removed (owner's decision, 2026-11-29)

Removed entirely, per Zabi's instruction (Dance was removed earlier the same day):

- The Cricket section view (home card, header tagline, welcome copy), its safety
  block and all inline programme clips (32 `svid` clips).
- Guided sessions `cricketFree` and `cricketPro1` and all their steps.
- The "Complete Cricketer" Pro programme (benefit row, Pro-page copy, stretching
  view's "Cricket Stretch" item, Pro cool-down copy).
- Cricket from the profile "Preferred training" options, recommendations
  (`profileRec`), Saturday's Today's Session pick (now `runningFree`), the home
  Pro banner, hand-care copy (Grip Recovery retitled "Gym & Grip Training"),
  `app/manifest.json` description, and the README section list.
- The dead `TYPE_LABEL` map (held the last cricket reference) was deleted with it.

Existing-user safety: saved profiles with training type "cricket" degrade gracefully
(no recommendation branch matches; defaults apply), and old workout logs naming the
removed sessions are skipped by Continue Workout, which already checks the session
still exists. Zero `cricket` references remain in the app (verified by test).

**New totals (measured after removal):**

| Metric | Before (main) | After (this branch) |
|---|---|---|
| Sport sections | 6 | **5** (Football, Gym, Running, Cycling, Yoga) |
| Guided sessions | 30 | **28** |
| Player steps | 245 | **231** |
| Steps with a verified clip | 172 (70.2%) | **159 (68.8%)** |
| Pro programme sessions claimed | 196 / 6 programmes | **164 / 5 programmes** |
| Inline demo clips (`svid`) | 195 | **163** |
| Unique external URLs | 543 | **492** |
| `app/index.html` size | 266,570 B | **246,057 B** (−20,513 B) |

---

## 1. Correctness — issues found and fixed

| # | Severity | Issue | Fix |
|---|---|---|---|
| C-1 | **High** | `calcDiet()` could output a **negative calorie target (−183 kcal/day) and negative fat (−5 g)** for inputs passing its own validation (e.g. age 100, F, 100 cm, 30 kg, sedentary, "lose") — only carbs were clamped. | Target is floored at **1,200 kcal/day** with an explicit in-result warning to work with a doctor/dietitian; fat clamped at ≥ 0. Verified by headless test: the same inputs now return 1,200 kcal, 33 g fat, warning shown; normal inputs unchanged (2,759 kcal maintenance for 30 M / 180 cm / 80 kg). |
| C-2 | **High** | `loadProgress()` merge was incomplete and type-blind: **`goal` was never defaulted**, so schema-drifted data produced a `NaN` goal that `JSON.stringify` stored as `null`, permanently breaking the weekly ring; truthy non-array `logs`/`weights`/`prs` passed the check and crashed renderers on the unconditional boot path. | `loadProgress()` rewritten: type-checked arrays, per-entry sanitisation (log entries coerced to numeric `mins`/`kcal`, invalid entries dropped, weights/PRs shape-checked), all scalar fields defaulted and range-clamped, string values in steps/water maps coerced to numbers. 8 headless drift/corruption cases pass. |
| C-3 | Medium | Leaving the player via the fixed bottom nav **leaked all three timers**; the rest timer later fired `endRest()` into whatever view was open, force-scrolling it and vibrating. Only `exitPlayer()` cleaned up. | `show()` now stops the step/rest/elapsed timers and pauses the player video whenever navigating anywhere except the player itself. |
| C-4 | Medium | All timers **counted ticks** instead of measuring wall-clock time, so background-tab throttling made the elapsed timer under-count and `completeWorkout()` logged wrong minutes/kcal. | Step, rest and elapsed timers are now timestamp-based (`Date.now()` end-times, 250 ms display ticks for step/rest); completion recomputes elapsed time at the moment of finishing. |
| C-5 | Medium | `weekMinutes()` had **no upper bound** — future-dated logs counted as "this week". | Entries dated after today are excluded (string-date comparison, timezone-safe like the existing noon-anchored parsing). Headless test passes. |
| C-6 | Medium | `saveProgress()` **silently swallowed** storage failures while the completion screen unconditionally claimed "Saved"; a corrupt stored blob was overwritten with no backup. | `saveProgress()` returns success/failure; the completion message now only claims "Saved" when true and otherwise warns the workout is not in My Progress. An unparseable stored blob is copied to `fitapp_progress_v1_backup` before defaults are used. |
| C-7 | Medium | No data **version field or migration path** — the `_v1` key suffix was the whole strategy. | Partially fixed: stored objects now carry `v: 1` and `loadProgress()` normalises any older shape on read (C-2), which is the migration point for future versions. A formal migration framework was **not** built — disproportionate for one key at this scale. |
| C-8 | Low | `show()` would throw on an unknown view name. | Guard added: unknown names return without changing the view. All current callers use valid names (verified: every `show()` target has a view). |

**Verified non-issues (checked, deliberately not "fixed"):** weight-chart
division-by-zero does not exist (1-entry early return + equal-range guard); BMI
cannot divide by zero (range-validated); double-starting an interval is not
reachable; streak/week date logic is month/year- and timezone-safe;
`saveWeight`/`waterAdd`/goal steppers were already clamped. `saveProfile()`'s
unvalidated days/session-length come from fixed-option `<select>`s, so
out-of-range values are not reachable through the UI — accepted as-is.

## 2. Code quality

- **Dead code removed:** the unused `TYPE_LABEL` map. **Left deliberately:** the
  `SESSIONS[].mins` field is never read by the player (it logs actual elapsed time),
  but it is meaningful metadata used by copy; removing it from 28 session objects is
  churn with typo risk and no runtime benefit.
- **Globals:** everything is a `window` global (54 functions). No collision with a
  browser built-in exists today (checked names incl. `show`, `fmt`, `savePR`), but
  the failure mode would be total. **Not refactored** — wrapping in an IIFE/module
  would break every inline `onclick` (they resolve against `window`) and is unsafe
  to do without device testing. Recorded as the top item for a future refactor,
  ideally alongside the planned backend phase.
- **Duplication:** assessed; the repeated markup patterns (locked-week items,
  session data) are data, not logic. Factoring was judged riskier than the benefit
  in a single-file app — not done.
- **User text → `innerHTML`:** PR names/values and the profile injury note are
  `<`-escaped at save time. In the current sinks (element content only, single-user,
  no shared content) this is not exploitable into script execution, but the pattern
  is fragile; the C-2 load-time sanitisers now also guarantee steps/water values
  reaching `innerHTML` are numbers. Full escape-at-render refactoring **not done**
  (would touch every renderer); risk accepted and recorded as Low.

## 3. Performance

Measured on the reviewed build (before → after this branch):

| Measure | Before | After |
|---|---|---|
| `app/index.html` | 266,570 B | **246,057 B** |
| — of which CSS / JS / markup | 13,786 / 96,733 / 156,051 B | proportionally reduced (JS grew slightly with the fixes; markup shrank by the cricket removal) |
| DOM elements | 1,797 | reduced (cricket view removed) |
| `<video>` elements | 203 | **171** (163 demo clips + 7 heroes + 1 player) |

- **Posters defeated the lazy strategy (Medium, fixed):** 170 `poster` attributes
  could be fetched for hidden views despite `preload="none"`. All video posters are
  now `data-poster`, promoted to a real `poster` only when the clip/hero is actually
  shown (IntersectionObserver callback / view activation). Whether a given browser
  fetched posters eagerly before is browser-dependent — flagged honestly; the fix
  removes the possibility.
- **Hero `preload="metadata"` was inert** (heroes carry no `src` until activated):
  changed to `preload="none"` on all 7 heroes (Low, fixed).
- **Verified good, unchanged:** the `data-hero` activation mechanism works (heroes
  load/play only in the active view; the home hero is included, so a first visit
  still autoplays one HD hero video + poster + `manifest.json` — that is the entire
  above-the-fold media cost); demo clips lazy-load via IntersectionObserver
  (threshold 0.25, pause off-screen); all 6 `<img>` are `loading="lazy"`;
  zero external scripts/stylesheets, zero render-blocking subresources besides the
  document itself. The single-file trade-off (one 246 KB HTML, no cache granularity)
  is recorded, not changed — it suits GitHub Pages and the app's scale.

## 4. Accessibility

Contrast ratios below are computed (WCAG relative luminance), not eyeballed.

| # | Severity | Issue | Status |
|---|---|---|---|
| A-1 | **High** | White text on the primary-button gradient's light end `#22c55e` = **2.28:1** (all main actions: `.btn-play`, `.btn-main`, `.btn-small`). | **Fixed:** gradient end darkened to `#15803d` → **5.02:1** (start `#127a4a` is 5.37:1). |
| A-2 | **High** | 20 visible `<label>`s had **no `for` attribute** and wrapped nothing — no diet/profile/BMI/PR field was programmatically labelled (this morning's "labels ✅" was wrong). | **Fixed:** all 20 labels now associated via `for`/`id`. |
| A-3 | **High** | PR delete buttons were **26×26 px**. | **Fixed:** inline sizing removed; they now use the standard stepper size, **44×44 px**. |
| A-4 | **High** | `show()` never moved focus — keyboard/screen-reader focus dropped to `<body>` on every view change. `.plan` and `.item.locked` were also missing from the `:focus-visible` rule. | **Fixed:** `show()` focuses the view's heading (`tabindex="-1"`, `preventScroll`); focus-visible rule extended. The boot patch that makes all 71 clickable divs keyboard-operable (tabindex/role/Enter/Space) was verified present in this build. |
| A-5 | **High** | `prefers-reduced-motion` stopped CSS animation but **no `matchMedia` check existed** — 7 autoplay heroes, 163 scroll-triggered clips and the player video kept playing (also a WCAG 2.2.2 concern: unpausable motion). | **Fixed:** a single `REDUCED_MOTION` flag now gates every `.play()` call (heroes, observer clips, player). Posters/first frames still show; the player video keeps its native controls so users can play manually. |
| A-6 | Medium | Input borders `#2f4a3a` on `#0d1a13` = **1.84:1** (below the 3:1 component-identification floor); input `:focus` outline used a translucent green (≈2.27:1). | **Fixed:** borders → `#40735a` (**3.25:1**); focus outline → solid `#4ade80`. |
| A-7 | Medium | Header tagline blended to **3.96:1** (`opacity:.85`); hero-card subtitle **3.70:1**; welcome text **4.35:1**. | **Fixed:** header tagline now solid `#eef4f1` (**4.82:1**); hero subtitle → `#cfe5d4` (**5.37:1**); welcome text → `#eef4f1` (**4.82:1**). |
| A-8 | Medium | **No live regions** — calculator results and workout completion were never announced. | **Fixed:** `aria-live="polite"` on the diet result, BMI result, profile result and completion card. The per-second timer display deliberately has **no** live region (it would flood screen readers); completion is conveyed by the timer button's text change + vibration. |
| A-9 | Medium | Seven "−"/"+" stepper buttons were named only by their glyph; the player video had no accessible name. | **Fixed:** descriptive `aria-label`s on all steppers (weekly goal, step goal, water add/goal); `aria-label` on the player video. |
| A-10 | Medium | Touch targets below 44 px: `.goal-btn` 40 px, `.back` ≈34 px tall, `.btn-timer` ≈37 px, `.btn-small` ≈39 px, number inputs ≈40 px. | **Fixed:** steppers 44×44; `min-height:44px` on `.back`/`.btn-timer`/`.btn-small`; input padding raised (≈44 px tall). |
| A-11 | Medium | Water-tracker flex row (nowrap, three steppers + auto margin) arithmetically **overflows at 320 px**. | **Fixed:** `.row-flex` now wraps. |
| A-12 | Medium | Placeholder text used the UA default colour (unverifiable contrast, device-dependent). | **Fixed:** `::placeholder` set to `#8fae9b` (**7.41:1** on the input background). |
| A-13 | Medium | Heading hierarchy skips (h1→h3 on Home; h2→h4 inside views; 133 `<h4>`). | **Not fixed.** The tags are load-bearing in CSS selectors (`.card h3`, `.item h4` differ visually), so a correct fix means renaming tags *and* selectors across the file and re-checking every view visually — unsafe without device testing. Recorded for a dedicated pass. |
| A-14 | Low | Bottom-nav buttons are ≈45.7 px wide at 320 px (7 buttons); font sizes are all px, so OS text scaling has no effect. | **Not fixed** (recorded): widening needs a nav redesign; the px→rem refactor belongs with A-13's pass. Nav height (≈58 px) and labels are fine. |
| A-15 | — | Verified passing, unchanged: all 6 `<img>` alt texts; 202 clip `aria-label`s; viewport does **not** disable zoom; dashboard grid's ≤380 px 2-column fallback exists and is correct; landmarks present except a footer element. | — |

## 5. PWA / meta

| # | Severity | Issue | Status |
|---|---|---|---|
| P-1 | **Critical** | `manifest.json` icons (`icon-192.png`, `icon-512.png`) **404 on the live site** — the files exist locally (verified genuine 192×192 / 512×512 PNGs) but were never in the repo, because the snapshot push route is UTF-8-text-only. PWA installability is blocked by this. | **Not fixed — cannot be fixed from this environment.** Needs a binary-capable route: the two PNGs can be uploaded via the github.com web UI (Add file → Upload files) into `app/` in ~2 minutes, by Zabi or in a browser session. Recorded as the top outstanding item. |
| P-2 | **High** | No `<link rel="icon">` at all — browsers fell back to `/favicon.ico` (also 404). | **Fixed** with an inline SVG data-URI favicon (dark-green rounded square, gold "F") — text-based, so it ships in this push. |
| P-3 | **High** | No service worker — manifest-only, not an installable/offline PWA. | **Not added, deliberately.** A cache-first SW around a single-file app under active development risks serving stale builds; the app is also about to change shape in the planned backend/Capacitor phase. Recommend adding a network-first SW in that phase. |
| P-4 | Medium | No meta description in the HTML (it existed only in the manifest). | **Fixed.** |
| P-5 | Medium | No `apple-touch-icon`. | **Not fixed** — iOS requires a PNG; same blocker as P-1. The SVG favicon does not cover it. |
| P-6 | Low | No Open Graph/Twitter tags. | **Not added** — negligible for a personal app pre-launch; revisit with the Play listing. |
| P-7 | — | Verified correct: charset first, viewport with `viewport-fit=cover`, `theme-color` matches the manifest, manifest is valid (`start_url` resolves, `display: standalone`, combined `"any maskable"` purpose is spec-valid). | — |

## 6. Security hygiene (static site)

Verified clean: **zero** `http://` URLs (all 492 external URLs are `https://`);
zero third-party scripts or iframes; exactly one `<a>` in the app (an internal
legal link) — no `target="_blank"` surface at all; a secrets-pattern grep over the
file returns **zero** (one false positive: the word "secret" in skincare prose).
A strict Content-Security-Policy is **not deployable** today (161 inline `onclick`,
63 inline `style=`, inline script/style) and GitHub Pages cannot set response
headers anyway; with no backend, no accounts and no third-party code, this is
recorded as accepted risk, not a defect to chase in this pass.

## 7. GitHub Pages specifics

- Root `index.html` meta-refresh redirect to `app/` verified correct and relative
  (case-safe); **no hard-coded repo paths anywhere** in the app.
- **No custom `404.html` (Low) — fixed:** added a root `404.html` that redirects to
  `/Fitness-app/app/` using an absolute path (a 404 page is served at arbitrary
  depths, so a relative redirect would break). Casing matches the repository name.
- No view is deep-linkable (single-page, hash-less navigation) — recorded; changing
  it is a routing redesign, out of scope.
- Pages response headers are not verifiable from files and were not speculated on.

## 8. Data layer summary

One key, `fitapp_progress_v1` (+ the new `_backup` sibling written only when the
main blob is unparseable). Stored shape now carries `v: 1`; every read normalises
types and ranges (C-2), so future shape changes have a single choke point. Growth
is unbounded in theory (logs/weights/PRs append forever) but records are ~50–100 B;
even a decade of daily use stays far below the ~5 MB localStorage quota, and a
failed write is now surfaced to the user (C-6) instead of silently dropping data.
Whole-store rewrite per mutation is standard at this scale — not changed.

## 9. Testing performed

- `node --check` on the extracted script: **PASS**.
- Headless suite (Node, DOM/localStorage stubs, the app's real script booted):
  **29/29 PASS** — cricket absence; 21/21 `onclick` handlers defined; every
  `show()` target exists; every `startSession()` target exists; 28 sessions, every
  step has name/detail/tip; TODAY_PLAN picks valid; 8 loadProgress
  drift/corruption cases; save-failure reporting; calcDiet floor case (the exact
  C-1 inputs) and a normal case; weekMinutes future exclusion; streak sanity.
- Static checks: **0 duplicate IDs**; all **84** `getElementById` targets exist;
  20/20 labels associated; 0 `poster` attributes remain on `<video>` tags (170
  deferred as `data-poster`); manifest parses as valid JSON.
- Media URL liveness was **not** re-audited: this pass only *removed* URLs (cricket)
  and added none (the favicon is a data URI); the 552/552 result from this morning
  stands for the URLs that remain.

## 10. Could NOT be done in this pass (explicit)

1. **PWA icons / apple-touch-icon (P-1, P-5)** — binary files cannot travel the
   text-only snapshot push. Needs a 2-minute manual upload of the two existing
   PNGs to `app/` on this branch via github.com.
2. **Service worker (P-3)** — deliberately deferred to the backend/Capacitor phase.
3. **Heading-hierarchy and px→rem refactors (A-13, A-14)** — need visual regression
   checking on a device; unsafe blind.
4. **No live-device/browser test** was possible from this environment — player
   flow, rest timer, focus behaviour and the 320 px layout should get a 5-minute
   phone check before this branch is merged to `main`.
5. **Global-namespace refactor (§2)** — unsafe without device testing; recorded.
6. `play-store/` listing copy still describes the pre-upgrade app (noted this
   morning too) — outside this review's file scope.

## 11. Branch / workspace state after this push

- `MyNewBranch` gains one commit containing: `app/index.html` (review fixes +
  cricket removal), `app/manifest.json` (description), `README.md` (section list),
  `404.html` (new), `TECHNICAL-REVIEW.md` (new, this file).
- `main` is untouched at e63ee09 — the live site still shows the pre-review build
  **with** Cricket until Zabi chooses to merge.
- Locally, the working copies of those five files now differ from `main`;
  `review/` (backups, findings, test + transform scripts) is local-only working
  material and is not part of the repository.

---

## 12. Visual redesign — reference theme (2026-11-29, MyNewBranch only)

Owner supplied a reference image of a premium fitness app (dark green-black UI,
neon-green accent) and asked for the app to be coloured/designed like it. The
look was implemented with FitApp Zabi's own code and its existing verified stock
media only — no assets, branding or names were taken from the reference.
Delivered in two staged commits so the colour change was visible early:

- **Stage 1 — core colour theme** (commit `c1aaff4`): palette swap across the
  whole app + `theme-color`, favicon and web-manifest colours.
- **Stage 2 — components + preview fixes** (this commit): greeting header, hero
  card, Weekly Plan strip, activity rings, locked-card restyle, hero poster
  fallback and the single-entry weight chart.

### Palette
- Background: deep green-black `#06110B` with a subtle deep-green radial glow.
- Card surface `#0C1A11`, inset surface `#0A150E`, borders `#1E3325` / `#2A4634`.
- Primary accent: neon green `#00E676` → `#00C853` gradient. Primary buttons and
  CTAs (Start/play, player Next, small buttons, Pro button) are neon-filled with
  **dark text `#03150A`** — measured contrast 11.3:1 (gradient end 8.4:1), so the
  technical review's button-contrast win is preserved and improved.
- Text `#F2F7F3` (16.5:1 on cards), muted gray-green `#9DB4A6` (8.1:1 on cards),
  meta green `#8FD0A8` (10:1). Gold `#FACC15` is kept for PRO branding only.
- Cards/items are now large-radius (22–26px) with soft shadows; section icons
  sit in neon-tinted circular chips; inputs, progress bars, player detail/timer
  accents and focus outlines all use the neon accent.
- Bottom navigation: dark blurred bar; the Home button is a **raised circular
  neon-green button** (48px, dark ring + glow), other items muted, active item
  neon (PRO stays gold).

### New / restyled components
- **Greeting header**: avatar monogram circle ("FZ"), "Welcome back" + app name,
  and a round PRO shortcut button.
- **Home hero card**: the football hero video in a 26px card with a bottom
  gradient shade, "Start Your Workout" title, today's session as subtitle, and a
  white pill "Start Workout" button with a neon-green play circle (starts
  today's free session via the existing Today logic).
- **Weekly Plan strip**: seven day pills for the current week (real dates,
  Mon–Sun); today is filled neon with dark text. Tapping a day shows that day's
  plan from the app's existing `TODAY_PLAN` data under the strip.
- **Activity rings card**: three concentric rings (green/orange/blue) driven
  only by real saved data and real goals — steps today vs the user's step goal,
  active minutes this week vs the weekly goal, water today vs the water goal.
  Zeros when there is no data; nothing is invented.
- **Achievements**: earned badge chips now use the neon-green tint treatment.
- **Workout detail/player**: section hero media, exercise cards and the player
  inherit the new surfaces/radii; the player's main button is the neon
  "Start Now"-style CTA.

### Fixes from the preview click-through check
1. **Locked PRO tiles**: all 45 locked program cards no longer render their
   (never-loaded) video elements — 37 step-clip tiles and 4 hero-media tiles are
   hidden — and instead show a clean lock banner ("🔒 PRO") with the program
   name and PRO styling.
2. **Home hero black block**: the hero video now carries its verified poster in
   markup and the hero card itself has the same verified poster as a CSS
   background, so a still image is always visible before/if the video loads.
3. **Weight chart with one entry**: a single log now draws the point (dot +
   value + date) and the summary adds "Log 2+ entries to see your trend line."
   The trend polyline also switched to the neon accent.

### Verification
- `node --check` PASS; existing headless suite 29/29 PASS; extra headless
  checks for the new code 11/11 PASS (week strip renders 7 pills with today
  selected, rings legend set from saved data, single-weight chart draws a point,
  two-weight polyline intact).
- No "Cricket" reference reappeared; all pre-existing view ids, handlers and
  the localStorage schema are unchanged (9 new element ids added, none removed).
- File size after redesign: 258,192 bytes (was 246,057 before stage 1).
- Still no live-device visual test in this environment — a phone check of
  MyNewBranch (preview link) is recommended before merging to `main`.

## 13. Stage 7 preparation — Supabase sign-in, cloud sync & ads (2026-11-29, MyNewBranch only)

Prepared at Zabi's approval ("add sign-in" + "add ads"). Everything in this
stage is **built but inactive**: Zabi has no Supabase project and no AdSense
account yet, and no credentials were invented. The app behaves exactly as
before until he supplies the values listed at the end of this section.

### What was built

**Supabase readiness (Part A)**
- `supabase/migrations/001_init.sql` — versioned migration creating
  `profiles` (PK = auth user id), `workout_logs`, `weight_logs`,
  `personal_records`, `water_logs` (unique user+day, for upserts), indexes
  on user/date columns, and **RLS enabled on all five tables** with
  select/insert/update/delete policies restricted to the owner's rows
  (`user_id = auth.uid()`; `id = auth.uid()` for profiles). Header comments
  explain how to run it in the Supabase SQL Editor and warn never to expose
  the service-role key.
- CONFIG block at the top of the app script: `SUPABASE_URL`,
  `SUPABASE_ANON_KEY`, `ADSENSE_CLIENT` — all empty strings, with plain
  comments (anon key is public-by-design; service-role key must never go
  in the app or GitHub).
- **Account card** on the My Profile view (email + password, Register /
  Log in / Log out / Forgot password, message line with `aria-live`).
  - Unconfigured (current state): the card shows only an honest
    "Cloud sign-in is coming soon — your data stays on this device for
    now" note; the form is hidden. There is no fake login.
  - Configured: `supabase-js` v2 is lazy-loaded from the official jsDelivr
    CDN **only when the Profile view is opened**, then real auth calls are
    wired (`signUp`, `signInWithPassword`, `signOut`,
    `resetPasswordForEmail`) and every API success/error is shown to the
    user. Session restore uses `getSession` + `onAuthStateChange`.
- **Opt-in sync, default OFF**, stored under a separate localStorage key
  (`fitapp_sync_v1`) so the progress schema (`fitapp_progress_v1`, v:1)
  is untouched. The toggle is only reachable when signed in. When ON and
  signed in, **new** entries also go to Supabase: workout completion →
  `workout_logs` insert; weight save → `weight_logs` insert; water change
  → `water_logs` upsert of the day's total; PR save → `personal_records`
  insert. Uploads are fire-and-forget; a failure writes a visible note in
  the Account card ("data is safe on this device"). Local storage remains
  the source of truth; **no existing local data is ever uploaded**, and
  sync uploads only happen while an account session is active (restored
  when the Account area is opened).
- Privacy Policy updated to match reality: "by default nothing leaves
  your device", a bullet describing the optional account + Supabase sync,
  and an advertising bullet stating the web version currently shows no
  advertising (future ads would be Google AdSense). The Profile intro line
  no longer claims "no account" absolutely.

**Ads readiness (Part B)**
- Two `.ad-slot` containers (Home below the hero/weekly/rings block, and
  Diet & Fuel). CSS keeps them `display:none` (zero footprint) while
  `ADSENSE_CLIENT` is empty. When a client ID is configured, `initAds()`
  loads the AdSense script once and fills each slot with a standard
  responsive unit (`data-ad-format="auto"`, full-width responsive) under a
  visible "Advertisement" label. No fake or placeholder ad creative
  exists anywhere.
- `MONETIZATION.md` (repo root): how AdSense approval works (Zabi's
  action, not guaranteed), the **ads.txt limitation** of GitHub Pages
  project sites (a root ads.txt cannot be served from this repo;
  workarounds: user-site repo or a custom domain), honest traffic-first
  income framing with the $100 payout threshold, AdMob as the future
  in-app route (needs the Play Console app first), and exactly what to
  send Muse (the `ca-pub-…` ID) vs never send (passwords, keys).

**Setup doc (Part C)**
- `SUPABASE-SETUP.md` (repo root): step-by-step for Zabi — create the
  project (name, strong DB password he saves himself, Singapore/Mumbai
  region), copy Project URL + anon public key from Settings → API, run
  migration 001 in the SQL Editor, plus explicit never-share warnings for
  the service-role key and database password.

### Verification
- Pre-edit backup: `review/index-before-supabase-ads.html` (258,192 B).
- `node --check` PASS. Previous headless suite: **29/29 PASS** (no
  regressions; handlers/views/sessions/localStorage cases intact).
- New stage-7 headless suite: **39/39 PASS** — static checks (CONFIG
  consts empty, no hardcoded project URL or `ca-pub` ID, official CDN
  only, exactly 2 ad slots, account-card ids, legal wording, schema keys
  untouched) and runtime checks with empty config (boots clean, **zero**
  external scripts created at boot or by any local flow, account card in
  coming-soon state, ad slots never activated, sync calls safe no-ops
  writing nothing, toggle writes only `fitapp_sync_v1`, weight/PR/water
  local saves unchanged).
- NOT tested (cannot be, yet): real Supabase auth/sync and real AdSense
  fill — both require Zabi's accounts. No live-device visual test in this
  environment, as throughout.

### Exactly what Zabi must supply to activate
1. **Supabase Project URL** + **anon public key** (per SUPABASE-SETUP.md)
   → Muse fills CONFIG, he runs migration 001, sign-in + sync go live.
2. **AdSense publisher ID** (`ca-pub-…`), only if/when Google approves
   his account → Muse fills CONFIG and the two slots start serving real
   ads. Never send: service-role key, database password, any password.

### Update — project configured (2026-11-29, MyNewBranch only)
- Zabi created the Supabase project and supplied the Project URL and
  publishable (anon) key himself in chat. Both are now set in the app
  CONFIG (backup: `review/index-before-supabase-config.html`).
  `ADSENSE_CLIENT` remains empty — ads stay hidden.
- The Account card now shows the real Register / Log in form (no
  coming-soon note) and supabase-js lazy-loads when the Profile view
  opens. Verified headlessly: previous suite **29/29 PASS**, new
  configured-behaviour suite (`review/test_stage7_configured.js`)
  **23/23 PASS** — boots clean with zero external scripts, form shown,
  `createClient` called with the correct URL + publishable key, auth
  listener wired, cloud writes safe no-ops while signed out, sync still
  OFF by default, progress schema v:1 untouched, 0 cricket.
- Connectivity (status codes only): `GET /auth/v1/health` → **200**.
  `GET /rest/v1/` → **401** ("Secret API key required") — expected on
  new-style projects: the OpenAPI spec root requires the secret key; it
  is not used by the app. A read-only `GET /rest/v1/profiles` with the
  publishable key → **404 PGRST205** ("table not found in schema
  cache"), which proves the publishable key is accepted by PostgREST
  and only the tables are missing. No sign-up or writes were attempted.
- **Remaining step (Zabi):** run `supabase/migrations/001_init.sql` in
  the Supabase SQL Editor to create the five tables + RLS policies.
  After that, a full auth + RLS test (test user, own-rows-only checks)
  can be done, and sign-in/sync are fully live.
