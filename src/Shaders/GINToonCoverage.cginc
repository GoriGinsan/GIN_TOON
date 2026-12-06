#ifndef GIN_COVERAGE_INCLUDED
#define GIN_COVERAGE_INCLUDED
#include "UnityCG.cginc"
sampler2D _MainTex, _DissolveMap;
float4 _Color;float _alpha;
float4 _MainTex_ST, _BaseTint, _DissolveEdgeColor;
float _AlphaClip;
#if defined(GIN_ALPHA_SOLIDIFY)
float _AlphaSolidify;
#endif
float _Opacity,_UseTextureAlpha,_Cutoff,_Sky,_ScrollX,_ScrollY,_FlowSpeed;
float _TimeMode,_ManualTime,_TimeSpeed,_TimeOffset,_UVRotation,_UVRotationSpeed;
float _Dissolve,_DissolveChannel,_DissolveEdgeWidth,_DissolveEdgeStrength,_CastShadows;
// r28: Thickness Offset. Vertices move along the normal by a world-space distance in millimetres, scaled by the
// red channel of a mask on the first UV. Every pass (colour, outline, depth, shadow) calls this with the same
// inputs, so they stay on the same surface. At 0 the vertex is returned untouched.
sampler2D _InflateMask;float4 _InflateMask_ST;float _Inflate;
float3 ginInflate(float2 uv,float3 normal){
 float3 n=mul(normal,(float3x3)unity_WorldToObject);float l=dot(n,n);
 float w=tex2Dlod(_InflateMask,float4(uv*_InflateMask_ST.xy+_InflateMask_ST.zw,0,0)).r;
 float3 offset=mul((float3x3)unity_WorldToObject,n*(l>1e-12?rsqrt(l):0))*(_Inflate*.001*w);
 return _Inflate==0?float3(0,0,0):offset;
}
// A step along the normal of a given length in metres of the world, whatever the scale of the object.
float3 ginAlongNormal(float3 normal,float metres){
 float3 n=mul(normal,(float3x3)unity_WorldToObject);float l=dot(n,n);
 return mul((float3x3)unity_WorldToObject,n*(l>1e-12?rsqrt(l):0))*metres;
}
// r30 Tess profiles: values shared by the tessellation stage of every pass and by the lighting.
#ifdef GIN_TESS
float _Tessellation,_TessEdgeLength,_TessMin,_TessMax,_TessSmooth,_DisplaceStrength,_DisplaceMiddle,_DisplaceNormal;
float4 _TessSmoothMap_ST,_DisplaceMap_ST,_DisplaceMap_TexelSize;
UNITY_DECLARE_TEX2D(_TessSmoothMap);UNITY_DECLARE_TEX2D(_DisplaceMap);
#endif
float ginTime(){return lerp(_Time.y,_ManualTime,step(.5,_TimeMode))*_TimeSpeed+_TimeOffset;}
float ginChannel(float4 v,float c){float n=floor(c+.5);return n<.5?v.r:n<1.5?v.g:n<2.5?v.b:v.a;}
float2 ginUV(float2 uv){

#ifndef GIN_WATER
 if(abs(_ScrollX)+abs(_ScrollY)+abs(_UVRotation)+abs(_UVRotationSpeed)<.000001)return uv;
#endif
 float t=ginTime(),a=radians(_UVRotation+_UVRotationSpeed*t);float2 p=uv-.5;
 uv=float2(p.x*cos(a)-p.y*sin(a),p.x*sin(a)+p.y*cos(a))+.5;
 uv+=float2(_ScrollX,_ScrollY)*t;
#ifdef GIN_WATER
 uv+=float2(1,.38)*(_FlowSpeed*t);
#endif
 return uv;
}
float ginCoverage(float2 uv,float4 albedo,out float edge){
 // Texture coverage is mandatory for every profile, including legacy materials
 // which saved UseTextureAlpha=0. RGB beneath alpha zero never reaches any pass.
 float alpha=saturate(_Opacity*_BaseTint.a*_Color.a*_alpha)*saturate(albedo.a);
#if defined(GIN_ALPHA) || defined(GIN_WATER)
 clip(alpha-max(.00001,_Cutoff*step(.5,_AlphaClip)));
#elif defined(GIN_HITOMI)
 clip(alpha-.001);
#else
 clip(alpha-max(.00001,_Cutoff));
#endif
 edge=0;
 if(_Dissolve>.000001){
  // Endpoints are explicit, including all-white masks. Identical in all passes.
  clip(.999999-_Dissolve);
  float d=ginChannel(tex2D(_DissolveMap,uv),_DissolveChannel)-_Dissolve;
  clip(d);edge=1-smoothstep(0,max(.001,_DissolveEdgeWidth),d);
 }
#if defined(GIN_ALPHA_SOLIDIFY)
 // Explicit material opt in. Coverage remains clipped before solidification,
 // and material opacity is retained for deliberate whole-surface fading.
 // This shared result is used by color, outline, alpha depth and shadow.
 if(_AlphaSolidify>.0001&&_AlphaClip>.5)
  alpha=lerp(alpha,saturate(_Opacity*_BaseTint.a*_Color.a*_alpha),saturate(_AlphaSolidify));
#endif
 return alpha;
}
#endif
