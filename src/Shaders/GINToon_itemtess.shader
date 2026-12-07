// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

Shader "GIN/Toon Shader_Item Tess" {Properties {
 _CinematicLighting("Cinematic Lighting",Range(0,1))=0
 _CinematicRampMix("Cinematic Toon Mix",Range(0,1))=.25
 _CinematicAmbientColor("Cinematic Ambient Color",Color)=(1,1,1,1)
 _CinematicSpecular("Cinematic Specular",Range(0,2))=1
 _CinematicEnvironment("Cinematic Environment",Range(0,1))=.15
 _CinematicNormalTiling("Cinematic Normal Tiling",Range(.25,64))=1

_MainTex("Base Color",2D)="white"{} _BaseTint("Tint",Color)=(1,1,1,1)
 _Opacity("Opacity",Range(0,1))=1 _UseTextureAlpha("Texture Alpha (Legacy Compatibility)",Range(0,1))=1 _Cutoff("Alpha Cutoff",Range(0,1))=.001
 _ShadowColor("Shadow Color",Color)=(.68,.72,.82,1) _ShadowThreshold("Shadow Threshold",Range(0,1))=.50 _ShadowSoftness("Shadow Softness",Range(.001,.5))=.15
 _Ambient("Ambient Fill",Range(0,1))=.60 _Brightness("Brightness",Range(0,2))=1
 _Metallic("Metallic",Range(0,1))=0 _Smoothness("Smoothness",Range(0,1))=.45 _Specular("Specular",Range(0,1))=.06
 _EmissionMap("Emission Mask",2D)="white"{} _EmissionColor("Emission Color",Color)=(1,1,1,1) _EmissionStrength("Emission Strength",Range(0,3))=0 _EmissionFromAlpha("Albedo Alpha is Emission",Range(0,1))=0
 _BumpMap("Normal Map",2D)="bump"{} _NormalStrength("Normal Strength",Range(0,2))=1 _ReflectionTex("Environment",2D)="gray"{}
 _VertexColor("Vertex Color Tint",Range(0,1))=0 _TerrainSplat("Terrain Blend",Float)=0 _SoilTex("Terrain Soil",2D)="white"{} _RockTex("Terrain Rock",2D)="white"{} _TerrainTiling("Terrain Rock Tiling",Float)=.25 _MacroTintMin("Terrain Minimum Tint",Float)=.8 _MacroTintMax("Terrain Maximum Tint",Float)=1.2
 _Unlit("Unlit",Range(0,1))=0 _FlowSpeed("Water Flow",Range(0,.1))=.015 _ScrollX("UV Scroll X",Range(-1,1))=0 _ScrollY("UV Scroll Y",Range(-1,1))=0 _Pulse("Emission Pulse",Range(0,1))=0 _Sky("Sky Projection",Float)=0 _Cull("Cull",Float)=0 _OutlineWidth("Outline Width",Range(0,.01))=0
 _SrcBlend("Source Blend",Float)=5 _DstBlend("Destination Blend",Float)=10 _ZWrite("Depth Write",Float)=1

 _RimColor("Rim Color",Color)=(.55,.7,1,1) _RimStrength("Rim Strength",Range(0,2))=0 _RimPower("Rim Power",Range(.1,12))=4
 _SSSColor("Skin Scatter Color",Color)=(1,.35,.25,1) _SSSStrength("Skin Scatter Strength",Range(0,1))=0
 _BandColor("Shadow Border Color",Color)=(1,.82,.56,1) _BandStrength("Shadow Border Strength",Range(0,1))=0 _BandWidth("Shadow Border Width",Range(0,1))=.25
 _AOMap("Occlusion Map",2D)="white"{} _AOStrength("Occlusion Strength",Range(0,1))=0
 _UseCustomLight("Use Custom Light",Range(0,1))=0 _CustomLightColor("Custom Light Color",Color)=(1,1,1,1) _LightYaw("Custom Light Yaw",Range(-180,180))=0 _LightPitch("Custom Light Pitch",Range(-90,90))=45
 _UseNormalMap("Use Normal Map",Range(0,1))=0 _NormalFlipY("Normal Flip Green",Range(0,1))=0 _ReceiveShadows("Receive Shadows",Range(0,1))=1
 _EyeThroughStrength("Eye Through Hair",Range(0,1))=.55 _EyeThroughDepthMax("Maximum Hair Depth",Range(.001,.3))=.08 _IrisMaskFromColor("Iris Color Mask",Range(0,1))=0
 _GenshinLighting("Genshin Lighting 0 Legacy 1 Genshin",Range(0,1))=0
 _FilterMode("Studio Filter 0 None 1 Day 2 MOD_A 3 Night 4 Between Day and MOD_A",Range(0,4))=1
 _ShadowPosition("Shadow Position",Range(0,1))=.52
 _ShadowEdge("Shadow Edge Softness",Range(0,.2))=.015
 _ShadowTint("Shadow Tint",Color)=(.76,.8,.89,1)
 _TerminatorColor("Terminator Warm Color",Color)=(1,.96,.84,1)
 _TerminatorWidth("Terminator Width",Range(0,.5))=.12
 _LightTint("Light Color Tint",Range(0,1))=.4
 _LightFollow("Light Brightness Follow",Range(0,1))=.15
 _LitBrightness("Lit Brightness",Range(0,2))=1
 _TextureGamma("Texture Gamma KK washed 1.6 correct 1",Range(.5,3))=1
 _Saturation("Saturation",Range(0,2))=1
 _GRimStrength("Rim Light",Range(0,2))=.5
 _GRimWidth("Rim Width",Range(0,1))=.3
 _GRimColor("Rim Color",Color)=(1,.96,.9,1)
 _ShadowBlur("Cast Shadow Blur Radius cm",Range(0,8))=1
 _CastShadowSoftness("Cast Shadow Softness",Range(0,1))=.7
 _FilterStrength("Studio Filter Compensation",Range(0,1))=1
 _ShadowChroma("Shadow Saturation",Range(0,1))=0
 _ColorMask("Native Color Mask",2D)="red"{}
 _Color2("Native Color 2",Color)=(1,1,1,1)
 _Color3("Native Color 3",Color)=(1,1,1,1)
 _UseColorMask("Use Color Mask",Range(0,1))=1
 _GINShaderRevision("GIN Shader Revision",Float)=23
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
 _UserAlphaMask("User Alpha Mask (black is hidden)",2D)="white"{}
 _UserAlphaMaskCutoff("User Alpha Mask Cutoff",Range(0,1))=.5
 _UserAlphaMaskInvert("User Alpha Mask Invert",Range(0,1))=0
 _Inflate("Thickness Offset mm",Range(-10,10))=0
 _InflateMask("Thickness Offset Mask R",2D)="white"{}
 _RoundShade("Round Shade",Range(0,1))=0
 _RoundShadePower("Round Shade Falloff",Range(.5,8))=2.5
 _RoundShadeColor("Round Shade Color",Color)=(.66,.64,.78,1)
 _ContactShadow("Contact Shadow",Range(0,1))=0
 _ContactShadowWidth("Contact Shadow Width cm",Range(0,6))=1.2
 _ContactShadowColor("Contact Shadow Color",Color)=(.62,.62,.78,1)
 _LightFlatten("Light Height Flatten",Range(0,1))=0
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
 _MatCap1Area("MatCap 1 Area 0 All 1-3 Color Mask RGB 4 Outside Mask",Range(0,4))=0
 _BackFaceShade("Inner Side Shade",Range(0,1))=0
 _BackFaceColor("Inner Side Color",Color)=(.55,.5,.6,1)
 _FuzzStrength("Fabric Fuzz",Range(0,2))=0
 _FuzzPower("Fabric Fuzz Falloff",Range(.5,8))=3
 _FuzzColor("Fabric Fuzz Color",Color)=(1,1,1,1)
 _RampStrength("Colored Ramp Strength",Range(0,1))=.65
 _StartColor("Light Border Color",Color)=(1,.956,.78,1) _EndColor("Shadow Border Color",Color)=(1,.86,.67,1)
 _SSSWidth("Transition Width",Range(.02,.8))=.3
 _UnshadedMap("Always Lit Mask",2D)="black"{} _UnshadedStrength("Always Lit Mask Strength",Range(0,1))=0
 _PackedMap("Packed R Rough G Metal B Spec A AO",2D)="white"{} _UsePackedMap("Use Packed Material Map",Range(0,1))=0
 _FaceSDF("Face SDF Map",2D)="gray"{} _UseFaceSDF("Use Face SDF",Range(0,1))=0 _FaceYaw("Face Forward Yaw",Range(-180,180))=0 _FaceSoftness("Face SDF Softness",Range(.001,.3))=.04
 _NormalEncoding("Normal Encoding Unity 0 RGB 1",Range(0,1))=0 _LightTintStrength("Light Color Influence",Range(0,1))=1
 _MatCapTex("MatCap",2D)="gray"{} _UseMatCapTexture("Use MatCap Texture",Range(0,1))=0 _MatCapStrength("MatCap Strength",Range(0,1))=.75 _MatCapColor("MatCap Color",Color)=(1,1,1,1) _MatCapRotation("MatCap Rotation",Range(-180,180))=0
 _MetalShadowColor("Metal Shadow Color",Color)=(.75,.78,.85,1) _MetalDetailedShadow("Metal Detailed Shadow",Range(0,1))=1 _SpecularColor("Specular Color",Color)=(1,1,1,1)
 _DepthRimStrength("Depth Rim Strength",Range(0,2))=0 _DepthRimWidth("Depth Rim Width Pixels",Range(0,8))=2 _DepthRimThreshold("Depth Rim Separation",Range(.001,1))=.025
 _HairSpecular("Hair Highlight Strength",Range(0,1))=0 _HairSpecularWidth("Hair Highlight Width",Range(.01,1))=.2

 _RampWidth("Colored Terminator Width",Range(0,.5))=.10 _RampHardness("Terminator Hardness",Range(0,1))=0
 _AOChannel("AO Channel RGBA 0-3",Range(0,3))=0 _UnshadedChannel("Unshaded Channel RGBA 0-3",Range(0,3))=0
 _FaceChannel("Face SDF Channel RGBA 0-3",Range(0,3))=0 _FaceFrameMode("Face Frame Object 0 Authored Normal 1",Range(0,1))=0
 _SpecularSize("Specular Size",Range(.01,1))=.075 _SpecularSoftness("Specular Edge Softness",Range(.001,.5))=.45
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
} SubShader {Tags {"Queue"="Geometry" "RenderType"="TransparentCutout"} Cull [_Cull] ZTest LEqual ZWrite [_ZWrite] Blend SrcAlpha OneMinusSrcAlpha
Pass {Name "OUTLINE" Tags {"LightMode"="Always"} Cull Front
CGPROGRAM
#pragma target 5.0
#pragma vertex ginTessVert
#pragma hull ginHull
#pragma domain ginDomain
#pragma fragment outlineFrag
#define GIN_TESS 1
#define GIN_SIMPLE 1
#define GIN_USER_MASK 1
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
#define GIN_USER_MASK 1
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
#define GIN_USER_MASK 1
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
#define GIN_USER_MASK 1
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
