# GIN Toon Shaders

Toon shader profiles for **Koikatsu (KK)** and **Koikatsu Sunshine (KKS)**, used through **MaterialEditor**.

Character profiles use Genshin-style lighting with soft, stable cast shadows and adjustable compensation for the Studio colour filters. A MatCap layer, thickness offset, round shade and contact shadow are available on skin, clothes, hair and item profiles. The skin profile adds scatter, sheen, fine skin texture, sweat, light through flesh, veins, nipple options, a depth-based AO shade, two shade colours with step and feather, nail colours, a fade of the fine skin texture towards the head seam of the neck, a neck seam blend that makes face and body look the same where they meet, a rim fold fix for skin creases and a hip area that can refuse shade, rim and flesh light. The Manko layer puts a high-resolution picture and a MatCap of its own on the genital area of the body, on a low-distortion unwrap for supported bodies. Three Tess profiles add tessellation with smoothing and displacement. Map and item profiles keep legacy lighting.

**Version 2.10.0.** No DLL is required.

> **Updating from 2.6.0 or older:** 64 default values of the Skin and Skin Tess profiles changed, and most of the new shading options are on by default. Characters that use these profiles look different wherever the card stored no value of its own. See [Compatibility notes](#compatibility-notes).

## Download

**[Download GIN_Toon_Shaders.zipmod](https://github.com/GoriGinsan/GIN_TOON/releases/latest/download/GIN_Toon_Shaders.zipmod)**

You do not need Git, the source code, or a GitHub account. [All releases](https://github.com/GoriGinsan/GIN_TOON/releases)

Optional, for painting pictures for the [Manko layer](#manko-layer-body-material-skin-and-skin-tess): **[Download GIN_Toon_Manko_Guides.zip](https://github.com/GoriGinsan/GIN_TOON/releases/latest/download/GIN_Toon_Manko_Guides.zip)** (guides and vertex tables; nothing in it goes into the game folder).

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
| `AOShade` | 0.55 | strength. 0 = off |
| `AOShadeDistance` | 5 | centimetres: how far away something may be and still shade the skin |
| `AOShadeBlur` | 1 | 0 = the shade hugs the contact, 1 = a wide gradient |
| `AOShadeColor` | 0.87, 0.66, 0.68 | the colour the skin is multiplied by where it is fully closed in |

**Shade Steps** (Skin and Skin Tess) — two shade colours with a step and a feather each, as in UTS-style toon shaders. Set the same values on face and body.

| Property | Default | Meaning |
| --- | --- | --- |
| `ShadeSteps` | 0.5 | 0 = the usual soft shading, 1 = only the two shade colours, between = a mix |
| `Shade1stColor`, `Shade2ndColor` | 0.99, 0.905, 0.92 / 0.93, 0.8, 0.83 | the colour the skin is multiplied by in the first and the second shade |
| `Shade1stStep`, `Shade2ndStep` | 0.5, 0.5 | where the shade ends; higher = wider |
| `Shade1stFeather`, `Shade2ndFeather` | 0.5, 0.5 | width of the blend at that edge; small = a hard edge |
| `HipShadeSteps` | 0.6 | 0 = the hip area is shaded like the rest of the skin, 1 = with the set of its own below. The area is the one of Hip Reject (`HipRejectRange`) |
| `HipShade1stColor`, `HipShade1stStep`, `HipShade1stFeather`, `HipShade2ndColor`, `HipShade2ndStep`, `HipShade2ndFeather` | as the body's | the same values for the hip area |

At `ShadeSteps` 1 the values of the soft shading (`TerminatorColor`, `ShadowTint`, `ShadowPosition`, `ShadowEdge`, `FormShade`, `ScatterWidth`, `ShadowChroma`) do nothing. A cast shadow takes the first shade colour. Not used by Cinematic Lighting.

**Hip Reject** (body material, Skin and Skin Tess) — the area from the crotch to the buttocks can refuse shading that looks odd there. The area is fixed to the body UV and follows the pose.

| Property | Default | Meaning |
| --- | --- | --- |
| `HipRejectFlesh` | 0.8 | share of Flesh Light Through that is refused |
| `HipRejectShadow` | 1 | share of the shade made by the light (toon shade, cast shadow, contact shadow) that is refused. It keeps the light from darkening the skin and never lightens lit skin |
| `HipRejectRound` | 0.01 | share of Round Shade that is refused |
| `HipRejectRim` | 0 | share of Rim Light and Skin Sheen that is refused |
| `HipRejectRange` | 20 | size of the area: about 6 slit and cleft, 16 buttocks and groin, 30 the whole hip. It fades out from half of the value |

**Rim Fold Fix** (body material, Skin and Skin Tess) — with the legs folded up, rim light, sheen and flesh light could draw a wide band along the crease of the thigh. `GRimFoldFix` (0–1, default 0 = off) takes them off the walls of a skin crease and keeps them on real outlines. `GRimFoldDepth` (0.5–10 cm, default 4): an edge counts in full when what lies beyond it is this far behind. Skin pressed against skin (between the fingers, under the breasts, the armpit) loses its rim as well.

**Nail colours** (body material, Skin and Skin Tess) — `NailColor` for the finger nails and `NailToeColor` for the toe nails. The alpha sets how much of the colour is used; it is 0 by default, so nothing is painted. For bodies that keep the game's body UV.

**User Alpha Mask** (also on `GIN/Toon Shader_Item` and `_Item Tess`) — a black-and-white picture of your own that hides parts of the mesh, for example a forehead that pokes through the hair.

| Property | Default | Meaning |
| --- | --- | --- |
| `UserAlphaMask` | white | black or transparent = hidden, white = shown. On skin it lies on the UV of the body / face texture; on items on the main texture's UV |
| `UserAlphaMaskCutoff` | 0.5 | the grey level where it cuts |
| `UserAlphaMaskInvert` | 0 | 1 = white is hidden. Without a picture, Invert 1 alone hides the whole material |

The hidden part is gone in every pass (no outline, no shadow). It is a cut, so the edge is hard.

**Surface layer** — `SkinGloss`, `SkinGlossSmoothness`, `SkinMicro`, `SkinMicroSize`, `SkinSweat`, `SkinDroplets`, `SkinDropletSize`, `SkinWetGloss`, `SkinSky`, `SkinWetDepth`.

**Detail normal** — `NormalMapDetail` has a bundled default texture (fine skin grain) and `DetailNormalTiling` (default 100). Setting the texture's own Scale in MaterialEditor overrides the tiling.

**Neck Detail Fade** (body material, Skin and Skin Tess) — the fine skin grain of the body stops sharply where the head begins, which makes the seam between body texture and face texture hard to hide. These two values thin the body's detail normal map towards that seam.

| Property | Default | Meaning |
| --- | --- | --- |
| `NeckDetailFade` | 0.85 | how much of the detail normal map (`NormalMapDetail` × `DetailNormalMapScale`) is taken away at the head seam. 0 = off, 0.5 = half the grain left at the seam, 1 = none left |
| `NeckDetailFadeLength` | 5 | how far down the neck, in cm on the standard body, the fade reaches; below that the grain is at full strength. 0.5–8 |

The fade is smooth and only changes the detail normal map; `NormalMap`, veins, colour and AO stay as they are. The seam is found on the body UV (the neck opening is at the same place on the stock body and on the uncensors checked), so pose and body proportions do not matter. It is made for the body material; on the face material it does nothing visible. Lengths above 8 cm would reach the shoulders, where the body UV has a cut, so the length is limited to 8.

**Neck Seam** (face and body material, Skin and Skin Tess) — face and body are two materials with their own textures and values, so a line can show where they meet even when the colours are close. These values make both sides look the same at the seam and let each go back to its own look over a few centimetres.

| Property | Default | Meaning |
| --- | --- | --- |
| `NeckSeamBody` | 0.91 | on the **body** material: strength of the blend at the seam. 0 = off |
| `NeckSeamFace` | 0.91 | on the **face** material: the same for the face side (heads with the standard face UV, see below). 0 = off |
| `NeckSeamLength` | 3.7 | how far, in cm on each side of the seam, the blend reaches. 0.5–5 |
| `NeckSeamGloss` | 0 | how much gloss is left at the seam (highlight, sky, detail specular, Genshin rim, sheen, MatCap). 0 = none |
| `NeckSeamShadowChroma` | 0.72 | the `ShadowChroma` used at the seam |
| `NeckSeamColor` | white, alpha 0 | a seam colour; its alpha sets how far the skin colour goes to it at the seam. 0 = keep each side's own colour |

Towards the seam the normal maps (`NormalMap`, `NormalMapDetail`), the relief of the veins and the Detail Mask fade out, and so do round shade and light flatten. At the seam both sides are lit by the mesh normals alone, which agree there on the standard face and body. The gloss goes to `NeckSeamGloss`, `ShadowChroma` to `NeckSeamShadowChroma` and the colour to `NeckSeamColor`.

How to use: since 2.10.0 the blend is on by default. `NeckSeamBody` acts on the body and `NeckSeamFace` on the face. Give both materials the same `NeckSeamLength`, `NeckSeamGloss`, `NeckSeamShadowChroma` and `NeckSeamColor`. **Use both sides:** one side alone makes the seam stronger, because the other side keeps its own look. A colour is needed only when the face and body textures differ in colour near the neck; pick it from the skin texture there. In the test, a face with `ShadowChroma` 0.25 and a body with 1 made a colour step under the chin; the same `NeckSeamShadowChroma` on both removes it.

The face side reads the seam from the face UV: on the standard face the neck opening is the bottom edge of the face UV. Many head mods keep that layout (122 of 290 face meshes checked); on heads whose neck is elsewhere on the UV, set `NeckSeamFace` to 0. A value set on the wrong material (face values on the body or the other way round) is held back by a check of the texture density, so it does not show on the soles or the scalp. `NeckDetailFade` still works and can be used together with the seam blend.

**Nipple options** (body material) — `NipNormalFade` (the areola ignores the fine skin grain), `NipAlphaLow` / `NipAlphaHigh` (edge of the nipple layer), `NipFadeRadius` / `NipFadeWidth` (a round fade), `NipSelfShadow` / `NipSelfShadowSize` (towards 0 the nipple is lit like the breast around it; **above 1 the shadow of the nipple's tip is drawn**, see below), `NipNormalMap` / `NipNormalStrength` / `NipNormalShading` (a normal map of its own).

**Nipple tip shadow** (body material, Skin and Skin Tess) — the tip of the nipple is too small for the scene's shadows, so from the front it is hard to see that it stands out. Raise `NipSelfShadow` above 1 (1.5 = half strength, 2 = full) and the shadow of the tip is drawn on the areola, on the side away from the scene light (downwards for a light from the front). `NipSelfShadowLength` sets how far it falls (0 = none), `NipSelfShadowSoftness` how soft its edge is, `NipSelfShadowColor` tints it (white = the toon shade colour only), `NipSelfShadowSize` how large a tip is looked for. It is measured in the camera's depth picture and needs a directional light with shadows. At 1 or below no tip shadow is drawn. Defaults since 2.10.0: `NipSelfShadow` 1.5, Size 2, Length 1.33, Softness 0.78, colour white.

**Veins** (body material, very faint by default since 2.10.0; `VeinAmount` 0 and `VeinCapillary` 0 switch them off) — a bundled vein map (new in 2.5.0: a procedurally generated network with tapering veins, uneven forks and a new layout on the breasts) drives `VeinAmount`, `VeinCount`, `VeinUneven`, `VeinWidth`, `VeinSoftness`, `VeinBreakup`, `VeinColor`, `VeinRelief`, capillaries (`VeinCapillary`, `VeinCapillaryWidth`, `VeinCapillaryColor`), strength per body part (`VeinBreast`, with `VeinBreastUp` above the areola and `VeinBreastDown` on the sides of the breast and below the areola, `VeinTorso`, `VeinArm`, `VeinHand`, `VeinLeg`, `VeinFoot`) and the faint blue of breast skin (`BreastBlue`, `BreastBlueColor`, `BreastBlueSpread`, `BreastBlueSize`, `BreastBlueHeight`). `VeinMask` limits them (red = veins, green = capillaries, blue = breast blue). For clearly visible veins on fair skin start with VeinAmount 0.35, VeinCount 0.45, VeinSoftness 1, the body-part values at 1, VeinBreast 1.5, VeinCapillary 0.3, BreastBlue 0.5. The map is made for the body; on the face material set `VeinAmount` and `VeinCapillary` to 0 if marks show.

**Skin overlay layers** — the game's own layers are shown in MaterialEditor: `overtex1` / `overcolor1` (body: nipple and areola picture and colour; face: lips), `overtex2` / `overcolor2` (body: pubic hair; face: blush), `overtex3` / `overcolor3` (body: a free third layer; face: eye shadow).

#### Manko layer (body material, Skin and Skin Tess)

The body can only be painted through one body texture, so the genital area has very few pixels (about 88 × 238 of a 2048 texture). The Manko layer is a second picture for that area with its own resolution, plus a MatCap of its own with a mask. It lies above the body texture and the veins and below the nipple layer, pubic hair, paint and overlays, and is lit and shaded like the body texture. Direct3D 11.

It has two modes:

- **Rectangle mode** (every body): the picture fills one rectangle of the body's UV. Simple, but it follows the body's own UV, which is stretched and squeezed around the genitals, so circles and text bend.
- **Unwrap mode** (GIN Puffy, GIN Kupaa3 and SAC Kupaa so far): the picture lies on a low-distortion unwrap of the crotch made from the mesh. Circles stay round and text stays as written. The layout is the same for the supported bodies (100 px per cm in a 2048 picture), so a picture painted for one lands close on another.

Unwrap mode, step by step (files from `GIN_Toon_Manko_Guides.zip`):

1. On the body material (`cf_m_body`), load `unwrap/<body>_unwrap_map.png` into `MankoWarp`. This is a small table that tells the shader where each vertex of that body lies in the unwrap. Never edit or resize it. The table of another body shows nothing.
2. Set `MankoGuide` to 1: a light-blue grid and a red border on the body show that the mode is on and where the picture reaches. Set it back to 0.
3. Paint on `unwrap/<body>_unwrap_guide.png` (or put `<body>_unwrap_wire.png` over your painting as a layer) and load the painting into `MankoTex`. Any size; 2048 × 2048 gives 100 px per cm. The small island on the right is the inside of the vagina (outer ring = entrance).

`examples/unwrap_test.png` (grid, circles, text) and `examples/unwrap_tone.png` (an example for Tone with the skin colour 240, 200, 190) are there to try it.

Two ways to blend with the skin around it:

- **Replace** (`MankoBlend` 0): paint only the design on a transparent ground and let its alpha fade out.
- **Tone** (`MankoBlend` 1): paint a full picture on a flat skin-coloured ground and set `MankoSkinColor` to that ground colour (the same numbers as in the paint tool). The ground disappears into the character's own skin whatever its colour; only the differences (blush, shading, lines) are carried over.

| Property | Default | Meaning |
| --- | --- | --- |
| `MankoTex` | none | the picture. RGB = colour, A = where it covers |
| `MankoWarp` | none | the vertex table of the body. With it the layer is in unwrap mode |
| `MankoStrength` | 0.7 | overall strength |
| `MankoX`, `MankoY`, `MankoWidth`, `MankoHeight` | 0.1565, 0.558, 0.0435, 0.095 | rectangle mode: centre and size of the rectangle in body UV. Not used in unwrap mode. **For the `rectangle/` guides set 0.1565, 0.552, 0.09, 0.18** |
| `MankoFade` | 0.466 | soft edge. Rectangle mode: share of the rectangle, from the edge inwards. Unwrap mode: 1 = the outer 1.5 cm of the patch. 0 = hard edge |
| `MankoBlend` | 0.58 | 0 = Replace, 1 = Tone |
| `MankoSkinColor` | white | Tone: the colour the picture uses for plain skin |
| `MankoColor` | white | tint; its alpha is a second strength |
| `MankoHue`, `MankoSaturation`, `MankoBrightness` | 0.06, 1, 1.15 | colour controls. In Tone they act on what the picture does to the skin, so plain skin stays plain skin |
| `MankoGuide` | 0 | 1 = shows the rectangle (rectangle mode) or a 16 × 16 grid of the picture and the border of the patch (unwrap mode) |
| `MankoMask` | white | red channel: where the Manko MatCap appears |
| `MankoMatCapStrength` | 0 | strength of the Manko MatCap |
| `MankoMatCapPreset`, `MankoMatCapTex`, `MankoMatCapBlend`, `MankoMatCapColor`, `MankoMatCapBlur`, `MankoMatCapNormal` | 5, none, 1.13, white, 0, 1 | as the MatCap layer's properties of the same names |

With no picture and MatCap strength 0 (the defaults) nothing changes. `rectangle/` in the guide pack holds guides for the stock body and the three bodies above. They are drawn for the rectangle that was the default up to 2.6.0: set `MankoX` 0.1565, `MankoY` 0.552, `MankoWidth` 0.09 and `MankoHeight` 0.18 to use them. To show a picture with its own colours, set `MankoStrength` 1, `MankoHue` 0, `MankoBrightness` 1 and choose `MankoBlend` 0 or 1. Limits: an update of a body mod that changes its mesh needs a new table; inside the vagina the unwrap is stretched up to about three times (for colour, not for text); the border fade follows the triangles, so it is coarser on a low-poly body.

### Iris layer (`GIN/Toon Shader_Hitomi`)

`EyeDepth`, `EyePupilSize`, `EyeLidShadow` (+ height, colour), `EyeLimbus`, `EyeFiber`, `EyeCaustic`, `EyeGlow`, `EyeHighlightGlow`, `EyeShimmer` (+ speed), `EyeMatCap`, `EyeIrisSize`. The iris does not reflect scene lights.

## Compatibility notes

- **The Skin and Skin Tess defaults changed in 2.10.0** (64 values, and 12 of the new options start switched on or tuned: softer shade steps and cast shadows, AO Shade, faint veins, the neck seam blend, Hip Reject, nipple and Manko layer values). MaterialEditor applies a profile's defaults when it sets the shader, so a card or scene changes wherever it stored no value of its own. Values you set yourself are kept. To get an old look back, enter the old values by hand; the [changelog](CHANGELOG.md#2100) lists every old and new value. The defaults are tuned on a body material: face and body share one set, so the face may want its own values (for example a smaller `ShadowBlur` and no `SkinGloss`).
- **AO Shade draws differently since 2.9.1:** it no longer shows the polygons of the mesh. A card with AO Shade on gets the new shade.
- **Shade Steps, Hip Reject, Rim Fold Fix and the nail colours** are compiled for Direct3D 11 only.
- **The vein map changed in 2.5.0.** A card with veins switched on (`VeinAmount` above 0) shows the new pattern; the vein values themselves and their defaults did not change. Cards without veins look the same.
- **Neck Detail Fade** (new in 2.5.0) and **Neck Seam** (new in 2.6.0) are part of the Direct3D 11 layer; they do nothing on Direct3D 9.
- **The Manko layer** (new in 2.4.0) is compiled for Direct3D 11 only. Its unwrap mode reads the number of each vertex, so it needs the table made for exactly the body mesh in use.
- **The Skin profile's default values changed in 2.2.0/2.3.0** (25 values: rounder and pinker shading at the edges, fine skin texture, a little gloss). MaterialEditor applies a profile's defaults when it sets the shader, so a card saved with 2.0.0 changes wherever it stored no value of its own. Values you set yourself are kept.
- **`GIN/Toon Shader_Skin Tess` is back** as a new implementation (it was removed in 2.0.0). A material saved with the old profile finds a shader again, but its old Tess values may not apply.
- **Tess profiles need Direct3D 11** and have no fallback on Direct3D 9.
- The MatCap layer, round shade, contact shadow, light flatten, inner side, fuzz, flesh glow, the nipple options, veins, AO Shade and the skin's User Alpha Mask are compiled for Direct3D 11 only. `Inflate` and the Item mask are also compiled for Direct3D 9. The skin surface layer is compiled out on Direct3D 9.
- AO Shade and the contact shadow read the camera's depth picture. Studio has it whenever the main light casts shadows. AO Shade is a screen measurement: it changes a little with the camera and carries a very fine grain, most visible with a dark `AOShadeColor`.
- `Inflate` moves each vertex along its own normal: at hard edges a large value opens a gap, and a body inflated without a mask steps away from the head at the neck (paint the neck black in `InflateMask`).
- Lit skin that renders close to white shows only faint white highlights; a darker light or a higher `TextureGamma` (about 2) makes them clearer.

## Tested

Tested in an isolated KK CharaStudio (Direct3D 11, hidden window) with character cards: all 15 profiles load and register. With the new options left alone the picture matches the previous build, apart from the new Skin defaults. Tessellation (divisions, smoothing, smoothing mask, displacement), AO Shade (bare and clothed) and the User Alpha Mask on face and item materials each change the picture as described; so did the MatCap presets, thickness, contact shadow, nipple options and veins in the builds that introduced them (2.1.0, 2.2.0).

The Manko layer (2.4.0) was tested the same way on GIN Puffy, GIN Kupaa3 and SAC Kupaa: rectangle and unwrap mode, guide, fade, Replace, Tone, colour controls, MatCap with and without mask, Skin and Skin Tess; with the layer left alone the picture matches 2.3.1.

2.5.0 was tested the same way: with `NeckDetailFade` at 0 the picture matches 2.4.0; the fade changes only the neck (Fade 0.5 / 1, Length 2 / 3 / 5 / 8, Skin and Skin Tess); on the face material it does nothing visible. The new vein map was checked on breasts, chest, arms, hands, legs, feet and back.

2.6.0 was tested the same way: with the new values left alone the picture matches 2.5.0. With `NeckSeamBody` and `NeckSeamFace` at 1 the line at the neck seam went away from the side and the back and became fainter under the chin; one side alone made it stronger. Lengths 1 / 2 / 5, a seam colour, `NeckSeamShadowChroma`, Skin and Skin Tess were checked, and face values set on the body did not reach the soles or toes. `VeinBreastUp` and `VeinBreastDown` at 0 and 2 changed only the upper and the lower part of the breast.

2.7.0–2.10.0 were tested the same way. Rim Fold Fix was checked on two bodies in folded, spread and rest poses, AO Shade on neck, shoulders, chest and hands with and without hair and clothes. Hip Reject, Shade Steps and the nail colours were measured on simple test shapes; the hip area and the nails were checked against the meshes of 38 female bodies. For 2.10.0 a character without any stored Skin value was compared with the character the defaults come from: the values on the body material are the same.

**Not yet tested:** Hip Reject, Shade Steps and the nail colours one by one on a character, the 2.10.0 defaults on other characters, KKS, Direct3D 9 at run time, the main game and Maker, choosing profiles and editing values by hand in the MaterialEditor window followed by card save and reload, a Studio item on the Item / Item Tess profiles (they were tested on character materials), other body mods and male bodies, the Neck Seam face side on head mods other than the test character's, motion (grain, tessellation while the camera moves), and frame rate. Reports are welcome in [Issues](https://github.com/GoriGinsan/GIN_TOON/issues).

## Source

`src/Shaders` holds the shader source (Unity 5.6.2f1, the Unity version of KK). `src/Textures` holds the two bundled textures. `src/manifest.xml` is the Sideloader manifest with the MaterialEditor property list. `src/Tools` holds the generator of the unwrap guides and vertex tables (`unwrap.py`, Python with numpy, scipy and Pillow; the table format is described at its top). The zipmod is built from these by compiling them into AssetBundles with Unity 5.6.2f1.

All rights reserved. No AI training and no AI-assisted extraction or reuse; see [NOTICE.txt](NOTICE.txt).

See [CHANGELOG.md](CHANGELOG.md) for changes.
