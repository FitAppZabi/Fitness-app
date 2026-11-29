# FitApp Zabi — Monetization Notes (Ads)

Plain-English notes on how ads would work in FitApp Zabi, what is already
prepared in the code, and what only Zabi can do. **No income is promised
anywhere in this document — ads only pay when real people actually use
the app.**

---

## What is already prepared in the app

- Two ad slots exist in the code: one on **Home** (below the hero/weekly
  area) and one on the **Diet & Fuel** screen.
- Both slots are **completely invisible today** — zero height, nothing
  rendered. They only activate when an AdSense client ID is added to the
  app config (`ADSENSE_CLIENT` in `app/index.html`).
- When activated, each slot is clearly labelled **"Advertisement"** and
  loads a standard responsive Google AdSense unit. There are no fake or
  placeholder ads in the app, ever.

## Web ads = Google AdSense (Zabi's action)

1. **You** must create the account: go to **https://adsense.google.com**,
   sign in with your Google account, and submit the site for review.
2. **Approval is Google's decision and is not guaranteed.** Google checks
   that the site has enough original content and follows its policies.
   New, low-traffic sites are commonly asked to grow first.
3. After approval, Google gives you a **publisher ID** that looks like
   `ca-pub-1234567890123456`. **Send only that ID to Muse** and he will
   switch the slots on. (If you also create manual "Display ad" units in
   AdSense, you can send their slot IDs too and Muse will wire them in.)
4. **Never send Muse:** your Google password, any verification codes, or
   any bank details. AdSense pays **you** directly — Muse never touches
   the money or the account.

### The ads.txt problem on GitHub Pages (important, honest)

- AdSense asks sites to publish an `ads.txt` file at the **root** of the
  domain: `fitappzabi.github.io/ads.txt`.
- Our site is a **project page** — it lives under
  `fitappzabi.github.io/Fitness-app/`. A file in this repository can only
  ever appear under `/Fitness-app/`, never at the root, so we **cannot**
  publish a valid root `ads.txt` from this repo.
- Workarounds, when the time comes: (a) create the separate
  `fitappzabi.github.io` user-site repository just to host the root
  `ads.txt`, or (b) use a **custom domain** (best long-term — also looks
  more professional to AdSense reviewers and users).
- Missing `ads.txt` does not always block ads, but Google warns it can
  seriously reduce advertiser demand. This is a known limitation, not
  something Muse can code around from inside this repo.

## Honest money talk

- Ads pay per **thousand views** (RPM) and per click. For fitness/health
  content with mostly US traffic, RPM is often quoted somewhere in the
  **$5–$30 per 1,000 pageviews** range — but it swings wildly with
  country, season and advertiser demand. Treat that as a rough landscape,
  **not** a forecast for this app.
- The real formula is simple: **traffic first, money second.** With a few
  hundred visits a month, earnings would be pocket change — cents to a
  few dollars. AdSense also only pays out once your balance reaches
  **$100**, so early on the balance would sit below the payout line.
- Conclusion: ads are worth switching on once the app has steady users,
  but they are **not** a shortcut. The Pro subscriptions ($0.49 / $5 /
  $50 via Google Play) remain the main planned income; ads are a bonus
  on top.

## Android app ads = AdMob (later)

- Inside the future **Android app**, web AdSense units are not used —
  Google requires **AdMob** for in-app ads.
- AdMob needs the app to exist in the **Google Play Console** first
  (your $25 developer account + the app listing). So the order is:
  Play Console → app published → AdMob account → ad unit IDs → Muse
  wires them into the native build.
- The iOS app would use the same AdMob account/units system when it
  comes.

## Checklist for Zabi

- [ ] Create AdSense account and submit the site (your action).
- [ ] If approved, send Muse the `ca-pub-…` publisher ID (safe to share).
- [ ] Decide on the ads.txt route (user-site repo or custom domain).
- [ ] Later, for the Android app: Play Console first, then AdMob.
