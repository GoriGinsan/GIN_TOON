# GIN Toon Shaders

Toon shader profiles for **Koikatsu (KK)** and **Koikatsu Sunshine (KKS)**, used through **MaterialEditor**.

Character profiles use Genshin-style lighting with soft, stable cast shadows and adjustable compensation for the Studio colour filters. The skin profile adds scatter, sheen, fine skin texture and sweat; the iris profile adds depth, eyelid shadow and light effects; the alpha profile adds sheer fabric. Map and item profiles keep legacy lighting.

**Version 2.0.0.** No DLL is required.

## Download

**[Download GIN_Toon_Shaders.zipmod](https://github.com/GoriGinsan/GIN_TOON/releases/latest/download/GIN_Toon_Shaders.zipmod)**

You do not need Git, the source code, or a GitHub account. [All releases](https://github.com/GoriGinsan/GIN_TOON/releases)

## Requirements

- [BepInEx 5](https://github.com/BepInEx/BepInEx/releases) and **Sideloader** from [BepisPlugins](https://github.com/IllusionMods/BepisPlugins/releases).
- **MaterialEditor** from [KK_Plugins](https://github.com/IllusionMods/KK_Plugins/releases), to switch materials to a GIN profile and edit its values.

## Install

1. Close the game.
2. Put `GIN_Toon_Shaders.zipmod` into the game's `mods` folder.
3. If an older **GIN Toon Shaders** zipmod is in `mods` (for example `GIN Toon Shaders.zipmod`), remove it. Keep only one copy; the GUID is the same.

## Use

In MaterialEditor, set a material's shader to one of the profiles below. Cards and scenes save the shader name and the values you changed.

| Profile | For |
| --- | --- |
| `GIN/Toon Shader_Skin` | body and face skin |
| `GIN/Toon Shader_Hitomi` | iris |
| `GIN/Toon Shader_Hair` / `_HairAdd` | hair |
| `GIN/Toon Shader_Clothes` | opaque clothing |
| `GIN/Toon Shader_alpha` | transparent and sheer clothing |
| `GIN/Toon Shader_Metal` | metal parts |
| `GIN/Toon Shader_Wet` | wet surfaces |
| `GIN/Toon Shader` | general and map materials (legacy lighting) |
| `GIN/Toon Shader_Item` | Studio items (legacy lighting) |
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

### Skin layer (`GIN/Toon Shader_Skin`)

`SkinGloss`, `SkinGlossSmoothness`, `SkinMicro`, `SkinMicroSize`, `SkinSweat`, `SkinDroplets`, `SkinDropletSize`, `SkinWetGloss`, `SkinSky`, `SkinWetDepth`.

### Iris layer (`GIN/Toon Shader_Hitomi`)

`EyeDepth`, `EyePupilSize`, `EyeLidShadow` (+ height, colour), `EyeLimbus`, `EyeFiber`, `EyeCaustic`, `EyeGlow`, `EyeHighlightGlow`, `EyeShimmer` (+ speed), `EyeMatCap`, `EyeIrisSize`. The iris no longer reflects scene lights.

All of these strengths default to off, so existing cards look the same until you raise them.

## Compatibility notes

- **2.0.0 removes the `GIN/Toon Shader_Skin Tess` profile.** A material saved with it no longer finds its shader. Switch such materials to `GIN/Toon Shader_Skin`.
- The skin surface layer is compiled out on Direct3D 9.
- Lit skin that renders close to white shows only faint white highlights; a darker light or a higher `TextureGamma` (about 2) makes them clearer.

## Tested

Tested in an isolated KK CharaStudio (Direct3D 11) with two character cards: all 12 profiles load and register, and the image matches 1.15.0 apart from the removed profile.

**Not yet tested:** KKS, Maker, editing values in the MaterialEditor window followed by card save and reload, motion (skin grain flicker, eye movement with the iris layer), and frame rate. Reports are welcome in [Issues](https://github.com/GoriGinsan/GIN_TOON/issues).

## Source

`src/Shaders` holds the shader source (Unity 5.6.2f1, the Unity version of KK). `src/manifest.xml` is the Sideloader manifest with the MaterialEditor property list. The zipmod is built from these by compiling them into AssetBundles with Unity 5.6.2f1.

See [CHANGELOG.md](CHANGELOG.md) for changes.
