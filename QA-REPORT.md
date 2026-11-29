# FitApp Zabi — QA Report (Master Upgrade, 2026-11-29)

App: single-file `app/index.html` → https://fitappzabi.github.io/Fitness-app/
Method: static analysis, `node --check`, headless logic smoke tests (Node + DOM stub),
full media-URL audit (real HTTP requests), three independent audit passes
(`AUDIT.md`, `audit-programs.md`, `audit-video.md`, `audit-code.md` in this folder).
Limitation: no live-browser click-through was available inside this environment; every
check below is code/logic/network-level and is stated as such. A visual pass on a phone
is still recommended before the Google Play submission.

## Checklist

| # | Check | Result |
|---|---|---|
| 1 | JavaScript syntax (`node --check` on extracted script) | ✅ PASS |
| 2 | Every `onclick` handler resolves to a defined function (21 handlers) | ✅ PASS — 0 dead buttons |
| 3 | Every `getElementById` target exists in the markup | ✅ PASS — 0 missing |
| 4 | Duplicate element IDs | ✅ PASS — none |
| 5 | Every `startSession('…')` target exists in SESSIONS (30 sessions) | ✅ PASS |
| 6 | Every `show('…')` target has a view (17 views) | ✅ PASS |
| 7 | Headless logic tests: streak, weekly minutes, time formatting, progress defaults, recommendation engine (4 profile scenarios), rest-timer durations (20s sport / 10s stretch) | ✅ PASS |
| 8 | Media URLs: 552 unique URLs requested over HTTP | ✅ 552/552 return 200; all 363 Mixkit videos return `video/mp4`; posters 196/197 (one Pexels poster 404 — its video loads; cosmetic) |
| 9 | Video ↔ exercise match (title-verified against sourcing pools) | ✅ 5 contradictory clips removed; 154 exact/close verified + 18 same-activity analogues remain; 73 steps show "🎬 Video coming soon" instead of a wrong clip |
| 10 | Player: no auto-complete | ✅ Timer end no longer advances; user must tap Next. Rest timer, set counter, elapsed timer, completion screen with actual duration + exercise count + est. kcal all present and wired |
| 11 | Progress persistence | ✅ localStorage (`fitapp_progress_v1`) — logs, steps, water, BMI, profile, weights, PRs, badges; labelled in-app as device-only storage |
| 12 | Calculators | ✅ Diet: Mifflin-St Jeor → kcal + protein/carbs/fat grams, estimate wording, profile pre-fill. BMI unchanged and valid |
| 13 | Pro honesty | ✅ Prices unchanged ($0.49 / $5 / $50); plan taps only reveal the "activates at Google Play launch" note; no checkout, no card fields, no fake success |
| 14 | Program consistency | ✅ All Week-1 summaries now match their detailed sessions; Cycling is 32 sessions; Gym is a specified 6-day PPL (Days 1–3 detailed, Days 4–6 defined repeats) with a stated 3-day fallback; Running long-run ladder re-graded (35→45→60); Cricket scoring made consistent (targets out of 24 over 4 overs); Yoga promises corrected to the real 45-min peak |
| 15 | Safety content | ✅ "⚠️ Safety first" block in all 6 sport sections; medical disclaimer in Profile and Legal views |
| 16 | Privacy Policy + Terms of Use | ✅ New in-app Legal view, reachable from Home and My Progress; wording matches reality (local storage only, no accounts, no tracking) |
| 17 | Accessibility | ✅ `:focus-visible` outlines, keyboard operability (tabindex + Enter/Space) for clickable cards/plans, `prefers-reduced-motion` support, ≥40px stepper targets, aria labels on tracker inputs |
| 18 | Performance | ✅ Section hero videos lazy-load only when their section opens (7 heroes converted); demo clips remain scroll-triggered (`preload="none"` + IntersectionObserver); images lazy |
| 19 | Responsive layout | ✅ Mobile-first preserved; ≥768px: 3-column card grids, 6-stat dashboard row, 860px content width; ≤380px dashboard falls back to 2 columns |
| 20 | Branding | ✅ "FitApp Zabi" in page title, header, web-app manifest and root page; tagline "by Zabi" retained in footer/Pro |

## Numbers
- Player steps: 245 total · **172 with a verified clip (70.2%)** · 73 "Video coming soon"
  (before upgrade: 177 with clips, 5 of them wrong; wrong clips removed, none invented).
- Pro named sessions: **196** (Football 40 · Gym 36 · Running 32 · Cycling 32 · Cricket 32 · Yoga 24),
  matching the Pro page claim.
- Broken links/media after fixes: **0** video URLs broken; 1 poster image 404 (cosmetic, video works).

## Could NOT be completed (honest list)
1. **No new clips sourced for the 73 text-only steps.** For these movements (named yoga
   poses, most face exercises, wrist/finger specifics, some stretches) no legally usable,
   title-verifiable stock clip was found in the existing verified pools; per the rules,
   steps were left as "Video coming soon" rather than filled with unrelated footage.
   Finding more requires a fresh sourcing round against Pexels/Pixabay/Mixkit/Wikimedia.
2. **No live-browser/device visual test** was possible from this environment — layout was
   verified by code inspection and headless logic tests only. Recommend a 5-minute phone
   check (player flow, rest timer, dashboard) before announcing the update.
3. **Locked Pro weeks remain written detail, not playable guided sessions** — only Week 1
   of each program plays in the player (the established free-preview model, now described
   honestly in-app). Converting all 196 sessions into player data is a separate project.
4. **One Pexels poster image 404s** (photo 1547248, Gym Week 7 card) — the video itself
   loads and plays; left as-is rather than swapping in an unverified image.
5. Play Store listing copy in `play-store/` still describes the pre-upgrade app and should
   be refreshed before the Play submission (not part of this push's app changes).
