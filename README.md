# GIN Toon Shaders

Toon shader profiles for **Koikatsu (KK)** and **Koikatsu Sunshine (KKS)**, used through **MaterialEditor**.

Character profiles use Genshin-style lighting with soft, stable cast shadows and adjustable compensation for the Studio colour filters. A MatCap layer, thickness offset, round shade and contact shadow are available on skin, clothes, hair and item profiles. The skin profile adds scatter, sheen, fine skin texture, sweat, light through flesh, veins, nipple options and a depth-based AO shade. Three Tess profiles add tessellation with smoothing and displacement. Map and item profiles keep legacy lighting.

**Version 2.3.1.** No DLL is required.

## Download

**[Download GIN_Toon_Shaders.zipmod](https://github.com/GoriGinsan/GIN_TOON/releases/latest/download/GIN_Toon_Shaders.zipmod)**

You do not need Git, the source code, or a GitHub account. [All releases](https://github.com/GoriGinsan/GIN_TOON/releases)

## Requirements

- [BepInEx 5](https://github.com/BepInEx/BepInEx/releases) and **Sideloader** from [BepisPlugins](https://github.com/IllusionMods/BepisPlugins/releases).
- **MaterialEditor** from [KK_Plugins](https://github.com/IllusionMods/KK_Plugins/releases), to switch materials to a GIN profile and edit its values.
- **Direct3D 11** for most features added since 2.0.0 (see [Compatibility notes](#compatibility-notes)).

## Install

1. Close the game.
2. Put `GIN_Toon_Shaders.zipmod` into the game's `mods` folder.
3. If an older **GIN Toon Shaders** zipmod is in `mods` (for example `GIN Toon Shaders.zipmod`), remove it. Keep only one copy; the GUID is the same.

## Use

In MaterialEditor, set a material's shader to one of the profiles below. Cards and scenes save the shader name and the values you changed.

| Profile | For |
| --- | --- |
| `GIN/Toon Shader_Skin` | body and face skin |
| `GIN/Toon Shader_Skin Tess` | the same, with tessellation |
| `GIN/Toon Shader_Hitomi` | iris |
| `GIN/Toon Shader_Hair` / `_HairAdd` | hair |
| `GIN/Toon Shader_Clothes` | opaque clothing |
| `GIN/Toon Shader_Clothes Tess` | the same, with tessellation |
| `GIN/Toon Shader_alpha` | transparent and sheer clothing |
| `GIN/Toon Shader_Metal` | metal parts |
| `GIN/Toon Shader_Wet` | wet surfaces |
| `GIN/Toon Shader` | general and map materials (legacy lighting) |
| `GIN/Toon Shader_Item` | Studio items (legacy lighting) |
| `GIN/Toon Shader_Item Tess` | the same, with tessellation |
| `GIN/Toon Shader_Add` | additive effects (legacy lighting) |
| `GIN/Toon Shader_water` | water (legacy lighting) |

On the legacy-lighting profiles, `GenshinLighting` = 1 switches to the Genshin-style lighting.

### Studio filter compensation (`FilterMode`)

| Value | Meaning |
| --- | --- |
| 0 | none |
| 1 | Day (default) |
| 2 | MOD_A |
| 3 | Night |
| 4 | between Day and MOD_A |

Mode 1 can leave skin too white and mode 2 too tanned under some filters; mode 4 sits between them.

### Tess profiles (Skin Tess, Clothes Tess, Item Tess)

Each Tess profile is its base profile, with every property and default, plus a tessellation stage. Switching back to the base profile switches tessellation off.

| Property | Default | Meaning |
| --- | --- | --- |
| `Tessellation` | 1 | 0 = off, 1 = on |
| `TessEdgeLength` | 12 | target length of the pieces in screen pixels; smaller is finer. A close-up gets many divisions, a distant character almost none |
| `TessMin`, `TessMax` | 1, 6 | least and most divisions of an edge (up to 20) |
| `TessSmooth` | 0.5 | rounding: new points follow the vertex normals, so silhouettes become curves. 0 = no visible change |
| `TessSmoothMap` | white | red channel scales the rounding per place (black = none) |
| `DisplaceMap` | grey | height map, red channel |
| `DisplaceStrength` | 0 | millimetres the surface moves along its normal (−20 to 20). 0 = off |
| `DisplaceMiddle` | 0.5 | the grey level that does not move |
| `DisplaceNormal` | 1 | how much the lighting follows the relief of the height map |

Notes:

- **Tight clothes over Skin Tess.** Rounding moves the skin outwards between the vertices (about 1 mm on a thigh). Tights and body suits that lie directly on the skin stay flat, so the skin can show through them in stripes. Set `Inflate` (Thickness Offset) on the body to about −1.5, or lower `TessSmooth`, or paint `TessSmoothMap` black under the garment.
- `TessSmooth` near 1 can raise slight waves along the outline near joints, where the mesh's normals do not follow the shape. Lower it, or mask the joints in `TessSmoothMap`.
- Give face and body the same Tess values, or the seam at the neck can open.
- Displacement is made for soft, continuous surfaces. At hard edges and UV seams the two sides move differently and a gap can open.
- Tessellation draws several times the triangles in a close-up, in every pass.

### MatCap layer (Skin, Clothes, Hair, Item, Metal, `GIN/Toon Shader`, alpha)

A MatCap is a picture of a lit ball; the surface takes the colour of the point of the ball that faces the same way. It gives a material gloss without depending on the scene light.

| Property | Meaning |
| --- | --- |
| `MatCap1Strength` | 0 = off |
| `MatCap1Preset` | 0 = use `MatCap1Tex`; 1 Studio softbox, 2 Soft top light, 3 Rim, 4 Anime gloss, 5 Vinyl, 6 Satin band, 7 Hair ring, 8 Volume (for Multiply), 9 Chrome |
| `MatCap1Tex` | any MatCap picture; used when the preset is 0 |
| `MatCap1Blend` | 0 Add, 1 Multiply, 2 Screen, 3 Mix |
| `MatCap1Color`, `MatCap1Albedo` | tint; `Albedo` 1 tints the picture by the material's own colour |
| `MatCap1Blur`, `MatCap1Zoom`, `MatCap1Rotation` | softness, size and turn of the picture |
| `MatCap1Normal` | 1 = follows the normal map, 0 = smooth mesh normal only |
| `MatCap1Shadow` | how much the layer fades inside shadow |
| `MatCap1Area` (not on Skin) | 0 everywhere, 1–3 only the red / green / blue area of the game's colour mask, 4 only outside the mask |
| `MatCapMask` | optional mask on the main UV (red channel) |
| `MatCapPerspective`, `MatCapWorldUp` | keep the picture from sliding towards the screen edges / upright when the camera rolls |

### Thickness and volume (the same seven profiles)

| Property | Meaning |
| --- | --- |
| `Inflate` (mm), `InflateMask` | moves the surface along its normal in every pass. Positive: thicker cloth, fuller flesh. Negative: thinner. The mask's red channel scales it |
| `RoundShade`, `RoundShadePower`, `RoundShadeColor` | colour deepens where the surface turns away from the viewer, independent of the light |
| `ContactShadow`, `ContactShadowWidth` (cm), `ContactShadowColor` | a short shadow from whatever lies just above the surface towards the light (hair on the forehead, collar on the neck). Set it on the material that receives the shadow. Needs the scene light's shadows |
| `LightFlatten` | lays the light towards the horizon for this material, so shadows under nose, lips and chin stay small |
| `BackFaceShade`, `BackFaceColor` (not Skin) | the inner side of a cloth takes its own tone |
| `FuzzStrength`, `FuzzPower`, `FuzzColor` (not Skin) | soft light on the fibres of thick cloth at grazing angles |
| `FleshGlow`, `FleshThickness`, `FleshGlowColor` (Skin) | light through flesh when seen against the light |

### Skin (`GIN/Toon Shader_Skin`, `_Skin Tess`)

**AO Shade** — a shade where the skin is closed in: under the breasts, between the legs, under the hair on the forehead, along the edge of clothes. It is measured every frame in the camera's depth picture, so no map has to be painted and it follows the pose. Hair, opaque clothes, accessories and Studio items shade the skin; transparent things do not.

| Property | Default | Meaning |
| --- | --- | --- |
| `AOShade` | 0 | strength. 0 = off |
| `AOShadeDistance` | 6 | centimetres: how far away something may be and still shade the skin |
| `AOShadeBlur` | 0.6 | 0 = the shade hugs the contact, 1 = a wide gradient |
| `AOShadeColor` | 0.87, 0.66, 0.68 | the colour the skin is multiplied by where it is fully closed in |

**User Alpha Mask** (also on `GIN/Toon Shader_Item` and `_Item Tess`) — a black-and-white picture of your own that hides parts of the mesh, for example a forehead that pokes through the hair.

| Property | Default | Meaning |
| --- | --- | --- |
| `UserAlphaMask` | white | black or transparent = hidden, white = shown. On skin it lies on the UV of the body / face texture; on items on the main texture's UV |
| `UserAlphaMaskCutoff` | 0.5 | the grey level where it cuts |
| `UserAlphaMaskInvert` | 0 | 1 = white is hidden. Without a picture, Invert 1 alone hides the whole material |

The hidden part is gone in every pass (no outline, no shadow). It is a cut, so the edge is hard.

**Surface layer** — `SkinGloss`, `SkinGlossSmoothness`, `SkinMicro`, `SkinMicroSize`, `SkinSweat`, `SkinDroplets`, `SkinDropletSize`, `SkinWetGloss`, `SkinSky`, `SkinWetDepth`.

**Detail normal** — `NormalMapDetail` has a bundled default texture (fine skin grain) and `DetailNormalTiling` (default 100). Setting the texture's own Scale in MaterialEditor overrides the tiling.

**Nipple options** (body material) — `NipNormalFade` (the areola ignores the fine skin grain), `NipAlphaLow` / `NipAlphaHigh` (edge of the nipple layer), `NipFadeRadius` / `NipFadeWidth` (a round fade), `NipSelfShadow` / `NipSelfShadowSize` (towards 0 the nipple is lit like the breast around it; **above 1 the shadow of the nipple's tip is drawn**, see below), `NipNormalMap` / `NipNormalStrength` / `NipNormalShading` (a normal map of its own).

**Nipple tip shadow** (body material, Skin and Skin Tess) — the tip of the nipple is too small for the scene's shadows, so from the front it is hard to see that it stands out. Raise `NipSelfShadow` above 1 (1.5 = half strength, 2 = full) and the shadow of the tip is drawn on the areola, on the side away from the scene light (downwards for a light from the front). `NipSelfShadowLength` sets how far it falls (0 = none), `NipSelfShadowSoftness` how soft its edge is, `NipSelfShadowColor` tints it (white = the toon shade colour only), `NipSelfShadowSize` how large a tip is looked for. It is measured in the camera's depth picture and needs a directional light with shadows. At 1 or below nothing changes.

**Veins** (body material, all off by default) — a bundled vein map drives `VeinAmount`, `VeinCount`, `VeinUneven`, `VeinWidth`, `VeinSoftness`, `VeinBreakup`, `VeinColor`, `VeinRelief`, capillaries (`VeinCapillary`, `VeinCapillaryWidth`, `VeinCapillaryColor`), strength per body part (`VeinBreast`, `VeinTorso`, `VeinArm`, `VeinHand`, `VeinLeg`, `VeinFoot`) and the faint blue of breast skin (`BreastBlue`, `BreastBlueColor`, `BreastBlueSpread`, `BreastBlueSize`, `BreastBlueHeight`). `VeinMask` limits them (red = veins, green = capillaries, blue = breast blue). A natural starting point on fair skin: VeinAmount 0.35, VeinCount 0.45, VeinBreast 1.5, VeinCapillary 0.3, BreastBlue 0.5. Leave them at 0 on the face material.

### Iris layer (`GIN/Toon Shader_Hitomi`)

`EyeDepth`, `EyePupilSize`, `EyeLidShadow` (+ height, colour), `EyeLimbus`, `EyeFiber`, `EyeCaustic`, `EyeGlow`, `EyeHighlightGlow`, `EyeShimmer` (+ speed), `EyeMatCap`, `EyeIrisSize`. The iris does not reflect scene lights.

## Compatibility notes

- **The Skin profile's default values changed in 2.2.0/2.3.0** (25 values: rounder and pinker shading at the edges, fine skin texture, a little gloss). MaterialEditor applies a profile's defaults when it sets the shader, so a card saved with 2.0.0 changes wherever it stored no value of its own. Values you set yourself are kept.
- **`GIN/Toon Shader_Skin Tess` is back** as a new implementation (it was removed in 2.0.0). A material saved with the old profile finds a shader again, but its old Tess values may not apply.
- **Tess profiles need Direct3D 11** and have no fallback on Direct3D 9.
- The MatCap layer, round shade, contact shadow, light flatten, inner side, fuzz, flesh glow, the nipple options, veins, AO Shade and the skin's User Alpha Mask are compiled for Direct3D 11 only. `Inflate` and the Item mask are also compiled for Direct3D 9. The skin surface layer is compiled out on Direct3D 9.
- AO Shade and the contact shadow read the camera's depth picture. Studio has it whenever the main light casts shadows. AO Shade is a screen measurement: it changes a little with the camera, carries a very fine grain where it fades, and on coarse parts such as the sides of the fingers it ends at polygon edges.
- `Inflate` moves each vertex along its own normal: at hard edges a large value opens a gap, and a body inflated without a mask steps away from the head at the neck (paint the neck black in `InflateMask`).
- Lit skin that renders close to white shows only faint white highlights; a darker light or a higher `TextureGamma` (about 2) makes them clearer.

## Tested

Tested in an isolated KK CharaStudio (Direct3D 11, hidden window) with character cards: all 15 profiles load and register. With the new options left alone the picture matches the previous build, apart from the new Skin defaults. Tessellation (divisions, smoothing, smoothing mask, displacement), AO Shade (bare and clothed) and the User Alpha Mask on face and item materials each change the picture as described; so did the MatCap presets, thickness, contact shadow, nipple options and veins in the builds that introduced them (2.1.0, 2.2.0).

**Not yet tested:** KKS, Direct3D 9 at run time, the main game and Maker, choosing profiles and editing values by hand in the MaterialEditor window followed by card save and reload, a Studio item on the Item / Item Tess profiles (they were tested on character materials), other body mods and male bodies, motion (grain, tessellation while the camera moves), and frame rate. Reports are welcome in [Issues](https://github.com/GoriGinsan/GIN_TOON/issues).

## Source

`src/Shaders` holds the shader source (Unity 5.6.2f1, the Unity version of KK). `src/Textures` holds the two bundled textures. `src/manifest.xml` is the Sideloader manifest with the MaterialEditor property list. The zipmod is built from these by compiling them into AssetBundles with Unity 5.6.2f1.

All rights reserved. No AI training and no AI-assisted extraction or reuse; see [NOTICE.txt](NOTICE.txt).

See [CHANGELOG.md](CHANGELOG.md) for changes.
