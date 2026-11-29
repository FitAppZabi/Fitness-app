# FitApp Zabi — Master Upgrade Audit (2026-11-29)

Consolidated audit performed before implementation (inspect → fix → test → deploy).
Sources: full read of `app/index.html` (1,755 lines), `audit-programs.md` (program audit),
`audit-video.md` (media audit), `audit-code.md` (code audit) in this folder.

## Baseline state found
- Single-file app `app/index.html`; 17 views after upgrade (15 before + Profile + Legal).
- 30 guided sessions, 245 player steps: **177 with verified clips, 68 text-only** (no
  title-verifiable clip exists for those movements — named yoga poses, most face
  exercises, wrist/finger specifics, some stretches/bodyweight moves).
- Pro: 6 programs. Advertised named sessions: Football 40, Gym 36, Running 32,
  Cycling 31 (1 short), Cricket 32, Yoga 24 = 195 real vs "196" claimed on the Pro page.
- Progress: localStorage (workouts, steps, water, BMI snapshot, badges, weekly-goal ring).
- Diet: Mifflin-St Jeor calculator (calories + protein only), 3 sample meal days.

## Defects found (all fixed unless noted)
### Branding / structure
1. App still branded "FitApp" in title/header/manifest/root page → "FitApp Zabi".
2. No Privacy Policy / Terms inside the app → new Legal view (accurate local-storage wording).
3. No onboarding/personalization at all → new My Profile view + recommendation engine.
4. Home lacked a real dashboard (no welcome, no water/steps/calories at a glance,
   no Continue Workout, no recommendations) → dashboard added, all widgets live from saved data.

### Workout player
5. Step timer **auto-advanced** after finishing (master prompt forbids auto-completing) → removed;
   user must tap Next. Timer end now shows "tap Next when you have finished".
6. No rest timer → rest screen between steps (20s, 10s for stretching/face/hand), +10/−10, skippable.
7. No set tracking → set counter parsed from step detail ("3 sets…"), with a "Set done" button.
8. No elapsed workout timer → live elapsed clock; completion logs **actual** minutes
   (was: nominal session minutes) and shows exercises completed + actual duration + est. kcal.
9. Steps without a video silently hid the media area → explicit "🎬 Video coming soon" placeholder.
10. Player video had no controls → native controls added (play/pause, fullscreen, replay).
11. 26 invalid `poster="None"` attributes + 4 `p:"None"` step fields → removed/emptied.

### Programs (from audit-programs.md)
12. Pro page claim "196 Pro sessions, fully written out" was wrong (195 real, locked weeks
    are named-session detail, not full text) → claim rewritten honestly; Cycling fixed to 32.
13. Gym: intro promised "PPL twice a week (or a 4-day version)" but weeks listed 3 sessions —
    neither model was implemented → now a clearly specified **6-day PPL**: Days 1–3 detailed,
    Days 4–6 defined repeats with named dumbbell variations +1 rep/set, Day 7 rest; 3-day
    fallback stated. Metas corrected (11 locked weeks). Week-1 summary fixed (pull-ups/row swap,
    plank restored). Progression rule unified (target reps → +2.5 kg upper / +5 kg lower).
    Week 3 Push regained pushdowns. Week 4 retitled (was "Deload Check" but highest volume)
    with a real deload instruction.
14. Football: intro promised a test "at the end of every week" (tests only W1/W5/W7/W8) → corrected;
    Week 1 training days relabelled to the Mon/Tue/Wed/Fri/Sat pattern used by Weeks 2–8;
    TODAY_PLAN updated to match; W6 Wed "skills at speed, low intensity" contradiction rewritten;
    Nordic-curl safety cue added; deload rule added to intro.
15. Running: Week-1 summary contradicted the detailed sessions on all 4 runs → rewritten to match;
    map promised a 75-min Week-7 long run that never existed → map corrected (peak 60 min, W6);
    long-run ladder re-graded W4 35 → W5 45 → W6 60 (was 35 → 55 → 65, a +57% jump).
