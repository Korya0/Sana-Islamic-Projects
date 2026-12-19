# Quran feature — discovery / spikes (2026-12-20)

Pre-implementation verification for the owner-confirmed direction in
`requirements.md`: layout-identical Madinah mushaf rendering (604 pages, same
words/lines/word positions) with **one bundled font**, complete Quran bundled
offline (~few MB), no backend, no download packs for Quran content. Tasmee is
offline-only (owner-confirmed; ~73 MB model download accepted as mandatory).

## Spike 1 — Page-layout data formats (from `alheekmahlib/quran_library` assets)

Downloaded and decompressed the package's data assets (gzip) and inspected
structure. Counts measured by content scan:

| Asset (gz size) | Raw size | Structure / finding |
|---|---|---|
| `qpc_v4_ayah_info.json.gz` (91,434 B) | 1.92 MB | **9,046 lines**. Each: `page_number`, `line_number`, `line_type` (`surah_name`/`basmala`/`ayah`), `first_word_id`, `last_word_id`, `is_centered`, `surah_number`. This is the complete page/line map. |
| `qpc-hafs-word-by-word.json.gz` (1,664,258 B) | 14.78 MB | **83,668 word entries** keyed `surah:ayah:word` with proper **Unicode Uthmani text** (e.g. `بِسۡمِ`, `ٱللَّهِ`). Last entry per ayah is the ayah-number pseudo-word (e.g. `١`). Usable with AmiriQuran / UthmanicHafs single font. |
| `qpc-v4.json.gz` (1,339,118 B) | 13.77 MB | Same 83,668 ids, but `text` is a **single private-use glyph char per word** (e.g. U+F8C1) — only renders with the 604 QPC page fonts (65.53 MB). **Not needed** for the single-font renderer. |
| `quranV4.json.gz` (745,654 B) | 5.49 MB | AlQuranCloud-shaped: `data.surahs[].ayahs[]` with Unicode `text` + `aya_text_emlaey`, `juz`, `page`, `hizbQuarter`, `ruku`, `manzil`, `sajda`, Ayafasy audio URLs. Source for per-ayah metadata/search text if bundled. |
| `surahs_name.json.gz` (86,940 B) | 0.49 MB | Surah metadata incl. long `surahInfo` texts. Stripped to number/name/revelation/ayah-count it is ~10 KB generated. |
| `saadi.json.gz` (1,765,888 B) | 6.86 MB | **6,236 entries** `{sura, aya, index, PageNum, text}` — complete Tafsir As-Saadi, keyed by surah:ayah (file order is scrambled; index by `sura`+`aya`). |

**Renderer feasibility — confirmed viable.** The library's own renderer
(`lib/src/quran/data/qpc_v4/qpc_v4_page_renderer.dart`) builds a page purely
from ayah_info lines + word-id ranges, emitting surah-header / basmala / ayah
blocks, and supports a `wordTextResolver` that substitutes Unicode word text
(their word-by-word loader exists for exactly this). Our renderer reuses the
same algorithm with subst: words from `word-by-word`, lines from `ayah_info`,
one font. Per-word segments also give tasmee/highlight/search anchoring.

Open rendering risks (verify in first renderer milestone, not blockers):
- Madinah lines are fully justified (kashida). Flutter justified Arabic text
  may not stretch identically — line/page **breaks** will match exactly;
  intra-line spacing may differ visually. Needs an on-device visual check.
- Uthmani marks coverage in AmiriQuran (already bundled) vs UthmanicHafs_V20
  (0.28 MB single font in the package). Decide after a render test.
- Startup cost of parsing ~17 MB raw JSON: mitigate by generating per-juz or
  per-page split assets at build time (scripted), loading lazily.

## Spike 2 — Audio URL templates (live HEAD checks, all HTTP 200)

| Source | Pattern | Sample check |
|---|---|---|
| EveryAyah (ayah audio) | `everyayah.com/data/<ReaderFolder>/<SSSAAA>.mp3` | `MaherAlMuaiqly128kbps/002255.mp3` → 200, 669,989 B |
| Islamic Network CDN (ayah) | `cdn.islamic.network/quran/audio/128/<reader>/<globalAyah>.mp3` | `ar.alafasy/255.mp3` → 200, 514,216 B |
| mp3quran (surah, 158-reciter list from rn0x) | `<server>/<path>/<SSS>.mp3` | `server11.../sds/002.mp3` (Al-Baqarah, Sudais) → 200, **90,023,129 B (~90 MB)** |
| QuranicAudio (surah) | `download.quranicaudio.com/quran/<path>/<SSS>.mp3` | Husary Al-Baqarah → 200, **115,965,992 B (~116 MB)** |

Implication: ayah files are ~0.5–0.7 MB each; surah files vary hugely by
reciter/bitrate (Al-Baqarah alone 90–116 MB in samples). Offline downloads are
user-controlled device storage and must show per-file size before downloading.

