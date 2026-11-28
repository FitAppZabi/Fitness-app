# Fitness App — Plan (Zabi's project)

Decided: 2026-11-28 (voice call). Built via GitHub — code lives in a repository on Zabi's own GitHub account (trust28493-dot, connected to Muse the same day). Final installable builds via GitHub Actions.

## What the app must cover (Zabi's list, complete)
1. **Gym** — workouts / training
2. **Yoga**
3. **Dance** — dance fitness
4. **Cycling**
5. **Running**
6. **Football** ⭐ — **MAIN FOCUS: football training** (Zabi, 2026-11-28: "zyada focus football training ke upar karo") — the football section gets the deepest training content; the other six categories stay, but football training leads the app.
7. **Cricket**

All seven categories are required — "ye sab fitness mein hona chahiye."

## Status
- GitHub account: created Nov 28, 2026 (trust28493-dot), free Copilot ready.
- GitHub ↔ Muse connection: DONE (verified Nov 28 evening).
- Repository selection for the Muse GitHub App: Zabi completed the install step Nov 29 ~00:00 Dubai ("ho gaya").
- ⚠️ Creating a brand-new repository through the connector FAILED (GitHub App permission: "Resource not accessible by integration") — GitHub does not let the app create repos. Workaround used: Zabi created the empty repo himself at github.com/new.
- ✅ **Repository LIVE: https://github.com/trust28493-dot/fitness-app** — Zabi created it Nov 29 ~00:02 Dubai; Muse verified it empty + accessible, then pushed the initial scaffold (commit 3b76f5b63c6721905127269c8c7aec938a8528ac, branch main): README.md, APP-PLAN.md and content/ folders for all 7 sections (football training first, with training areas + build list). Push verified by reading the football file back from GitHub.
- Next step: decide platform (phone app vs Windows first) and UI language, then build the football training content/code.

## Platform decision
- **Mobile first** (Zabi, 2026-11-29: "Mobile ka liya bano"). First version: a mobile web app in `app/` (opens on the phone like an app, can be added to the home screen). A store APK via GitHub Actions/Capacitor is a later step.
- UI language: English (working default for a wide audience — not yet explicitly confirmed by Zabi).

## Open questions (to settle with Zabi)
- Per category: plans only, or also activity tracking (distance/time/calories)?
