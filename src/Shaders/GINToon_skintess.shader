// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

Shader "GIN/Toon Shader_Skin Tess" {Properties {
 _CinematicLighting("Cinematic Lighting",Range(0,1))=0
 _CinematicRampMix("Cinematic Toon Mix",Range(0,1))=.25
 _CinematicAmbientColor("Cinematic Ambient Color",Color)=(1,1,1,1)
 _CinematicSpecular("Cinematic Specular",Range(0,2))=1
 _CinematicEnvironment("Cinematic Environment",Range(0,1))=.15
 _CinematicNormalTiling("Cinematic Normal Tiling",Range(.25,64))=1

_MainTex("Base Color",2D)="white"{} _BaseTint("Tint",Color)=(1,1,1,1)
 _Opacity("Opacity",Range(0,1))=1 _UseTextureAlpha("Texture Alpha (Legacy Compatibility)",Range(0,1))=1 _Cutoff("Alpha Cutoff",Range(0,1))=0
 _ShadowColor("Shadow Color",Color)=(1,0.9,0.9,1) _ShadowThreshold("Shadow Threshold",Range(0,1))=.50 _ShadowSoftness("Shadow Softness",Range(.001,.5))=.5
 _Ambient("Ambient Fill",Range(0,1))=.60 _Brightness("Brightness",Range(0,2))=1
 _Metallic("Metallic",Range(0,1))=0 _Smoothness("Smoothness",Range(0,1))=.45 _Specular("Specular",Range(0,1))=0.15
 _EmissionMap("Emission Mask",2D)="white"{} _EmissionColor("Emission Color",Color)=(1,1,1,1) _EmissionStrength("Emission Strength",Range(0,3))=0 _EmissionFromAlpha("Albedo Alpha is Emission",Range(0,1))=0
 _BumpMap("Normal Map",2D)="bump"{} _NormalStrength("Normal Strength",Range(0,2))=2 _ReflectionTex("Environment",2D)="gray"{}
 _VertexColor("Vertex Color Tint",Range(0,1))=0 _TerrainSplat("Terrain Blend",Float)=0 _SoilTex("Terrain Soil",2D)="white"{} _RockTex("Terrain Rock",2D)="white"{} _TerrainTiling("Terrain Rock Tiling",Float)=.25 _MacroTintMin("Terrain Minimum Tint",Float)=.8 _MacroTintMax("Terrain Maximum Tint",Float)=1.2
 _Unlit("Unlit",Range(0,1))=0 _FlowSpeed("Water Flow",Range(0,.1))=.015 _ScrollX("UV Scroll X",Range(-1,1))=0 _ScrollY("UV Scroll Y",Range(-1,1))=0 _Pulse("Emission Pulse",Range(0,1))=0 _Sky("Sky Projection",Float)=0 _Cull("Cull",Float)=0 _OutlineWidth("Outline Width",Range(0,.01))=0
 _SrcBlend("Source Blend",Float)=5 _DstBlend("Destination Blend",Float)=10 _ZWrite("Depth Write",Float)=1

 _RimColor("Rim Color",Color)=(.55,.7,1,1) _RimStrength("Rim Strength",Range(0,2))=.0905 _RimPower("Rim Power",Range(.1,12))=4
 _SSSColor("Skin Scatter Color",Color)=(1,.35,.25,1) _SSSStrength("Skin Scatter Strength",Range(0,1))=.18
 _BandColor("Shadow Border Color",Color)=(1,.82,.56,1) _BandStrength("Shadow Border Strength",Range(0,1))=0 _BandWidth("Shadow Border Width",Range(0,1))=.25
 _AOMap("Occlusion Map",2D)="white"{} _AOStrength("Occlusion Strength",Range(0,1))=0
 _UseCustomLight("Use Custom Light",Range(0,1))=0 _CustomLightColor("Custom Light Color",Color)=(1,1,1,1) _LightYaw("Custom Light Yaw",Range(-180,180))=0 _LightPitch("Custom Light Pitch",Range(-90,90))=45
 _UseNormalMap("Use Normal Map",Range(0,1))=0 _NormalFlipY("Normal Flip Green",Range(0,1))=0 _ReceiveShadows("Receive Shadows",Range(0,1))=.9
 _EyeThroughStrength("Eye Through Hair",Range(0,1))=.55 _EyeThroughDepthMax("Maximum Hair Depth",Range(.001,.3))=.08 _IrisMaskFromColor("Iris Color Mask",Range(0,1))=0
 _GenshinLighting("Genshin Lighting 0 Legacy 1 Genshin",Range(0,1))=1
 _FilterMode("Studio Filter 0 None 1 Day 2 MOD_A 3 Night 4 Between Day and MOD_A",Range(0,4))=1
 _ShadowPosition("Shadow Position",Range(0,1))=.6
 _ShadowEdge("Shadow Edge Softness",Range(0,.5))=0.3
 _ShadowTint("Shadow Tint",Color)=(.99,.905,.92,1)
 _TerminatorColor("Terminator Warm Color",Color)=(0.5019608,0.5019608,0.5019608,1)
 _TerminatorWidth("Terminator Width",Range(0,.5))=.25
 _LightTint("Light Color Tint",Range(0,1))=.4
 _LightFollow("Light Brightness Follow",Range(0,1))=.15
 _LitBrightness("Lit Brightness",Range(0,2))=.93
 _TextureGamma("Texture Gamma KK washed 1.6 correct 1",Range(.5,3))=1.05
 _Saturation("Saturation",Range(0,2))=1.2
 _GRimStrength("Rim Light",Range(0,2))=.15
 _GRimWidth("Rim Width",Range(0,1))=.3
 _GRimColor("Rim Color",Color)=(0,0,0,1)
 _ShadowBlur("Cast Shadow Blur Radius cm",Range(0,8))=6
 _CastShadowSoftness("Cast Shadow Softness",Range(0,1))=1
 _ScatterWidth("Skin Scatter Width",Range(0,.6))=0.3
 _ScatterColor("Skin Scatter Color",Color)=(1,.42,.36,1)
 _SkinPink("Skin Pink Shift",Range(0,1))=.65
 _SheenStrength("Skin Sheen",Range(0,1))=.135
 _SheenPower("Skin Sheen Falloff",Range(.5,8))=2.5
 _SheenColor("Skin Sheen Color",Color)=(1,.93,.95,1)
 _FormShade("Skin Form Shading",Range(0,1))=.9
 _FilterStrength("Studio Filter Compensation",Range(0,1))=1
 _ShadowChroma("Shadow Saturation",Range(0,1))=0.5
 _ClothingMaskCutoff("Clothing Mask Cutoff",Range(0,1))=.5
 _NormalMapDetail("Native Detail Normal Map",2D)="bump"{}
 _DetailNormalMapScale("Detail Normal Strength",Range(0,2))=0
 _DetailMask("Native Detail Mask",2D)="black"{}
 _DiffuseNormal("Normal Map Share In Shading",Range(0,1))=0
 _NormalStretchFade("Fade Normal Maps Where Stretched",Range(0,1))=0
 _DetailShadow("Detail Mask Painted Shadow",Range(0,1))=0
 _DetailSpecular("Detail Mask Painted Highlight",Range(0,2))=0.46
 _SkinOverlay1("Skin Overlay 1",2D)="black"{} _SkinOverlayColor1("Skin Overlay 1 Color",Color)=(1,1,1,1) _SkinOverlayStrength1("Skin Overlay 1 Strength",Range(0,1))=1 _SkinOverlayKeepColor1("Skin Overlay 1 Keep Color",Range(0,1))=0.6
 _SkinOverlay2("Skin Overlay 2",2D)="black"{} _SkinOverlayColor2("Skin Overlay 2 Color",Color)=(1,1,1,1) _SkinOverlayStrength2("Skin Overlay 2 Strength",Range(0,1))=1 _SkinOverlayKeepColor2("Skin Overlay 2 Keep Color",Range(0,1))=0
 _SkinOverlay3("Skin Overlay 3",2D)="black"{} _SkinOverlayColor3("Skin Overlay 3 Color",Color)=(1,1,1,1) _SkinOverlayStrength3("Skin Overlay 3 Strength",Range(0,1))=1 _SkinOverlayKeepColor3("Skin Overlay 3 Keep Color",Range(0,1))=0
 _PaintKeepColor("Keep Painted Colors On Skin",Range(0,1))=0.62
 _PaintDensity("Paint Density",Range(0,1))=0
 _SkinGloss("Skin Gloss",Range(0,3))=0.25
 _SkinGlossSmoothness("Skin Gloss Smoothness",Range(0,1))=0.78
 _SkinMicro("Skin Texture Strength",Range(0,1))=0.015
 _SkinMicroSize("Skin Texture Size mm",Range(.2,4))=.5
 _SkinSweat("Sweat Film Amount",Range(0,1))=.0463
 _SkinDroplets("Sweat Droplets",Range(0,1))=0
 _SkinDropletSize("Sweat Droplet Size mm",Range(.5,5))=0.5
 _SkinWetGloss("Wet Gloss",Range(0,2))=1
 _SkinSky("Skin Sky Reflection",Range(0,1))=.5
 _SkinWetDepth("Wet Skin Colour Depth",Range(0,1))=0
 _GINShaderRevision("GIN Shader Revision",Float)=31
 _Tessellation("Tessellation 0 Off 1 On",Range(0,1))=1
 _TessEdgeLength("Tess Edge Length pixels (smaller is finer)",Range(2,100))=12
 _TessMin("Tess Minimum Divisions",Range(1,20))=1
 _TessMax("Tess Maximum Divisions",Range(1,20))=6
 _TessSmooth("Tess Smoothing",Range(0,1))=.5
 _TessSmoothMap("Tess Smoothing Mask R",2D)="white"{}
 _DisplaceMap("Displacement Height Map R",2D)="gray"{}
 _DisplaceStrength("Displacement Strength mm",Range(-20,20))=0
 _DisplaceMiddle("Displacement Middle Level",Range(0,1))=.5
 _DisplaceNormal("Displacement Relief In Lighting",Range(0,4))=1
 _AOShade("AO Shade",Range(0,1))=0.55
 _AOShadeDistance("AO Shade Distance cm",Range(.5,30))=5
 _AOShadeBlur("AO Shade Blur",Range(0,1))=1
 _AOShadeColor("AO Shade Color",Color)=(.87,.66,.68,1)
 _UserAlphaMask("User Alpha Mask (black is hidden)",2D)="white"{}
 _UserAlphaMaskCutoff("User Alpha Mask Cutoff",Range(0,1))=.5
 _UserAlphaMaskInvert("User Alpha Mask Invert",Range(0,1))=0
 _MankoTex("Manko Texture (RGB picture, A cover)",2D)="black"{}
 _MankoStrength("Manko Strength",Range(0,1))=0.7
 _MankoX("Manko Center X in body UV",Range(0,1))=.1565
 _MankoY("Manko Center Y in body UV",Range(0,1))=0.5576578
 _MankoWidth("Manko Width in body UV",Range(.005,1))=0.0435
 _MankoHeight("Manko Height in body UV",Range(.005,1))=0.095
 _MankoFade("Manko Edge Fade",Range(0,1))=0.466
 _MankoBlend("Manko Blend 0 Replace 1 Tone The Skin",Range(0,1))=0.58
 _MankoSkinColor("Manko Skin Color Of The Picture (for Tone)",Color)=(1,1,1,1)
 _MankoColor("Manko Color",Color)=(1,1,1,1)
 _MankoHue("Manko Hue Shift",Range(-.5,.5))=0.06
 _MankoSaturation("Manko Saturation",Range(0,2))=1
 _MankoBrightness("Manko Brightness",Range(0,2))=1.15
 _MankoGuide("Manko Guide Frame 0 Off 1 On",Range(0,1))=0
 _MankoWarp("Manko Unwrap Map Of The Body (do not edit)",2D)="black"{}
 _MankoMask("Manko MatCap Mask R",2D)="white"{}
 _MankoMatCapStrength("Manko MatCap Strength",Range(0,2))=0
 _MankoMatCapPreset("Manko MatCap Picture 0 Texture 1 Studio 2 Soft Top 3 Rim 4 Anime Gloss 5 Vinyl 6 Satin 7 Hair Ring 8 Volume 9 Chrome",Range(0,9))=5
 _MankoMatCapTex("Manko MatCap Texture",2D)="black"{}
 _MankoMatCapBlend("Manko MatCap Blend 0 Add 1 Multiply 2 Screen 3 Mix",Range(0,3))=1.13
 _MankoMatCapColor("Manko MatCap Color",Color)=(1,1,1,1)
 _MankoMatCapBlur("Manko MatCap Blur",Range(0,1))=0
 _MankoMatCapNormal("Manko MatCap Follows Normal Map",Range(0,1))=1
 _NeckDetailFade("Neck Detail Fade (alpha of the detail normal taken away at the head seam)",Range(0,1))=0.85
 _NeckDetailFadeLength("Neck Detail Fade Length cm (from the head seam down the neck)",Range(.5,8))=5
 _NeckSeamBody("Neck Seam Body (body material: the same as the face at the head seam)",Range(0,1))=0.91
 _NeckSeamFace("Neck Seam Face (face material, heads with the standard face UV)",Range(0,1))=0.91
 _NeckSeamLength("Neck Seam Length cm (on each side of the seam)",Range(.5,5))=3.7
 _NeckSeamGloss("Neck Seam Gloss (gloss, rim and sheen left at the seam)",Range(0,1))=0
 _NeckSeamShadowChroma("Neck Seam Shadow Chroma (Shadow Saturation at the seam; keep it the same on face and body)",Range(0,1))=0.72
 _NeckSeamColor("Neck Seam Color (alpha: how much the skin takes it at the seam)",Color)=(1,1,1,0)
 _GRimFoldFix("Rim Fold Fix (no rim, sheen or flesh light on the walls of a skin crease; body material)",Range(0,1))=0
 _GRimFoldDepth("Rim Fold Depth cm (an edge counts in full when what lies beyond it is this far behind)",Range(.5,10))=4
 _HipRejectFlesh("Hip Reject Flesh (crotch to buttocks: no light through flesh; body material)",Range(0,1))=0.8
 _HipRejectShadow("Hip Reject Shadow (crotch to buttocks: the light makes no shade; does not lighten lit skin; body material)",Range(0,1))=1
 _HipRejectRound("Hip Reject Round (crotch to buttocks: no Round Shade; body material)",Range(0,1))=0.01
 _HipRejectRim("Hip Reject Rim (crotch to buttocks: no rim light and no sheen; body material)",Range(0,1))=0
 _HipRejectRange("Hip Reject Range (6 slit and cleft, 16 buttocks and groin, 30 the whole hip)",Range(4,30))=20
 _ShadeSteps("Shade Steps (0 usual shading, 1 two colours with step and feather; the same on face and body)",Range(0,1))=0.5
 _Shade1stColor("Shade 1st Color",Color)=(.99,.905,.92,1)
 _Shade1stStep("Shade 1st Step",Range(0,1))=.5
 _Shade1stFeather("Shade 1st Feather",Range(.0001,1))=0.5
 _Shade2ndColor("Shade 2nd Color",Color)=(.93,.8,.83,1)
 _Shade2ndStep("Shade 2nd Step",Range(0,1))=0.5
 _Shade2ndFeather("Shade 2nd Feather",Range(.0001,1))=0.5
 _HipShadeSteps("Hip Shade Steps (0 as the rest of the skin, 1 a set of its own on the Hip Reject area; body material)",Range(0,1))=0.6
 _HipShade1stColor("Hip Shade 1st Color",Color)=(.99,.905,.92,1)
 _HipShade1stStep("Hip Shade 1st Step",Range(0,1))=.5
 _HipShade1stFeather("Hip Shade 1st Feather",Range(.0001,1))=0.5
 _HipShade2ndColor("Hip Shade 2nd Color",Color)=(.93,.8,.83,1)
 _HipShade2ndStep("Hip Shade 2nd Step",Range(0,1))=0.5
 _HipShade2ndFeather("Hip Shade 2nd Feather",Range(.0001,1))=0.5
 _NailColor("Nail Color (finger nails; alpha: how much; body material)",Color)=(1,.45,.55,0)
 _NailToeColor("Nail Toe Color (toe nails; alpha: how much; body material)",Color)=(1,.45,.55,0)
 _DetailNormalTiling("Detail Normal Tiling (small tile texture at Scale 1)",Range(1,400))=100
 _NipNormalFade("Nip Area Ignores Body Normal Maps",Range(0,1))=1
 _NipAlphaLow("Nip Edge Alpha Cut",Range(0,1))=0
 _NipAlphaHigh("Nip Edge Alpha Full",Range(0,1))=1
 _NipFadeRadius("Nip Edge Fade Radius (2 Off)",Range(0,2))=1
 _NipFadeWidth("Nip Edge Fade Width",Range(.01,1))=0.27
 _NipSelfShadow("Nip Self Shadow (above 1 adds the tip shadow)",Range(0,2))=1.5
 _NipSelfShadowSize("Nip Self Shadow Size",Range(.3,4))=2
 _NipSelfShadowLength("Nip Self Shadow Length (above 1)",Range(0,3))=1.33
 _NipSelfShadowSoftness("Nip Self Shadow Softness (above 1)",Range(0,1))=0.78
 _NipSelfShadowColor("Nip Self Shadow Color (above 1)",Color)=(1,1,1,1)
 _NipNormalMap("Nip Normal Map",2D)="bump"{}
 _NipNormalStrength("Nip Normal Strength",Range(0,3))=3
 _NipNormalShading("Nip Normal Share In Shading",Range(0,1))=1
 _VeinMap("Vein Map RGB Levels A Capillaries",2D)="black"{}
 _VeinMask("Vein Mask R Veins G Capillaries B Breast Blue",2D)="white"{}
 _VeinAmount("Vein Opacity",Range(0,1))=0.083
 _VeinCount("Vein Count",Range(0,1))=.6
 _VeinUneven("Vein Count Unevenness",Range(0,1))=1
 _VeinWidth("Vein Width mm",Range(-1,2))=0
 _VeinSoftness("Vein Edge Softness mm",Range(.1,3))=3
 _VeinBreakup("Vein Depth Fade",Range(0,1))=0.147
 _VeinColor("Vein Color",Color)=(0.5146595,0.7265586,0.891369,1)
 _VeinRelief("Vein Relief",Range(0,1))=0.33
 _VeinCapillary("Capillary Opacity",Range(0,1))=0.1
 _VeinCapillaryWidth("Capillary Width mm",Range(-.3,1))=0
 _VeinCapillaryColor("Capillary Color",Color)=(.9,.56,.6,1)
 _VeinBreast("Veins On Breast",Range(0,2))=0.45
 _VeinBreastUp("Veins On Breast Above The Areola",Range(0,2))=0.53
 _VeinBreastDown("Veins On Breast Sides And Below The Areola",Range(0,2))=1.1
 _VeinTorso("Veins On Torso",Range(0,2))=0.27
 _VeinArm("Veins On Arm",Range(0,2))=0.185
 _VeinHand("Veins On Hand",Range(0,2))=0.23
 _VeinLeg("Veins On Leg",Range(0,2))=0.2
 _VeinFoot("Veins On Foot",Range(0,2))=0.8
 _BreastBlue("Breast Blue Tint",Range(0,1))=0
 _BreastBlueColor("Breast Blue Color",Color)=(.72,.83,.96,1)
 _BreastBlueSpread("Breast Blue Spread 0 Along Veins 1 Even",Range(0,1))=.6
 _BreastBlueSize("Breast Blue Size",Range(.2,1.5))=1
 _BreastBlueHeight("Breast Blue Upper Side Bias",Range(-1,1))=.3
 _Inflate("Thickness Offset mm",Range(-10,10))=0
 _InflateMask("Thickness Offset Mask R",2D)="white"{}
 _RoundShade("Round Shade",Range(0,1))=.7
 _RoundShadePower("Round Shade Falloff",Range(.5,8))=1.26
 _RoundShadeColor("Round Shade Color",Color)=(.86,.62,.62,1)
 _ContactShadow("Contact Shadow",Range(0,1))=.1245
 _ContactShadowWidth("Contact Shadow Width cm",Range(0,6))=1.2
 _ContactShadowColor("Contact Shadow Color",Color)=(.9,.7,.72,1)
 _LightFlatten("Light Height Flatten",Range(0,1))=0.01
 _MatCapMask("MatCap Mask R",2D)="white"{}
 _MatCapPerspective("MatCap Perspective Correction",Range(0,1))=1
 _MatCapWorldUp("MatCap Stays Upright",Range(0,1))=0
 _MatCap1Tex("MatCap 1 Texture",2D)="black"{}
 _MatCap1Preset("MatCap 1 Picture 0 Texture 1 Studio 2 Soft Top 3 Rim 4 Anime Gloss 5 Vinyl 6 Satin 7 Hair Ring 8 Volume 9 Chrome",Range(0,9))=2
 _MatCap1Strength("MatCap 1 Strength",Range(0,2))=0
 _MatCap1Color("MatCap 1 Color",Color)=(1,1,1,1)
 _MatCap1Blend("MatCap 1 Blend 0 Add 1 Multiply 2 Screen 3 Mix",Range(0,3))=0
 _MatCap1Blur("MatCap 1 Blur",Range(0,1))=0
 _MatCap1Zoom("MatCap 1 Zoom",Range(.25,4))=1
 _MatCap1Rotation("MatCap 1 Rotation",Range(-180,180))=0
 _MatCap1Normal("MatCap 1 Normal Map Share",Range(0,1))=1
 _MatCap1Shadow("MatCap 1 Dim In Shadow",Range(0,1))=.5
 _MatCap1Albedo("MatCap 1 Tint By Base Color",Range(0,1))=0
 _FleshGlow("Flesh Light Through",Range(0,2))=.4866
 _FleshThickness("Flesh Thickness",Range(0,1))=.5
 _FleshGlowColor("Flesh Light Through Color",Color)=(0.5193452,0.5193452,0.5193452,1)
 _RampStrength("Colored Ramp Strength",Range(0,1))=.14
 _StartColor("Light Border Color",Color)=(1,.956,.78,1) _EndColor("Shadow Border Color",Color)=(1,.86,.67,1)
 _SSSWidth("Transition Width",Range(.02,.8))=.3
 _UnshadedMap("Always Lit Mask",2D)="black"{} _UnshadedStrength("Always Lit Mask Strength",Range(0,1))=0
 _PackedMap("Packed R Rough G Metal B Spec A AO",2D)="white"{} _UsePackedMap("Use Packed Material Map",Range(0,1))=0
 _FaceSDF("Face SDF Map",2D)="gray"{} _UseFaceSDF("Use Face SDF",Range(0,1))=0 _FaceYaw("Face Forward Yaw",Range(-180,180))=0 _FaceSoftness("Face SDF Softness",Range(.001,.3))=.04
 _NormalEncoding("Normal Encoding Unity 0 RGB 1",Range(0,1))=0 _LightTintStrength("Light Color Influence",Range(0,1))=1
 _MatCapTex("MatCap",2D)="gray"{} _UseMatCapTexture("Use MatCap Texture",Range(0,1))=0 _MatCapStrength("MatCap Strength",Range(0,1))=.75 _MatCapColor("MatCap Color",Color)=(1,1,1,1) _MatCapRotation("MatCap Rotation",Range(-180,180))=0
 _MetalShadowColor("Metal Shadow Color",Color)=(.75,.78,.85,1) _MetalDetailedShadow("Metal Detailed Shadow",Range(0,1))=1 _SpecularColor("Specular Color",Color)=(0.6714286,0.7887762,1,1)
 _DepthRimStrength("Depth Rim Strength",Range(0,2))=0 _DepthRimWidth("Depth Rim Width Pixels",Range(0,8))=2 _DepthRimThreshold("Depth Rim Separation",Range(.001,1))=.025
 _HairSpecular("Hair Highlight Strength",Range(0,1))=0 _HairSpecularWidth("Hair Highlight Width",Range(.01,1))=.2

 _RampWidth("Colored Terminator Width",Range(0,.5))=0 _RampHardness("Terminator Hardness",Range(0,1))=0
 _AOChannel("AO Channel RGBA 0-3",Range(0,3))=0 _UnshadedChannel("Unshaded Channel RGBA 0-3",Range(0,3))=0
 _FaceChannel("Face SDF Channel RGBA 0-3",Range(0,3))=0 _FaceFrameMode("Face Frame Object 0 Authored Normal 1",Range(0,1))=0
 _SpecularSize("Specular Size",Range(.01,1))=0.15 _SpecularSoftness("Specular Edge Softness",Range(.001,.5))=.5
 _HairDirection("Hair Along UV: Vertical 0 Horizontal 1",Range(0,1))=0 _HairSpecularShift("Hair Highlight Shift",Range(-1,1))=0
 _LightIntensityInfluence("Light Intensity Influence",Range(0,1))=.65 _AdditionalLights("Additional Pixel Lights",Range(0,2))=1
 _TimeMode("Time Auto 0 Manual 1",Range(0,1))=0 _ManualTime("Manual Time Seconds",Float)=0 _TimeSpeed("Time Speed",Float)=1 _TimeOffset("Time Offset Seconds",Float)=0
 _UVRotation("UV Rotation Degrees",Range(-180,180))=0 _UVRotationSpeed("UV Rotation Degrees Per Second",Float)=0
 _PulseSpeed("Pulse Radians Per Second",Float)=2.5
 _DissolveMap("Dissolve Map",2D)="white"{} _Dissolve("Dissolve Progress",Range(0,1))=0 _DissolveChannel("Dissolve Channel RGBA 0-3",Range(0,3))=0
 _DissolveEdgeWidth("Dissolve Edge Width",Range(.001,.3))=.04 _DissolveEdgeColor("Dissolve Edge Color",Color)=(1,.35,.05,1) _DissolveEdgeStrength("Dissolve Edge Emission",Range(0,10))=0
 _EmissionChannel("Emission RGB -1 RGBA 0-3",Range(-1,3))=-1
 _ZTest("Depth Test Unity Compare 1-8",Range(1,8))=4 _CastShadows("Cast Shadows",Range(0,1))=1
 _EyeThroughEnabled("Eye Overlay Explicit Opt In",Range(0,1))=0 _HairStencilRef("Hair Eye Stencil ID 1-127",Range(1,127))=1
 _Wetness("Wetness",Range(0,1))=0 _WetDarkening("Wet Color Darkening",Range(0,1))=.25 _WetSmoothness("Wet Smoothness",Range(0,1))=.92

 _Color("Native Tint",Color)=(1,1,1,1)
 _alpha("Native Alpha",Float)=1
 _OutlineColor("Outline Color",Color)=(.06,.045,.08,1)

 _UseNativeSkin("Native Skin Layers",Float)=1
 _overtex1("Native Layer 1",2D)="black"{} _overcolor1("Native Layer Color 1",Color)=(1,1,1,1)
 _overtex2("Native Layer 2",2D)="black"{} _overcolor2("Native Layer Color 2",Color)=(1,1,1,1)
 _overtex3("Native Layer 3",2D)="black"{} _overcolor3("Native Layer Color 3",Color)=(1,1,1,1)
 _AlphaMask("Native Clothing Alpha Mask",2D)="white"{} _alpha_a("Native Alpha A",Float)=1 _alpha_b("Native Alpha B",Float)=1
 _nipsize("Native Layer Size",Float)=.5 _nip("Native Layer Mapping",Float)=0 _nip_specular("Native Layer Detail",Float)=0 _tex1mask("Native Layer Mask Mode",Float)=0
 _NormalMap("Native Normal Map",2D)="bump"{}

 _UseClothingMask("Use Native Clothing Mask",Range(0,1))=1
} SubShader {Tags {"Queue"="AlphaTest" "RenderType"="TransparentCutout"} Cull [_Cull] ZTest LEqual ZWrite [_ZWrite] Blend SrcAlpha OneMinusSrcAlpha
Pass {Name "OUTLINE" Tags {"LightMode"="Always"} Cull Front
CGPROGRAM
#pragma target 5.0
#pragma vertex ginTessVert
#pragma hull ginHull
#pragma domain ginDomain
#pragma fragment outlineFrag
#define GIN_TESS 1
#define GIN_SIMPLE 1
#define GIN_SKIN 1
#include "GINOutline.cginc"
#define GIN_TESS_OUTLINE 1
#define GIN_TESS_OUT outlineOut
#define GIN_TESS_BASE_VERT outlineVert
#include "GINTess.cginc"
ENDCG
}
Pass {Name "FORWARD" Tags {"LightMode"="ForwardBase"} 
CGPROGRAM
#pragma target 5.0
#pragma vertex ginTessVert
#pragma hull ginHull
#pragma domain ginDomain
#pragma fragment frag
#pragma multi_compile_fwdbase
#pragma skip_variants LIGHTMAP_ON DIRLIGHTMAP_COMBINED DYNAMICLIGHTMAP_ON VERTEXLIGHT_ON
#pragma shader_feature GIN_VERTEX_COLOR
#define GIN_TESS 1
#define GIN_SIMPLE 1
#define GIN_SKIN 1
#include "GINToonCore.cginc"
#define GIN_TESS_FULL 1
#define GIN_TESS_OUT v2f
#include "GINTess.cginc"
ENDCG
}
Pass {Name "FORWARD_ADD" Tags {"LightMode"="ForwardAdd"} Blend SrcAlpha One ZWrite Off
CGPROGRAM
#pragma target 5.0
#pragma vertex ginTessVert
#pragma hull ginHull
#pragma domain ginDomain
#pragma fragment frag
#pragma multi_compile_fwdadd_fullshadows
#pragma skip_variants LIGHTMAP_ON DIRLIGHTMAP_COMBINED DYNAMICLIGHTMAP_ON VERTEXLIGHT_ON
#pragma shader_feature GIN_VERTEX_COLOR
#define GIN_FORWARD_ADD 1
#define GIN_TESS 1
#define GIN_SIMPLE 1
#define GIN_SKIN 1
#include "GINToonCore.cginc"
#define GIN_TESS_FULL 1
#define GIN_TESS_OUT v2f
#include "GINTess.cginc"
ENDCG
}
Pass {Name "ShadowCaster" Tags {"LightMode"="ShadowCaster"} ZWrite On ZTest LEqual
CGPROGRAM
#pragma target 5.0
#pragma vertex ginTessVert
#pragma hull ginHull
#pragma domain ginDomain
#pragma fragment fragShadow
#pragma multi_compile_shadowcaster
#define GIN_TESS 1
#define GIN_SIMPLE 1
#define GIN_SKIN 1
#include "GINToonCoverage.cginc"
#include "GINNativeLayers.cginc"
struct shadowOut {V2F_SHADOW_CASTER;float2 uv:TEXCOORD1;};
shadowOut vertShadow(appdata_base v){shadowOut o;o.uv=v.texcoord;v.vertex.xyz+=ginInflate(v.texcoord.xy,v.normal);TRANSFER_SHADOW_CASTER_NORMALOFFSET(o);return o;}
#define GIN_TESS_OUT shadowOut
#define GIN_TESS_BASE_VERT vertShadow
#include "GINTess.cginc"
float4 fragShadow(shadowOut i):SV_Target{clip(.5-_Sky);clip(_CastShadows-.5);
#ifdef GIN_SKIN
ginSkinClip(i.uv);ginUserMask(i.uv);
#elif defined(GIN_USER_MASK)
ginUserMask(TRANSFORM_TEX(i.uv,_MainTex));
#endif
float edge;float2 uv=ginUV(TRANSFORM_TEX(i.uv,_MainTex));ginCoverage(uv,tex2D(_MainTex,uv),edge);SHADOW_CASTER_FRAGMENT(i)}
ENDCG
}
} Fallback Off}
