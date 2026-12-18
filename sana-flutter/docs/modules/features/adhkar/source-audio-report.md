# Source & Audio Report: Adhkar-json Evaluation

> **Date:** 2026-12-16
> **Status:** Evaluation — developer has not selected categories yet
> **Source:** `C:\Users\mahmo\Downloads\Adhkar-json-main` (local copy of github.com/Alsarmad/Adhkar-json)
> **Claimed origin (per source README, unverified):** texts from *Hisn al-Muslim* by Sa'id ibn Wahf al-Qahtani; recitation by Hamad al-Durahem

## 1. Inventory of the source (measured locally 2026-12-16)

| Item | Value |
|---|---|
| `adhkar.json` | 1 file, 0.14 MB — array of **132 categories**, **267 items** total |
| `audio/` | 398 files, 184.02 MB (397 `.mp3` = 183.78 MB, plus one stray extension-less file `ar_7esn_AlMoslem_by_Doors_053`, 248.8 KB) |
| Per-item audio (one file per dhikr `audio` ref) | 116.16 MB referenced, **0 missing references** |
| Per-category audio (one full track per category) | 68.08 MB, all 132 tracks present |
| File sizes | average 473.5 KB, min 177.6 KB, max 5.2 MB |
| Other files | `README.md`, one PNG screenshot, one GitHub workflow file |

Per-category breakdown (items, per-item audio size, category-track size) is in the Appendix.

Largest categories by per-item audio:

| Cat ID | Items | Per-item audio | Category track |
|---|---|---|---|
| 1 | 24 | 12.4 MB | 5.1 MB |
| 2 | 13 | 8.8 MB | 3.9 MB |
| 3 | 4 | 6.3 MB | 3.1 MB |
| 27 | 8 | 5.5 MB | 2.5 MB |
| 18 | 6 | 5.1 MB | 2.4 MB |
| 26 | 11 | 5.4 MB | 2.3 MB |
| 130 | 12 | 5.6 MB | 2.1 MB |
| 55 | 4 | 2.4 MB | 1.2 MB |

Category themes (from the source README list): morning/evening, sleep, waking up, restroom,
ablution, home leaving/entering, mosque, adhan, clothes, prayer supplications (opening, bowing,
prostration, tashahhud, istikhara…), anxiety/grief/debt/whispering, children, sickness/death/
funerals/graves, wind/rain/thunder/moon, food/drink/sneezing, marriage, anger, gatherings,
travel, hajj/umrah, forgiveness and tasbih virtues — 132 categories in total. The developer
selects category IDs from the Appendix; nothing is adopted before that selection.

## 2. Text-model differences vs. the current vendored JSON

The current app assets (`assets/json/azkar/`, 24 files, 190 items, 95.1 KB) and this source are
**not drop-in compatible**. Adopting any category from the new source requires a transformation:

- Segmenting differs: e.g. Ikhlas+Falaq+Nas are **one combined item** (count 3) here vs. three
  items in the current assets; Qur'anic text is wrapped in `﴿ ﴾` with `*` separators.
- Editorial markup differs: texts carry `((…))` occasion labels and `[reason…]` brackets inline;
  the current split (`text` + separate `description` virtue field) must be reconstructed.
- Wording/word-breaks differ in places, so every adopted text needs verifier review regardless.
- The C-11/C-12 text passes (line break after full basmala/istia'dha; tashkeel stripping for
  non-Quranic text) would apply on the **transformed output**, with the keep-list rechecked.

## 3. Release-size impact

Baseline (per `project.md`): ~15 MB delivered per ABI at launch. Audio assets are not per-ABI,
so embedded audio adds its full size to every install download.

