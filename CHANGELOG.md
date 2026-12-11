# Changelog

## 2.6.0

### Added

- **Neck Seam** on Skin and Skin Tess (face and body material): `NeckSeamBody` (body material) and `NeckSeamFace` (face material), 0–1, default 0 = off, make face and body look the same at the head seam and let each go back to its own look over `NeckSeamLength` (0.5–5 cm, default 2) on each side. Towards the seam the normal maps, vein relief, Detail Mask, round shade and light flatten fade out; the gloss goes to `NeckSeamGloss` (default 1), `ShadowChroma` to `NeckSeamShadowChroma` (default 1) and the skin colour to `NeckSeamColor` by its alpha (default 0). Set it on both materials with the same values.
- **`VeinBreastUp` / `VeinBreastDown`** (0–2, default 1): vein strength on the breast above the areola, and on the sides of the breast and below the areola, on top of `VeinBreast`.

### Unchanged

- With the new values at their defaults the picture is the same as in 2.5.0. No default value changed. The bundled textures are the same as in 2.5.0.

### Known limits

- Neck Seam: Direct3D 11. Needs both the face and the body material; one side alone makes the seam stronger. The face side needs a head with the standard face UV (the neck opening at the bottom edge of the face UV; 122 of 290 face meshes checked). Lengths are limited to 5 cm. Only `ShadowChroma` is matched across the seam; other values that differ between face and body (scatter, ramp, shadow colour) are left to the materials.
- Not yet tested: KKS, the main game and Maker, card save and reload, the Neck Seam face side on head mods other than the test character's, Studio scales other than 1, frame rate.

## 2.5.0

### Added

- **Neck Detail Fade** on Skin and Skin Tess (body material): `NeckDetailFade` (0–1, default 0 = off) thins the body's detail normal map (`NormalMapDetail`) towards the seam under the head, so the fine skin grain no longer stops sharply where the face texture begins. `NeckDetailFadeLength` (0.5–8 cm, default 5) sets how far down the neck the fade reaches. The seam is found on the body UV; no texture or mesh data is needed.

### Changed

- **New bundled vein map** (`gin_vein_map`): a procedurally generated network with tapering trunks, uneven forks, veins that rejoin and left and right sides that are not mirrored. The breasts have a new layout, and no veins run up from the upper chest towards the neck. Cards with veins switched on show the new pattern.

### Unchanged

- With `NeckDetailFade` at 0 (the default) the picture is the same as in 2.4.0. No default value changed; the vein values and their defaults are the same.

### Known limits

- Neck Detail Fade: Direct3D 11. Leave it at 0 on the face material (there it would act on the face's own UV). Lengths are limited to 8 cm, where the shoulder's UV cut begins.
- The new vein map has only a few thread veins, so `VeinCapillary` shows little.
- Not yet tested: KKS, the main game and Maker, card save and reload, bodies other than the test character's (the neck seam's UV was checked on 37 body meshes from their data), frame rate.

## 2.4.0

Includes the change of the unpublished 2.3.2 build.

### Added

- **Manko layer** on Skin and Skin Tess (body material): a second, high-resolution picture for the genital area with its own MatCap and mask (`MankoTex`, `MankoStrength`, `MankoFade`, `MankoBlend`, `MankoSkinColor`, `MankoColor`, `MankoHue`, `MankoSaturation`, `MankoBrightness`, `MankoGuide`, `MankoMask`, `MankoMatCap*`). Replace or Tone blending; Tone leaves plain skin exactly as it is, so the picture blends with any skin colour.
- **Rectangle mode**: the picture fills a rectangle of the body UV (`MankoX`, `MankoY`, `MankoWidth`, `MankoHeight`). Works on every body.
- **Unwrap mode**: with a vertex table of the body in `MankoWarp` the picture lies on a low-distortion unwrap of the crotch, so circles and text keep their shape. Tables and guides for GIN Puffy, GIN Kupaa3 and SAC Kupaa are in the separate download `GIN_Toon_Manko_Guides.zip`.
- **Skin overlay layers shown**: `overtex1`–`overtex3` and `overcolor1`–`overcolor3` of Skin and Skin Tess appear in MaterialEditor (nipple and areola, pubic hair, a free third layer; on the face lips, blush, eye shadow).

### Unchanged

- With no Manko picture and Manko MatCap strength 0 (the defaults) the picture is the same as in 2.3.1. No default value changed.

### Known limits