16. Cycling: Week 1 had only 3 rides (31 total) and its summary described different rides than the
    detail → bike-fit session promoted to Session 4 (32 total), summary rewritten to match detail;
    "ride 3 hours" outcome → "over 2 hours" (longest programmed ride ≈ 2h15); W3 Ride 2 renamed
    from a verbatim repeat ("Sweet-spot intro") to "Sweet-spot build" with an RPE alternative to FTP %.
17. Cricket: batting audit said 30 throwdowns for 10+10 → 20. Stock-ball targets "18/20 of 24"
    over 6 overs (36 balls) were unscoreable → changed to 4 overs (24 balls), consistent with
    Week 1 audit and Week 8 re-test. Week 1 had no Yo-Yo baseline although W4/W8 reference it →
    baseline added to W1 Session 4 + summary. Full-map W7/W8 labels were swapped vs actual
    week titles → corrected. Unlock rule clarified (tests repeat within two weeks).
18. Yoga: Week 1 double-counted (flow "4× this week" + a separate 4-session list) → flow is now
    explicitly Session 1 of the four. "60-minute peak flow" promise never delivered (max 45 min)
    → intro/map corrected to 45 minutes. Meta "4–5 sessions/week" → 4. Savasana unified at 5 min.
19. Safety: **zero** of the 6 sport sections had a safety block → a "⚠️ Safety first" block added
    to all six (helmet/traffic for cycling, spotter rule for gym, inversion contraindications
    for yoga, helmet/pads + bowling-load for cricket, etc.).
20. `footballFree` declared 34 min but its timed steps alone total 37 → declared 45 min.
21. `gymFree` (full-body) contradicted the section's 3-day PPL free split → clarifying note added
    under the Gym start button.

### Progress / Diet
22. No weight history or chart → Weight Log with SVG line chart + change summary.
23. No weekly activity chart → 7-day minutes bar chart.
24. No personal records → PR log (add/delete), stored locally.
25. Diet calculator gave no carb/fat targets → full macro split (protein/carbs/fat grams),
    with stronger estimate honesty wording; calculator pre-fills from the saved profile.
26. No budget alternatives in meal plans → "Budget-Friendly Swaps" item added.

### Video audit outcome (from audit-video.md)
27. **Zero broken media URLs**: all 552 unique URLs (Mixkit 363, Wikimedia 145, Pexels 44)
    returned HTTP 200; all 363 Mixkit video URLs return `video/mp4`. Posters: 196/197 load
    (1 Pexels poster 404s but its video loads — cosmetic only).
28. **5 player clips contradicted their step** (pool notes explicitly say the footage is a
    different movement) → clips removed; those steps now show "Video coming soon":
    cricketPro1 Fielding Pick-Up & Throw (LBW-appeal footage), yogaPro1 Pigeon / Chair Pose /
    Boat Pose (generic stretching), runningPro1 Easy Cool-Down Run (runners standing exhausted).
    One inline programme clip (step-ups reused for a sprint-deceleration drill) also removed.
29. Final player coverage: **172/245 steps with clips (70.2%)** — of those, 154 are
    title-verified exact/close matches and 18 are same-activity generic analogues
    (e.g. generic dumbbell work for lateral raises; listed in audit-video.md §4b);
    **73 steps are honestly text-only** with the "Video coming soon" placeholder.
    Before this upgrade: 177/245 clips, of which 5 were wrong.

## Not defects / by design (verified)
- Locked Pro weeks show real named sessions as teasers; only Week 1 of each program is a
  playable guided session. This is the established preview model and is now described
  honestly on the Pro page.
- Rep-based steps (e.g. bench press 3×8) intentionally have `s: 0` (no countdown);
  declared session minutes are realistic estimates including untimed rep work.
- Steps data is complete: every step in all 30 sessions has a name, detail and coach tip.
