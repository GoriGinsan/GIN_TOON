#ifndef GIN_NATIVE_LAYERS
#define GIN_NATIVE_LAYERS
#if defined(GIN_SKIN) || defined(GIN_HITOMI)
sampler2D _overtex1,_overtex2;
float4 _overtex1_ST,_overtex2_ST,_overcolor1,_overcolor2;
#endif
#ifdef GIN_SKIN
sampler2D _overtex3,_AlphaMask,_NormalMap,_NormalMapDetail,_DetailMask;
float4 _NormalMapDetail_ST,_DetailMask_ST;
float _DetailNormalMapScale,_DiffuseNormal,_NormalStretchFade,_DetailShadow,_DetailSpecular;
float4 _overtex3_ST,_overcolor3,_AlphaMask_ST,_NormalMap_ST;
float _UseClothingMask,_ClothingMaskCutoff;
float _UseNativeSkin,_nipsize,_nip,_nip_specular,_tex1mask,_alpha_a,_alpha_b;
void ginSkinClip(float2 uv){if(_UseNativeSkin>.5&&_UseClothingMask>.5){float2 a=tex2D(_AlphaMask,uv*_AlphaMask_ST.xy+_AlphaMask_ST.zw).rg;a=max(a,1-float2(_alpha_a,_alpha_b));clip(min(a.r,a.g)-clamp(_ClothingMaskCutoff,.001,.999));}}
// Native KK skin layers, same parameter meaning as the game's own skin shader:
//  nip          1 = the layer-1 (nipple / lip) texture is resized by nipsize, 0 = fixed size
//  nipsize      0..1 size; the centre stays fixed and the ring beyond it is scaled
//  nip_specular strength of the layer-1 gloss stored in its green channel (needs tex1mask)
//  tex1mask     1 = layer-1 red is a tint mask and green a gloss mask, 0 = plain RGB texture
// gloss returns the layer-1 highlight mask so the lighting can add a real specular there.
float3 ginSkinColor(float3 base,float2 uv1,float2 uv2,float2 uv3,float4 color,out float gloss){
 gloss=0;
 if(_UseNativeSkin<.5)return base;
 // Native inputs use supplementary UVs and vertex channels, not the albedo UV.
 float radius=saturate(length(uv1-.5)*16.66667-1);
 float2 scaled=uv1*(2-1.4*_nipsize)+(.7*_nipsize-.5);
 float2 coord=lerp(uv1,lerp(uv1,scaled,radius),_nip)*color.r;
 float4 layer=tex2D(_overtex1,coord*_overtex1_ST.xy+_overtex1_ST.zw);
 float masked=saturate(_tex1mask),cover=saturate(layer.a*_overcolor1.a);
 float3 tint=lerp(layer.rgb*_overcolor1.rgb,layer.r*(_overcolor1.rgb+layer.g*_nip_specular*.33),masked);
 base=lerp(base,tint,cover);
 gloss=cover*masked*layer.g*saturate(_nip_specular);
 layer=tex2D(_overtex2,uv2*color.b*_overtex2_ST.xy+_overtex2_ST.zw);base=lerp(base,layer.rgb*_overcolor2.rgb,saturate(layer.a*_overcolor2.a));
 layer=tex2D(_overtex3,uv3*_overtex3_ST.xy+_overtex3_ST.zw);base=lerp(base,layer.rgb*_overcolor3.rgb,saturate(layer.a*_overcolor3.a));return base;
}
// r21: extra pictures on the albedo UV, above everything the game baked into the skin texture.
// Each layer is straight-alpha. keep 0: the picture is lit like skin. keep 1: its painted colour survives
// (flat/flatMask carry that part past the lighting, and the skin's gloss is not added on top of it).
// One shared sampler: the skin profile is already at the 16-sampler limit of Direct3D 11.
UNITY_DECLARE_TEX2D(_SkinOverlay1);UNITY_DECLARE_TEX2D_NOSAMPLER(_SkinOverlay2);UNITY_DECLARE_TEX2D_NOSAMPLER(_SkinOverlay3);
float4 _SkinOverlay1_ST,_SkinOverlay2_ST,_SkinOverlay3_ST,_SkinOverlayColor1,_SkinOverlayColor2,_SkinOverlayColor3;
float _SkinOverlayStrength1,_SkinOverlayStrength2,_SkinOverlayStrength3,_SkinOverlayKeepColor1,_SkinOverlayKeepColor2,_SkinOverlayKeepColor3,_PaintKeepColor;
void ginOverlayLayer(float4 c,float4 tint,float strength,float keep,inout float3 base,inout float3 flat,inout float flatMask){
 float a=saturate(c.a*tint.a*strength),k=a*saturate(keep);float3 rgb=c.rgb*tint.rgb;
 base=lerp(base,rgb,a);flat=flat*(1-a)+rgb*k;flatMask=flatMask*(1-a)+k;
}
float3 ginSkinOverlays(float3 base,float2 uv,out float3 flat,out float flatMask){
 flat=0;flatMask=0;
 ginOverlayLayer(UNITY_SAMPLE_TEX2D(_SkinOverlay1,uv*_SkinOverlay1_ST.xy+_SkinOverlay1_ST.zw),_SkinOverlayColor1,_SkinOverlayStrength1,_SkinOverlayKeepColor1,base,flat,flatMask);
 ginOverlayLayer(UNITY_SAMPLE_TEX2D_SAMPLER(_SkinOverlay2,_SkinOverlay1,uv*_SkinOverlay2_ST.xy+_SkinOverlay2_ST.zw),_SkinOverlayColor2,_SkinOverlayStrength2,_SkinOverlayKeepColor2,base,flat,flatMask);
 ginOverlayLayer(UNITY_SAMPLE_TEX2D_SAMPLER(_SkinOverlay3,_SkinOverlay1,uv*_SkinOverlay3_ST.xy+_SkinOverlay3_ST.zw),_SkinOverlayColor3,_SkinOverlayStrength3,_SkinOverlayKeepColor3,base,flat,flatMask);
 return base;
}
#endif
#ifdef GIN_HITOMI
float3 ginEyeColor(float3 base,float2 uv){float4 a=tex2D(_overtex1,uv*_overtex1_ST.xy+_overtex1_ST.zw);float4 b=tex2D(_overtex2,uv*_overtex2_ST.xy+_overtex2_ST.zw);return lerp(lerp(base,a.rgb*_overcolor1.rgb,a.a*_overcolor1.a),b.rgb*_overcolor2.rgb,b.a*_overcolor2.a);}
#endif
#endif
