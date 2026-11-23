# Changelog

## 2.0.0

First release on GitHub. Includes the changes of the unpublished 1.13.0–1.15.0 builds.

### Removed

- **`GIN/Toon Shader_Skin Tess`** profile (shader, tessellation stage and MaterialEditor entry). Tessellation reached its limit in this game. 12 profiles remain. A material saved with Skin Tess no longer finds its shader; switch it to `GIN/Toon Shader_Skin`.

### Added

- **Iris layer** (`GIN/Toon Shader_Hitomi`): depth, pupil size, eyelid shadow, limbus, iris fibre, caustic, glow, highlight glow, shimmer, MatCap and iris size. The iris no longer reflects scene lights.
- **`FilterMode` 4** on every profile: compensation between the Day and MOD_A Studio filters.
- **Skin surface layer** (`GIN/Toon Shader_Skin`): fine skin texture, layered highlight, sweat film and beads, wet gloss and sky reflection.

All new strengths default to off.

### Known limits

- The skin surface layer is compiled out on Direct3D 9.
- Not yet tested: KKS, Maker, editing values in the MaterialEditor window followed by card save and reload, motion, frame rate.
