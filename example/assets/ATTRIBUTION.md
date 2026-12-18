# Example Asset Credits & Licenses

The gallery bundles two dotLottie archives, 72 compressed motion icons and the original 235 JSON and TGS samples.

## Motion icons

The [motion catalog](../lib/models/motion_sets.dart) lists the exact upstream names. Files in `assets/motion/` are gzip-compressed Lottie JSON.

- **UI** uses the strong animation from each of 24 [Generative Icons](https://generativeicons.com/) by LottieFiles, [catalog](https://generativeicons.com/catalog.json) v0.1.1. Extracted from `assets/<name>.lottie`, with export metadata removed and the tint slot set to 32% where available. [MIT license](motion/GENERATIVE.txt).
- **Fill and Line** use 24 designs in two styles by Bas Milius from [Meteocons](https://github.com/basmilius/meteocons), [@meteocons/lottie 0.1.0](https://www.npmjs.com/package/@meteocons/lottie/v/0.1.0). Where a particle resets at the exact end of a cycle, the earlier key moves back 0.001 frame to keep times strictly increasing. [MIT license](motion/METEOCONS.txt).

## Reef dotLottie bundle

`assets/showcase/reef.lottie` adapts [Octopus](https://fonts.gstatic.com/s/e/notoemoji/latest/1f419/lottie.json), [Crab](https://fonts.gstatic.com/s/e/notoemoji/latest/1f980/lottie.json) and [Spouting Whale](https://fonts.gstatic.com/s/e/notoemoji/latest/1f433/lottie.json) from [Animated Noto Emoji](https://googlefonts.github.io/noto-emoji-files/?view=docs) by Google LLC, under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). FastLottie contributors added centered precompositions, four shared color slots and the Coral, Lagoon and animated Aurora themes. The Flutter stage paints the water separately. The original `cosmos.lottie` remains a benchmark fixture.

All third-party assets remain under their original licenses and are credited to their respective authors below:

---

## 1. Google Animated Noto Emoji (200 `.tgs` stickers in `assets/tgs/`)

- **Author / Creator:** Google LLC
- **License:** [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)
- **Source:** [Google Animated Noto Emoji](https://googlefonts.github.io/noto-emoji-files/?view=docs)
- **Notes:** Lottie JSON animations compressed with gzip into `.tgs` format without modifying artwork.

Bundled files:
`emoji_u1f300.tgs`, `emoji_u1f304.tgs`, `emoji_u1f305.tgs`, `emoji_u1f307.tgs`, `emoji_u1f308.tgs`, `emoji_u1f30a.tgs`, `emoji_u1f30b.tgs`, `emoji_u1f30c.tgs`, `emoji_u1f30d.tgs`, `emoji_u1f30e.tgs`, `emoji_u1f30f.tgs`, `emoji_u1f31a.tgs`, `emoji_u1f31b.tgs`, `emoji_u1f31c.tgs`, `emoji_u1f31d.tgs`, `emoji_u1f31e.tgs`, `emoji_u1f31f.tgs`, `emoji_u1f321_fe0f.tgs`, `emoji_u1f327_fe0f.tgs`, `emoji_u1f329_fe0f.tgs`, `emoji_u1f32a_fe0f.tgs`, `emoji_u1f32c_fe0f.tgs`, `emoji_u1f32d.tgs`, `emoji_u1f32e.tgs`, `emoji_u1f32f.tgs`, `emoji_u1f331.tgs`, `emoji_u1f332.tgs`, `emoji_u1f335.tgs`, `emoji_u1f337.tgs`, `emoji_u1f338.tgs`, `emoji_u1f339.tgs`, `emoji_u1f381.tgs`, `emoji_u1f382.tgs`, `emoji_u1f386.tgs`, `emoji_u1f388.tgs`, `emoji_u1f389.tgs`, `emoji_u1f38a.tgs`, `emoji_u1f393.tgs`, `emoji_u1f39e_fe0f.tgs`, `emoji_u1f39f_fe0f.tgs`, `emoji_u1f3a0.tgs`, `emoji_u1f3a1.tgs`, `emoji_u1f3a2.tgs`, `emoji_u1f3a3.tgs`, `emoji_u1f3ac.tgs`, `emoji_u1f3ad.tgs`, `emoji_u1f3af.tgs`, `emoji_u1f3b0.tgs`, `emoji_u1f3b1.tgs`, `emoji_u1f3b2.tgs`, `emoji_u1f3b3.tgs`, `emoji_u1f3b6.tgs`, `emoji_u1f3b7.tgs`, `emoji_u1f3b8.tgs`, `emoji_u1f3ba.tgs`, `emoji_u1f3bb.tgs`, `emoji_u1f3be.tgs`, `emoji_u1f3bf.tgs`, `emoji_u1f3c0.tgs`, `emoji_u1f3c1.tgs`, `emoji_u1f3c6.tgs`, `emoji_u1f3c9.tgs`, `emoji_u1f3cd_fe0f.tgs`, `emoji_u1f400.tgs`, `emoji_u1f402.tgs`, `emoji_u1f405.tgs`, `emoji_u1f407.tgs`, `emoji_u1f409.tgs`, `emoji_u1f40a.tgs`, `emoji_u1f40c.tgs`, `emoji_u1f40d.tgs`, `emoji_u1f40e.tgs`, `emoji_u1f410.tgs`, `emoji_u1f412.tgs`, `emoji_u1f413.tgs`, `emoji_u1f415.tgs`, `emoji_u1f415_200d_1f9ba.tgs`, `emoji_u1f416.tgs`, `emoji_u1f419.tgs`, `emoji_u1f41b.tgs`, `emoji_u1f41c.tgs`, `emoji_u1f41d.tgs`, `emoji_u1f41e.tgs`, `emoji_u1f41f.tgs`, `emoji_u1f421.tgs`, `emoji_u1f422.tgs`, `emoji_u1f423.tgs`, `emoji_u1f424.tgs`, `emoji_u1f425.tgs`, `emoji_u1f426.tgs`, `emoji_u1f426_200d_1f525.tgs`, `emoji_u1f426_200d_2b1b.tgs`, `emoji_u1f427.tgs`, `emoji_u1f438.tgs`, `emoji_u1f440.tgs`, `emoji_u1f441_fe0f.tgs`, `emoji_u1f442.tgs`, `emoji_u1f443.tgs`, `emoji_u1f446.tgs`, `emoji_u1f447.tgs`, `emoji_u1f448.tgs`, `emoji_u1f449.tgs`, `emoji_u1f44a.tgs`, `emoji_u1f44b.tgs`, `emoji_u1f44c.tgs`, `emoji_u1f44d.tgs`, `emoji_u1f44e.tgs`, `emoji_u1f44f.tgs`, `emoji_u1f450.tgs`, `emoji_u1f47b.tgs`, `emoji_u1f47d.tgs`, `emoji_u1f496.tgs`, `emoji_u1f4af.tgs`, `emoji_u1f525.tgs`, `emoji_u1f600.tgs`, `emoji_u1f601.tgs`, `emoji_u1f602.tgs`, `emoji_u1f603.tgs`, `emoji_u1f604.tgs`, `emoji_u1f605.tgs`, `emoji_u1f606.tgs`, `emoji_u1f607.tgs`, `emoji_u1f608.tgs`, `emoji_u1f609.tgs`, `emoji_u1f60a.tgs`, `emoji_u1f60b.tgs`, `emoji_u1f60c.tgs`, `emoji_u1f60d.tgs`, `emoji_u1f60e.tgs`, `emoji_u1f60f.tgs`, `emoji_u1f610.tgs`, `emoji_u1f611.tgs`, `emoji_u1f612.tgs`, `emoji_u1f613.tgs`, `emoji_u1f614.tgs`, `emoji_u1f615.tgs`, `emoji_u1f616.tgs`, `emoji_u1f617.tgs`, `emoji_u1f618.tgs`, `emoji_u1f619.tgs`, `emoji_u1f61a.tgs`, `emoji_u1f61b.tgs`, `emoji_u1f61c.tgs`, `emoji_u1f61d.tgs`, `emoji_u1f61e.tgs`, `emoji_u1f61f.tgs`, `emoji_u1f62d.tgs`, `emoji_u1f648.tgs`, `emoji_u1f649.tgs`, `emoji_u1f64a.tgs`, `emoji_u1f64c.tgs`, `emoji_u1f64f.tgs`, `emoji_u1f680.tgs`, `emoji_u1f682.tgs`, `emoji_u1f68c.tgs`, `emoji_u1f695.tgs`, `emoji_u1f697.tgs`, `emoji_u1f69a.tgs`, `emoji_u1f69c.tgs`, `emoji_u1f6a6.tgs`, `emoji_u1f6a7.tgs`, `emoji_u1f6a8.tgs`, `emoji_u1f6a9.tgs`, `emoji_u1f6ae.tgs`, `emoji_u1f6b2.tgs`, `emoji_u1f6ce_fe0f.tgs`, `emoji_u1f6d1.tgs`, `emoji_u1f6d2.tgs`, `emoji_u1f6df.tgs`, `emoji_u1f6e0_fe0f.tgs`, `emoji_u1f6eb.tgs`, `emoji_u1f6ec.tgs`, `emoji_u1f6f6.tgs`, `emoji_u1f6f8.tgs`, `emoji_u1f6f9.tgs`, `emoji_u1f6fc.tgs`, `emoji_u1f90c.tgs`, `emoji_u1f90d.tgs`, `emoji_u1f90e.tgs`, `emoji_u1f90f.tgs`, `emoji_u1f914.tgs`, `emoji_u1f916.tgs`, `emoji_u1f929.tgs`, `emoji_u1f92f.tgs`, `emoji_u1f932.tgs`, `emoji_u1f933.tgs`, `emoji_u1f973.tgs`, `emoji_u1f984.tgs`, `emoji_u1f989.tgs`, `emoji_u1f98a.tgs`, `emoji_u1fa70.tgs`, `emoji_u1fa75.tgs`, `emoji_u1fa76.tgs`, `emoji_u1fa77.tgs`, `emoji_u1fa78.tgs`, `emoji_u1fa90.tgs`, `emoji_u2615.tgs`, `emoji_u270a.tgs`, `emoji_u270b.tgs`, `emoji_u2728.tgs`.

---

## 2. useAnimations Micro-Animated UI Icons (24 `.json` icons in `assets/ui/`)

- **Author / Creator:** useAnimations
- **License:** [MIT License](https://github.com/useAnimations/react-useanimations/blob/master/LICENSE)
- **Source:** [useAnimations](https://useanimations.com) · [GitHub (`useAnimations/react-useanimations`)](https://github.com/useAnimations/react-useanimations)

Bundled files:
`activity.json`, `airplay.json`, `alertCircle.json`, `alertTriangle.json`, `archive.json`, `bookmark.json`, `calendar.json`, `checkmark.json`, `download.json`, `edit.json`, `explore.json`, `folder.json`, `github.json`, `heart.json`, `home.json`, `infinity.json`, `loading.json`, `loading2.json`, `lock.json`, `mail.json`, `menu2.json`, `notification.json`, `settings.json`, `share.json`.

---

## 3. Airbnb Lottie Sample Animation (`assets/showcase/android_wave.json`)

- **Author / Creator:** Airbnb, Inc. (Lottie Android Sample Assets)
- **License:** [Apache License 2.0](https://github.com/airbnb/lottie-android/blob/master/LICENSE)
- **Source:** [`airbnb/lottie-android` (`sample/src/main/assets/AndroidWave.json`)](https://github.com/airbnb/lottie-android/blob/master/sample/src/main/assets/AndroidWave.json)

---

## 4. FastLottie Synthetic Showcase Fixtures (`assets/showcase/`)

- **Author / Creator:** FastLottie Contributors
- **License:** [Apache License 2.0](../../LICENSE)
- **Files:** `morph.json`, `many_shapes.json`, `features.json`, `icon.json`, `static.json`, `cosmos.lottie` (Orbit, Rocket and Star with Coral, Lagoon and Aurora themes).

## 5. Gallery artwork and type

Five unmodified LottieFiles community animations from [Airbnb’s Lottie Android snapshot corpus](https://github.com/airbnb/lottie-android/tree/05ea92e90381eb8a8ae06855ea2b74f322bebbec/snapshot-tests/src/main/assets/lottiefiles) are bundled in `assets/illustrations/`. The [Lottie Simple License](illustrations/LICENSE.txt) applies to these animations and their styled variants.

| File | Demo |
| --- | --- |
| `funky_chicken.json` | Remix |
| `tractor.json` | Timeline |
| `frog.json` | Layers |
| `dog.json` | Playback scope |
| `me_at_office.json` | Source lab cover · [Andrea Balbo](https://lottiefiles.com/free-animation/me-at-office-7wBRF4UXnQ) |

The flower, water layers and editor presets are original Lottie documents generated in Dart by the FastLottie contributors. The [Outfit](https://github.com/Outfitio/Outfit-Fonts) typeface is distributed under the [SIL Open Font License 1.1](fonts/OFL.txt).