| Scenario | Added size | Approx. first-download size | Notes |
|---|---|---|---|
| Current JSON only (today's assets) | +95 KB | ~15 MB | Text-only, offline |
| New source JSON only (all 132 categories, no audio) | +0.14 MB | ~15 MB | Still negligible |
| Embedded per-item audio, **all** categories | +116.2 MB | ~131 MB | 267 items playable individually |
| Embedded per-category tracks only, all | +68.1 MB | ~83 MB | No per-dhikr playback; whole-category audio only |
| Embedded **everything** (items + category tracks) | +184.2 MB | ~199 MB | Duplicates content; not recommended |
| Embedded per-item subset: morning & evening (cat 1) | +12.4 MB | ~27 MB | Almost doubles download |
| Subset + sleep (cat 2) | +21.3 MB | ~36 MB | |
| Subset + waking up (cat 3) | +27.5 MB | ~43 MB | |
| Subset + after-prayer (cat 26) | +32.9 MB | ~48 MB | |

Formula for any selection: added MB = sum of the chosen categories' per-item audio (Appendix).
Even a small core subset (morning/evening + sleep + waking ≈ 27.5 MB embedded) is ~2× the current app size,
which is why download-on-demand is the default recommendation below.

## 4. Hosting options for audio (if adopted)

Limits searched on 2026-12-16; pricing pages change — re-verify at decision time.

| | Embedded in app | GitHub (repo / release / raw) | Supabase Storage | Firebase Storage |
|---|---|---|---|---|
| Added install size | Full audio size (§3) | 0 | 0 (lazy download/cache) | 0 (lazy download/cache) |
| File limits | Play packaging limits apply; large bundles may need asset packs (unverified) | Single file blocked >100 MiB (docs); our max file is 5.2 MB; ~1 GB repo size is the recommended ceiling | Free plan: 1 GB storage, 50 MB max file; 10 GB bandwidth (5 GB cached + 5 GB uncached) per docs | Free-tier status for Cloud Storage is unclear in current sources (Spark quota reportedly removed for Storage in Feb 2026; Blaze includes 5 GB-months) — **unverified** |
| Bandwidth cost | None | No SLA; GitHub is not a binary CDN — heavy app-media use risks throttling/fair-use enforcement | Overage beyond quota billed per GB (storage overage listed $0.0213/GB on paid plans) | Downloads billed per GB on Blaze ($0.12/GB in third-party summaries) — **unverified** |
| Offline | Perfect | Needs download + cache | Needs download + cache | Needs download + cache |
| Control/revocation | None after release (fixes need a new release) | Can replace files, but cache busting is manual | Versioned paths + cache policy | Versioned paths + cache policy |
| Fit here | Only for a tiny, must-be-offline subset | **Not recommended** for production app delivery | **Recommended if audio is adopted**: public-read bucket for static files, per-category download-once + local cache | Only if Firebase is adopted project-wide for other reasons (not currently decided) |

Egress sanity check (Supabase free 10 GB/month bandwidth): at 116 MB full-library per user that is
~86 users/month; at a 21 MB subset (cats 1+2) ~470 users/month. Beyond that, paid-plan
bandwidth (250 GB on Pro per pricing page snippet) applies.

## 5. Security & rights

- **Embedded:** no network attack surface, but audio files are trivially extractable from the
  APK/AAB by anyone, cannot be revoked or corrected without a release, and Play size policies apply.
- **Remote public bucket:** files are world-readable/hotlinkable — anyone can consume your bandwidth
  budget. Mitigations: short-lived signed URLs (requires a backend function to mint them — never
  embed a service-role key in the app), unguessable/versioned paths, cache headers, and spending
  alerts. The app's own use is download-once per category with a local cache and a size cap.
- **GitHub:** public by design, no access control, no spending protection.
- **Rights (blocker for shipping audio):** the source README states the files have "no usage
  license, do whatever you want for free." That sentence does **not** grant rights held by the
  reciter, the book's publisher, or any original producer, and a GitHub repo cannot transfer
  rights it does not hold. Treat audio rights as **unverified** from the repository alone. On 2026-12-16 the developer
  stated he is certain the rights are fine; that is recorded as his assertion and his
  responsibility, not as an independent verification by this project.
  The same verifier/licensing check applies to adopted texts (see discovery G-03).

## 6. Recommendation & next step

1. Developer picks category IDs from the Appendix (full list) — text-only, or text+audio per pick.
2. Compute exact subset size from the Appendix; decide embedded vs. Supabase download-on-demand
   with those numbers (default: remote per-item audio, download-once + cache).
3. Resolve audio rights before any audio ships.
4. Transform adopted texts into the sana model (separate description, C-11 line breaks, C-12
   tashkeel pass) with named-verifier review; per-item playback state then joins the reading UI
   work in the spec phases.

## Developer selection (preliminary, 2026-12-16)

Decisions: per-item audio only — full-category tracks are excluded. Category 1 (morning &
evening) stays combined as a single type, exactly as in the source (developer cancelled the
split idea on 2026-12-16). Matching against the current vendored morning/evening assets showed
its 24 items are the shared morning-and-evening set.

With per-item audio (~35.0 MB unique):

| Cat | Category | Items | Audio MB |
|---|---|---|---|
| 1 | Morning & evening (combined, as in source) | 24 | 12.44 |
| 2 | Sleep | 13 | 8.82 |
| 3 | Waking up | 4 | 6.29 |
| 13 | Adhan | 5 | 1.94 |
| 27 | After prayer | 8 | 5.50 |
| | **Total unique audio** | | **34.99** |

Text-only (no audio), merged types:

| Merged type (proposed name) | Source cats | Items |
|---|---|---|
| Ablution (الوضوء) | 6 + 7 | 4 |
| Home (المنزل) | 8 + 9 | 3 |
| Mosque (المسجد) — assumed merge | 10 + 11 + 12 | 3 |
| Clothes (اللبس) — assumed merge | 14 + 15 + 16 + 17 | 5 |
| Prayer supplications (أدعية الصلاة, merged under istiftah) | 18–26 | 39 |

Embedding the selected ~35 MB would take first download from ~15 MB to ~50 MB; hosting with
download-once-per-category keeps install size unchanged (see §4). Everything not listed above
is excluded from the adopted copy (the Downloads source folder itself is never modified).

## Revised selection v2 (2026-12-16 — supersedes the preliminary selection above)

Developer changes: adhan (13) deleted entirely; audio kept only for cats 1 and 27 (sleep/waking
become text-only); in the text-only section only mosque, clothes, and prayer supplications are
kept (ablution and home are dropped); the mosque/clothes merge assumptions and the
"أدعية الصلاة" name are confirmed.

With per-item audio (source bitrate measured locally: ~96 kbps on all sampled files):

| Cat | Category | Items | Audio MB @96kbps |
|---|---|---|---|
| 1 | Morning & evening (combined) | 24 | 12.44 |
| 27 | After prayer | 8 | 5.50 |
| | **Total** | **32** | **17.94** |

Text-only: sleep (2, 13 items), waking up (3, 4 items), mosque merged (10+11+12, 3 items),
clothes merged (14–17, 5 items), prayer supplications merged (18–26, 39 items).
Deleted from the adopted copy: adhan (13), ablution (6+7), home (8+9), all unselected
categories, and all full-category tracks. Result: 7 types, 96 items.

Recompression (local ffmpeg re-encode; duration unchanged, size scales with bitrate):

| Target | Projected size for the 17.94 MB selection | Saving |
|---|---|---|
| 64 kbps MP3 mono | ≈ 12.0 MB | −33% |
| 48 kbps AAC (m4a) mono | ≈ 9.0 MB | −50% |
| 32 kbps Opus/MP3 mono | ≈ 6.0 MB | −67% (noticeable quality loss on recitation detail) |

Recommendation: batch re-encode locally with ffmpeg (e.g. MP3 64 kbps mono 22050 Hz for maximum
compatibility, or AAC 48 kbps for smaller size at similar speech quality). Upload-to-website
compressors are not recommended (file-size limits, privacy of uploads, inconsistent quality,
advertising/watermarks). Embedded at 64 kbps the selection adds ~12 MB (~27 MB first download);
hosting with download-once-per-category still keeps install size at baseline. Decision pending.

**Executed 2026-12-16** in the working copy `other/Adhkar-json-main` (repo root): `adhkar.json`
filtered to the 20 selected categories (96 items), and 366 unwanted audio files (166.08 MB)
deleted, leaving exactly the 32 per-item files of cats 1 + 27 (17.94 MB). The JSON was rewritten
by script (2-space indent); categories are **not yet merged** into the merged types above —
merging/transforming happens with the spec's data-prep phase. Note: the Downloads copy of the
source no longer exists on this machine (presumably moved by the developer before the cleaning).

**Transform executed 2026-12-16** in the same copy: merged into 7 final types — أذكار الصباح
والمساء (24), أذكار النوم (13), أذكار الاستيقاظ من النوم (4), أذكار المسجد (3, merged),
أذكار اللبس (5, merged), أدعية الصلاة (39, merged), الأذكار بعد السلام من الصلاة (8) — with
categories and items re-id'd, editorial `(( ))` wrappers removed, trailing `[...]` annotations
extracted to `description` (7 items), full-basmala/istia'dha line breaks inserted, tashkeel
stripped outside Quranic spans/segments (kept inside ﴿ spans and known verse openings), and the
32 audio files renamed to `morning-evening_01..24.mp3` / `after-prayer_01..08.mp3` with JSON
refs updated. A pre-transform backup of the filtered JSON is kept outside the repo
(opencode temp). Verifier approval is still required before production.

**Restructured 2026-12-16** to mirror the sana assets layout (`sana-flutter/assets/json/azkar/`):
one JSON file per type (`morning_evening.json` 24, `after_prayer.json` 8, `sleep.json` 13,
`waking_up.json` 4, `mosque.json` 3, `clothes.json` 5, `prayer_supplications.json` 39) plus a
`categories.json` index (`key`/`title`/`card_title`) in the new order — after-prayer is #2 and
renamed أذكار بعد الصلاة, waking-up renamed أذكار الاستيقاظ — with global sequential item ids
1..96. The single `adhkar.json` was removed after writing (merged backup kept in temp).

**Compression executed 2026-12-16 (correction to the projections above):** ffmpeg actually
measures the source files at **128 kbps stereo, 44.1 kHz** (the earlier ~96 kbps header estimate
read only the first frame). All 32 selected files were batch re-encoded locally (ffmpeg binary
kept in temp, no system install) to **64 kbps mono MP3, 22050 Hz**: 17.94 MB → **6.69 MB (−63%)**
(morning-evening 4.51 MB / 24 files, after-prayer 2.18 MB / 8 files), durations preserved,
decode-verified on samples; originals backed up in temp (`audio-originals-96k` folder name kept
from the estimate). Embedded, the audio now adds ~6.7 MB to first download instead of ~18 MB. **Final (2026-12-16, developer's choice of 32 kbps):** all 32 files were re-encoded from the backed-up originals with denoising **before** compression (ffmpeg `anlmdn` + high/low-pass, then 32 kbps mono MP3 22050 Hz) = **3.35 MB total (−81%)**; measured pause noise-floor RMS fell from −51.4 dB to −64.4 dB (~13 dB) with integrated loudness preserved (−13.4 → −13.8 LUFS on the trial file). The FFT denoise filter (`afftdn`) measured no improvement and was not used. Trial files remain in `audio-trials/` for listening comparison. On 2026-12-16 the old trial files were deleted and regenerated from the original only with stronger settings: `anlmdn` strong1 (window 11, strength 0.005) and strong2 (window 15, strength 0.01) measured pause RMS −66.1 dB (vs −64.4 dB for the applied mild setting and −51.4 dB original) with loudness preserved (−13.8 LUFS); `afftdn` at its strongest legal noise floor (nf=−20) again measured no improvement (−50.0 dB). The folder's 32 files remain at the mild denoised 32k until the developer picks a level by ear. The developer reported hearing no perceptible difference between the denoise levels; diagnosis: the annoying artefacts are mostly MP3-at-32k compression distortion rather than source hiss (original pause floor already −51.4 dB, and voice masks pause hiss during recitation). Two codec trials were added from the original with the mild denoise chain: Opus 32 kbps (316 KB sample, ≈3.5 MB projected total) and AAC 48 kbps (453 KB sample, ≈6.2 MB projected), both decode-verified with durations preserved — final codec choice pending the developer's listening. **Decision (2026-12-16):** after listening, the developer chose the smallest overall — the denoised MP3 32 kbps already applied to all 32 files (3.35 MB total, verified: 32 files, mono 22050 Hz) — superseding the Opus/AAC trials; no folder change was needed. Embedding was then confirmed (no Supabase or other hosting for audio, no zip layer), and the `audio-trials/` folder (8 files, 9.19 MB) was deleted on 2026-12-16 after serving its comparison purpose. A further zip layer was measured on 2026-12-16: zipping the 32 MP3s (3.35 MB) yields 3.29 MB — only ~2% saved, because MP3 is already compressed — while forcing extract-before-play and potentially doubling on-device storage (archive + extracted cache). Recommendation: embed the MP3s as-is; embedding adds ~3.4 MB to first download (~15 MB baseline → ~18 MB), texts add ~0.04 MB. Listening-trial samples of `morning-evening_01` were produced in `audio-trials/` (original 128k stereo = 1316 KB; 64 kbps mono = 585 KB, −56% on the sample; 32 kbps mono = 293 KB, −78% on the sample; durations all ≈74.8 s) for the developer to choose the degree by ear. Projected selection totals: 64 kbps = 6.69 MB measured (−63%), 32 kbps ≈ 3.3 MB (−81% vs original; half the 64 kbps total because the same durations at half the bitrate — trial sample: 293 KB vs 585 KB).

## Appendix: per-category inventory

Generated locally from `adhkar.json` + `audio/` on 2026-12-16. `ItemAudioMB` = sum of the
category's per-item mp3 files; `CatTrackMB` = the single full-category track.

| CatID | Category | Items | ItemAudioMB | CatTrackMB |
|---|---|---|---|---|
| 1 | أذكار الصباح والمساء | 24 | 12.44 | 5.09 |
| 2 | أذكار النوم | 13 | 8.82 | 3.85 |
| 3 | أذكار الاستيقاظ من النوم | 4 | 6.29 | 3.1 |
| 4 | دعاء دخول الخلاء | 1 | 0.24 | 0.24 |
| 5 | دعاء الخروج من الخلاء | 1 | 0.2 | 0.2 |
| 6 | الذكر قبل الوضوء | 1 | 0.21 | 0.21 |
| 7 | الذكر بعد الفراغ من الوضوء | 3 | 1.01 | 0.47 |
| 8 | الذكر عند الخروج من المنزل | 2 | 0.79 | 0.41 |
| 9 | الذكر عند دخول المنزل | 1 | 0.3 | 0.3 |
| 10 | دعاء الذهاب إلى المسجد | 1 | 0.87 | 0.87 |
| 11 | دعاء دخول المسجد | 1 | 0.37 | 0.37 |
| 12 | دعاء الخروج من المسجد | 1 | 0.3 | 0.3 |
| 13 | أذكار الآذان | 5 | 1.94 | 0.78 |
| 14 | دعاء ُلبْس الثوب | 1 | 0.25 | 0.25 |
| 15 | دعاء ُلبْس الثوب الجديد | 1 | 0.3 | 0.3 |
| 16 | الدعاء لمن لبس ثوبا جديدا | 2 | 0.56 | 0.3 |
| 17 | ما يقول إذا وضع ثوبه | 1 | 0.21 | 0.21 |
| 18 | دعاء الاستفتاح | 6 | 5.13 | 2.38 |
| 19 | دعاء الركوع | 5 | 1.45 | 0.57 |
| 20 | دعاء الرفع من الركوع | 3 | 1.16 | 0.55 |
| 21 | دعاء السجود | 7 | 2.26 | 0.88 |
| 22 | دعاء الجلسة بين السجدتين | 2 | 0.66 | 0.34 |
| 23 | دعاء سجود التلاوة | 2 | 0.84 | 0.44 |
| 24 | التشهد | 1 | 0.4 | 0.4 |
| 25 | الصلاة على النبي بعد التشهد | 2 | 1.22 | 0.63 |
| 26 | الدعاء بعد التشهد الأخير قبل السلام | 11 | 5.41 | 2.29 |
| 27 | الأذكار بعد السلام من الصلاة | 8 | 5.5 | 2.45 |
| 28 | دعاء صلاة الاستخارة | 1 | 1.02 | 1.02 |
| 29 | الدعاء إذا تقلب ليلا | 1 | 0.29 | 0.29 |
| 30 | دعاء الفزع في النوم و من بُلِيَ بالوحشة | 1 | 0.32 | 0.32 |
| 31 | ما يفعل من رأى الرؤيا أو الحلم | 2 | 0.71 | 0.36 |
| 32 | دعاء قنوت الوتر | 3 | 1.95 | 0.95 |
| 33 | الذكر عقب السلام من الوتر | 1 | 0.32 | 0.32 |
| 34 | دعاء الهم والحزن | 2 | 1.28 | 0.67 |
| 35 | دعاء الكرب | 4 | 1.39 | 0.62 |
| 36 | دعاء لقاء العدو و ذي السلطان | 3 | 0.93 | 0.44 |
| 37 | دعاء من خاف ظلم السلطان | 2 | 1.58 | 0.81 |
| 38 | الدعاء على العدو | 1 | 0.27 | 0.27 |
| 39 | ما يقول من خاف قوما | 1 | 0.21 | 0.21 |
| 40 | دعاء من أصابه وسوسة في الإيمان | 3 | 0.83 | 0.36 |
| 41 | دعاء قضاء الدين | 2 | 0.76 | 0.4 |
| 42 | دعاء الوسوسة في الصلاة و القراءة | 1 | 0.26 | 0.26 |
| 43 | دعاء من استصعب عليه أمر | 1 | 0.27 | 0.27 |
| 44 | ما يقول ويفعل من أذنب ذنبا | 1 | 0.31 | 0.31 |
| 45 | دعاء طرد الشيطان و وساوسه | 3 | 0.63 | 0.25 |
| 46 | الدعاء حينما يقع ما لا يرضاه أو ُ غلب على أمره | 1 | 0.23 | 0.23 |
| 47 | ﺗﻬنئة المولود له وجوابه | 1 | 0.41 | 0.41 |
| 48 | ما يعوذ به الأولاد | 1 | 0.32 | 0.32 |
| 49 | الدعاء للمريض في عيادته | 2 | 0.58 | 0.3 |
| 50 | فضل عيادة المريض | 1 | 0.39 | 0.39 |
| 51 | دعاء المريض الذي يئس من حياته | 3 | 1.35 | 0.64 |
| 52 | تلقين المحتضر | 1 | 0.24 | 0.24 |
| 53 | دعاء من أصيب بمصيبة | 1 | 0.29 | 0.29 |
| 54 | الدعاء عند إغماض الميت | 1 | 0.38 | 0.38 |
| 55 | الدعاء للميت في الصلاة عليه | 4 | 2.42 | 1.16 |
| 56 | الدعاء للفرط في الصلاة عليه | 2 | 1.21 | 0.63 |
| 57 | دعاء التعزية | 1 | 0.37 | 0.37 |
| 58 | الدعاء عند إدخال الميت القبر | 1 | 0.23 | 0.23 |
| 59 | الدعاء بعد دفن الميت | 1 | 0.22 | 0.22 |
| 60 | دعاء زيارة القبور | 1 | 0.34 | 0.34 |
| 61 | دعاء الريح | 2 | 0.73 | 0.39 |
| 62 | دعاء الرعد | 1 | 0.25 | 0.25 |
| 63 | من أدعية الاستسقاء | 3 | 0.98 | 0.49 |
| 64 | الدعاء إذا نزل المطر | 1 | 0.22 | 0.22 |
| 65 | الذكر بعد نزول المطر | 1 | 0.22 | 0.22 |
| 66 | من أدعية الاستصحاء | 1 | 0.27 | 0.27 |
| 67 | دعاء رؤية الهلال | 1 | 0.32 | 0.33 |
| 68 | الدعاء عند إفطار الصائم | 2 | 0.6 | 0.32 |
| 69 | الدعاء قبل الطعام | 2 | 0.83 | 0.42 |
| 70 | الدعاء عند الفراغ من الطعام | 2 | 0.72 | 0.39 |
| 71 | دعاء الضيف لصاحب الطعام | 1 | 0.25 | 0.25 |
| 72 | التعريض بالدعاء لطلب الطعام أو الشراب | 1 | 0.25 | 0.25 |
| 73 | الدعاء إذا أفطر عند أهل بيت | 1 | 0.27 | 0.27 |
| 74 | دعاء الصائم إذا حضر الطعام ولم يفطر | 1 | 0.3 | 0.3 |
| 75 | ما يقول الصائم إذا سابه أحد | 1 | 0.22 | 0.22 |
| 76 | الدعاء عند رؤية باكورة الثمر | 1 | 0.31 | 0.31 |
| 77 | دعاء العطاس | 1 | 0.32 | 0.32 |
| 78 | ما يقال للكافر إذا عطس فحمد الله | 1 | 0.23 | 0.23 |
| 79 | الدعاء للمتزوج | 1 | 0.25 | 0.25 |
| 80 | دعاء المتزوج و شراء الدابة | 1 | 0.37 | 0.37 |
| 81 | الدعاء قبل إتيان الزوجة | 1 | 0.25 | 0.25 |
| 82 | دعاء الغضب | 1 | 0.21 | 0.21 |
| 83 | دعاء من رأى مبتلى | 1 | 0.26 | 0.26 |
| 84 | ما يقال في اﻟﻤﺠلس | 1 | 0.31 | 0.31 |
| 85 | كفارة اﻟﻤﺠلس | 1 | 0.26 | 0.26 |
| 86 | الدعاء لمن قال غفر الله لك | 1 | 0.2 | 0.2 |
| 87 | الدعاء لمن صنع إليك معروفا | 1 | 0.21 | 0.21 |
| 88 | ما يعصم الله به من الدجال | 1 | 0.27 | 0.27 |
| 89 | الدعاء لمن قال إني أحبك في الله | 1 | 0.22 | 0.22 |
| 90 | الدعاء لمن عرض عليك ماله | 1 | 0.22 | 0.22 |
| 91 | الدعاء لمن أقرض عند القضاء | 1 | 0.25 | 0.22 |
| 92 | دعاء الخوف من الشرك | 1 | 0.26 | 0.25 |
| 93 | الدعاء لمن قال بارك الله فيك | 1 | 0.2 | 0.2 |
| 94 | دعاء كراهية الطيرة | 1 | 0.26 | 0.26 |
| 95 | دعاء الركوب | 1 | 0.49 | 0.49 |
| 96 | دعاء السفر | 1 | 0.69 | 0.69 |
| 97 | دعاء دخول القرية أو البلدة | 1 | 0.44 | 0.44 |
| 98 | دعاء دخول السوق | 1 | 0.33 | 0.33 |
| 99 | الدعاء إذا تعس المركوب | 1 | 0.2 | 0.2 |
| 100 | دعاء المسافر للمقيم | 1 | 0.23 | 0.23 |
| 101 | دعاء المقيم للمسافر | 2 | 0.62 | 0.32 |
| 102 | التكبير و التسبيح في سير السفر | 1 | 0.26 | 0.26 |
| 103 | دعاء المسافر إذا أسحر | 1 | 0.3 | 0.3 |
| 104 | الدعاء إذا نزل مترلا في سفر أو غيره | 1 | 0.24 | 0.24 |
| 105 | ذكر الرجوع من السفر | 1 | 0.43 | 0.43 |
| 106 | ما يقول من أتاه أمر يسره أو يكرهه | 1 | 0.35 | 0.35 |
| 107 | فضل الصلاة على النبي صلى الله عليه و سلم | 5 | 1.74 | 0.65 |
| 108 | إفشاء السلام | 3 | 1.53 | 0.71 |
| 109 | كيف يرد السلام على الكافر إذا سلم | 1 | 0.23 | 0.23 |
| 110 | الدُّعاءُ عِنْدَ سَمَاعِ صِياحِ الدِّيكِ ونَهِيقِ الْحِمَارِ | 1 | 0.33 | 0.33 |
| 111 | دعاء نباح الكلاب بالليل | 1 | 0.29 | 0.29 |
| 112 | الدعاء لمن سببته | 1 | 0.28 | 0.28 |
| 113 | ما يقول المسلم إذا مدح المسلم | 1 | 0.38 | 0.38 |
| 114 | ما يقول المسلم إذا زكي | 1 | 0.29 | 0.29 |
| 115 | كيف يلبي المحرم في الحج أو العمرة ؟ | 1 | 0.32 | 0.32 |
| 116 | التكبير إذا أتى الركن الأسود | 1 | 0.25 | 0.25 |
| 117 | الدعاء بين الركن اليماني والحجر الأسود | 1 | 0.27 | 0.27 |
| 118 | دعاء الوقوف على الصفا والمروة | 1 | 0.66 | 0.66 |
| 119 | الدعاء يوم عرفة | 1 | 0.32 | 0.32 |
| 120 | الذكر عند المشعر الحرام | 1 | 0.34 | 0.34 |
| 121 | التكبير عند رمي الجمار مع كل حصاة | 1 | 0.38 | 0.38 |
| 122 | دعاء التعجب والأمر السار | 2 | 0.42 | 0.23 |
| 123 | ما يفعل من أتاه أمر يسره | 1 | 0.27 | 0.27 |
| 124 | ما يقول من أحس وجعا في جسده | 1 | 0.3 | 0.3 |
| 125 | دعاء من خشي أن يصيب شيئا بعينه | 1 | 0.28 | 0.28 |
| 126 | ما يقال عند الفزع | 1 | 0.21 | 0.21 |
| 127 | ما يقول عند الذبح أو النحر | 1 | 0.25 | 0.25 |
| 128 | ما يقول لرد كيد مردة الشياطين | 1 | 0.48 | 0.48 |
| 129 | الاستغفار و التوبة | 6 | 2.17 | 0.82 |
| 130 | فضل التسبيح و التحميد، و التهليل، و التكبير | 12 | 5.56 | 2.11 |
| 131 | كيف كان النبي يسبح؟ | 1 | 0.27 | 0.27 |
| 132 | من أنواع الخير والآداب الجامعة | 1 | 0.95 | 1 |