## Spike 3 — Tasmee offline engine: native size + model + license

- `sherpa_onnx` Android native libraries (measured from pub.dev archives
  v2.0.4, raw `.so` sums): **arm64-v8a 30.63 MB** (6.73 + 1.65 + 22.25),
  **armeabi-v7a 21.20 MB**, **x86_64 34.62 MB**. Archives: 11.23 / 10.07 /
  12.22 MB compressed. These are prebuilt binaries copied into the app split.
- Model: Quran-Lab Zipformer v3.1, **73 MB one-time device download** (hosted
  as release asset of `alheekmahlib/quran_audio`; path confirmed in library
  code), never bundled. Owner accepted this size as mandatory for offline tasmee.
- Phoneme data for matching: `ordered_quran_phonemes.json.gz` (857,908 B,
  6,236 ayah entries with `aya_phonemes_list`) + `unit_word_map.json.gz`
  (76,364 B) in `assets/quran_lab/` of the package.
- **License Quran-Lab NPL-1.2 (read in full) — hard constraints:**
  - Local use permitted; the Work/features powered by it must **never be
    charged for** — no sale, subscription, paywall, **or advertising revenue
    on a feature it powers** (§3). Breach terminates the license (§10).
  - Derivatives must be distributed under NPL-1.2 (or later) with no added
    terms; license file must be retained (§6–7. Attribution to the author is
    explicitly **not** required (§6).
  - Consequence for Sana: offline tasmee is permitted only while that feature
    stays free and ad-free. Any future monetization plan touching tasmee
    needs a different engine or a new license assessment.
- Server tasmee (`quran-muaalem`) excluded: violates the owner's no-backend rule.

## Spike 4 — Current app size baseline (fresh builds, 2026-12-20)

Built from current `develop`-derived tree (branch `quran`, no feature code yet):

| Artifact | Measured |
|---|---|
| Universal release APK | **63.57 MB** |
| Split APK arm64-v8a | **26.28 MB** |
| Split APK armeabi-v7a | 24.04 MB |
| Split APK x86_64 | 27.69 MB |

Note: `project.md` states ~42 MB universal / ~15 MB per ABI; measured builds
are larger. The measured builds above are used as the baseline below. The app
ships as AAB, so the per-device (per-ABI) delivered size is the operative
number; split APK is its closest local proxy.

## Spike 5 — Estimated final size with the Quran feature complete

Bundled assets added by the feature (measured gz sizes; generated stripped
files estimated and marked):

| Component | Size |
|---|---|
| Page lines `qpc_v4_ayah_info.json.gz` | 0.09 MB |
| Words `qpc-hafs-word-by-word.json.gz` (Unicode, single-font renderer) | 1.59 MB |
| Ayah metadata/search text `quranV4.json.gz` (optional; see lean variant) | 0.71 MB |
| Tafsir As-Saadi `saadi.json.gz` | 1.68 MB |
| Reciters list (158, stripped Arabic+server) — generated, est. | ~0.03 MB |
| Surah metadata (stripped, generated) — est. | ~0.01 MB |
| **Assets subtotal (with quranV4)** | **~4.11 MB** (lean variant without quranV4: ~3.40 MB) |
| Feature Dart code + audio_service/record compiled (est., measure after build) | ~0.8 MB |
| Tasmee phoneme data (with tasmee) | 0.93 MB |
| `sherpa_onnx` native `.so` (with tasmee, raw per ABI) | arm64 30.63 / armeabi 21.20 / x86_64 34.62 MB |

Resulting estimated sizes (assets count in full in each split; `.so` raw =
upper bound, store compression may deliver less):

| Scenario | Universal APK | arm64 device (store delivery proxy) |
|---|---|---|
| Today (measured) | 63.6 MB | 26.3 MB |
| Feature complete **without** tasmee native engine | ~68.5 MB | ~31.2 MB |
| Feature complete **with** offline tasmee | ~156 MB (universal impractical — ship AAB only) | ~62.7 MB |
| One-time device download (tasmee model, user-triggered) | — | +73 MB on device, not in APK |

Optional user downloads (audio offline cache) are device storage chosen per
file (see Spike 2 sizes), never part of the shipped app size.
(**Superseded by the owner clarification directly below: audio is online-only;
no offline audio downloads.**)

## Addendum — owner clarifications (2026-12-20, later)

- **Audio is online streaming only.** The owner does not allow offline audio
  downloads (D8/D9 rejected). Spike 2 file sizes remain relevant as streaming
  bandwidth/UX information, not storage planning. The tasmee model download
  (~73 MB, user-triggered after install) is the sole permitted download.
- **Tasmee engine (~30.6 MB arm64 raw `.so`) vs model (73 MB download):**
  the engine libraries are executable native code and must ship inside the
  app via the store (Google Play prohibits downloading executable code from
  outside Play); only the model data is downloaded after install. Raw `.so`
  sums are an upper bound — the delivered split contribution must be measured
  with a real build after integration. Owner accepted the in-app engine later
  the same day (see requirements.md); lighter fallback is system speech recognition.
- **Page template scaling (owner suggestion, accepted as approach):** render
  each mushaf page from a fixed design-size template (line breaks predetermined
  by ayah_info data) scaled to the available width, with justified lines so
  each line fills the page width like print. Remaining visual delta vs print
  is kashida elongation vs inter-word spacing; verify visually in the first
  renderer milestone.
- **Baseline figures corrected in `project.md`** to the measured 63.6 MB
  universal / 26.3 MB arm64 split (2026-12-20 builds), superseding ~42/~15 MB.

## Addendum 2 — Alternatives to the sherpa engine size (owner asked 2026-12-20)

Owner asked whether the tasmee feature has any other way besides shipping
the ~30 MB (arm64 raw) sherpa_onnx engine in-app. Options assessed:

| Alternative | Engine size in app | Offline? | Quranic accuracy | Verdict |
|---|---|---|---|---|
| sherpa_onnx (current plan) | ~30.6 MB raw arm64 `.so` (measure delivered size at integration) | Yes, fully | Purpose-built Quran-Lab model, word-level, tashkeel errors | Only option meeting all owner constraints (offline + word-level accuracy) |
| System speech recognition (`speech_to_text` 7.5.0 exists on pub.dev) | ~0 | Not guaranteed (Android recognizer often needs Google services/network; offline packs vary by device) | Generic ASR; weak on tashkeel/recitation errors | Lighter fallback already noted; cannot promise the owner's mandatory offline guarantee |
| Vosk (`vosk_flutter`) | Unmeasured | Yes, on-device | Generic Arabic model, not Quran-specific | Package last published 2023-04 — stale, would need a dedicated spike before any consideration |
| Download engine after install (own hosting) | ~0 in APK | Yes after download | Same sherpa accuracy | **Not viable:** Google Play prohibits downloading executable code (`.so`) from outside Play; only Play-delivered asset packs are allowed, which is complex Flutter integration and still lands the same bytes on the device |
| Server tasmee (`quran-muaalem`) | ~0 (thin client) | No | High (server model) | Rejected by owner: no backend |

Conclusion recorded: no alternative gives fully-offline, word-level Quranic
tasmee without the in-app engine. The 30.6 MB figure is the raw `.so` sum —
compression/alignment at packaging may change the delivered number, to be
measured with a real integration build before final commitment.

## Spike 6 — Current app size anatomy (why 63.6 MB universal / 26.3 MB arm64)

Zip-entry analysis of the fresh release builds (compressed sizes in APK):

**arm64 split APK (26.28 MB)** — the operative per-device download:

| Component | Size | Share |
|---|---|---|
| `libflutter.so` (Flutter engine) | 11.20 MB | 43% |
| `libapp.so` (compiled Dart code, all features + plugin Dart) | 7.69 MB | 29% |
| Bundled audio (azkar + salawat mp3, 36 files, stored uncompressed) | 3.92 MB | 15% |
| solar_icons_flutter font files (4 styles, package assets) | 0.70 MB | 3% |
| `classes*.dex` (Android/Kotlin plugin code: audio, location, sensors, notifications…) | ~1.02 MB | 4% |
| `res/` + resources (launcher icons, splash) | ~1.08 MB | 4% |
| App fonts (Cairo + AmiriQuran, compressed) | 0.24 MB | 1% |
| JSON data (azkar + names of Allah, compressed) | 0.06 MB | <1% |
| NOTICES.Z, shaders, misc | ~0.15 MB | <1% |

**Universal APK (63.57 MB):** the same app, but native libraries are duplicated
per ABI — arm64 19.0 MB + armeabi-v7a 16.8 MB + x86_64 20.4 MB = 56.2 MB of
the 63.6 MB (88%). Everything else (~7.3 MB) is identical to the split.

Influencers, in order: (1) the Flutter engine itself, unavoidable per ABI;
(2) compiled Dart code (`libapp.so`), which grows with each feature;
(3) bundled mp3 audio stored uncompressed; (4) plugin Android code;
(5) bundled icon-font files and launcher/splash resources. The earlier
~42/~15 MB documentation figures predate the current feature set/engine size;
measured builds supersede them (project.md corrected 2026-12-20).

Possible reductions (not scheduled; build-config changes need owner approval):
obfuscation with split debug info for `libapp.so`, trimming unused icon-font
styles, re-encoding bundled azkar audio at lower bitrate, trimming
launcher/splash densities. The engine (`libflutter.so`) cannot be reduced.