- Unwrap mode exists for three bodies only. An update of a body mod that changes its mesh needs a new table; the table of another body shows nothing.
- Inside the vagina the unwrap is stretched up to about three times. The border fade follows the triangles of the mesh.
- Rectangle mode follows the body's own UV: lines bend where it is stretched and are cut at UV seams.
- Direct3D 11.
- Not yet tested: KKS, the main game and Maker, card save and reload, other bodies in unwrap mode, body meshes changed by other plugins at run time, frame rate.

## 2.3.1

### Added

- **Nipple tip shadow** on Skin and Skin Tess: `NipSelfShadow` now runs to 2. Above 1 the shadow of the nipple's tip is drawn on the areola, on the side away from the scene light, so the tip reads as standing out even from the front. New values: `NipSelfShadowLength`, `NipSelfShadowSoftness`, `NipSelfShadowColor`. `NipSelfShadowSize` also sets how large a tip is looked for.

### Unchanged

- With `NipSelfShadow` at 1 or below (the default is 1) the picture is the same as in 2.3.0. No default value changed.

### Known limits

- In an extreme close-up the sides of the shadow show small angular steps; a higher `NipSelfShadowSoftness` hides most of it.
- The shadow depends on the real shape of the tip: a flat nipple throws little. From the side it is a thin streak.
- Directional light with shadows only; point and spot lights do not get the tip shadow. Direct3D 11.
- Not yet tested: KKS, the main game and Maker, editing the values in the MaterialEditor window followed by card save and reload, other bodies and nipple shapes, clothes over the nipple, motion, frame rate.

## 2.3.0

Includes the changes of the unpublished 2.1.0 and 2.2.0 builds. 15 profiles.

### Added

- **Tess profiles**: `GIN/Toon Shader_Skin Tess`, `GIN/Toon Shader_Clothes Tess`, `GIN/Toon Shader_Item Tess`. Each is its base profile plus tessellation: divisions that follow the size on screen (`TessEdgeLength`, `TessMin`, `TessMax`), rounding with a mask (`TessSmooth`, `TessSmoothMap`) and height-map displacement (`DisplaceMap`, `DisplaceStrength`, `DisplaceMiddle`, `DisplaceNormal`). Direct3D 11. Skin Tess is a new implementation of the profile removed in 2.0.0.
- **AO Shade** on skin (`AOShade`, `AOShadeDistance`, `AOShadeBlur`, `AOShadeColor`): a shade where the skin is closed in, measured in the camera's depth picture. Hair, opaque clothes and accessories shade the skin. No map needed. Off by default.
- **User Alpha Mask** on skin and item (`UserAlphaMask`, `UserAlphaMaskCutoff`, `UserAlphaMaskInvert`): a picture of your own hides parts of the mesh, in every pass.
- **MatCap layer** on Skin, Clothes, Hair, Item, Metal, `GIN/Toon Shader` and alpha (`MatCap1*`, `MatCapMask`, `MatCapPerspective`, `MatCapWorldUp`): nine built-in pictures or a texture of your own, four blend modes, area by colour mask.
- **Thickness and volume** on the same profiles: `Inflate` + `InflateMask` (thickness offset in millimetres), `RoundShade`, `ContactShadow`, `LightFlatten`; `BackFaceShade` and `Fuzz` on cloth; `FleshGlow` on skin.
- **Skin**: a bundled default for `NormalMapDetail` with `DetailNormalTiling`; nipple options (`NipNormalFade`, `NipAlphaLow` / `High`, `NipFadeRadius` / `Width`, `NipSelfShadow`, `NipNormalMap`); veins, capillaries and breast blue from a bundled vein map (`Vein*`, `BreastBlue*`, `VeinMask`).

All new strengths default to off, except the Skin defaults below.

### Changed

- **Default values of the Skin profile** (25 values): rounder and pinker shading at the edges, fine skin texture, a little gloss. A card saved earlier changes wherever it stored no value of its own.
- A third AssetBundle holds the two bundled textures.

### Known limits

- Tess profiles need Direct3D 11 and have no fallback. Most other additions are compiled for Direct3D 11 only.
- Skin Tess rounding can show through skin-tight clothes; a negative `Inflate` on the body (about −1.5) fixed it in the test.
- Displacement can open gaps at hard edges and UV seams.
- AO Shade ends at polygon edges on coarse parts such as the sides of the fingers.
- Not yet tested: KKS, Direct3D 9 at run time, the main game and Maker, editing values in the MaterialEditor window followed by card save and reload, a Studio item on the Item profiles, motion, frame rate.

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
