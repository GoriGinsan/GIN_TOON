// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

Shader "GIN/Toon Shader_Wet" {
Properties {
 _CinematicLighting("Cinematic Lighting",Range(0,1))=0
 _CinematicRampMix("Cinematic Toon Mix",Range(0,1))=.25
 _CinematicAmbientColor("Cinematic Ambient Color",Color)=(1,1,1,1)
 _CinematicSpecular("Cinematic Specular",Range(0,2))=1
 _CinematicEnvironment("Cinematic Environment",Range(0,1))=.15
 _CinematicNormalTiling("Cinematic Normal Tiling",Range(.25,64))=1

 _MainTex("Wet Mask RGBA",2D)="black"{}
 _Opacity("Opacity",Range(0,1))=1 _Wetness("Wet Amount",Range(0,1))=.8
 _WetDarkening("Wet Darkening",Range(0,1))=.15
 _Specular("Wet Highlight Strength",Range(0,3))=1 _SpecularColor("Wet Highlight Color",Color)=(1,1,1,1)
 _SpecularSize("Wet Highlight Size",Range(.01,1))=.12 _SpecularSoftness("Wet Highlight Softness",Range(.001,.5))=.12
 _BumpMap("Wet Normal",2D)="bump"{} _UseNormalMap("Use Wet Normal",Range(0,1))=0
 _NormalStrength("Normal Strength",Range(0,2))=1 _NormalEncoding("Unity 0 RGB 1",Range(0,1))=0 _NormalFlipY("Flip Normal Green",Range(0,1))=0
 _Droplets("Sweat Droplet Normal",Range(0,1))=0 _DropletTiling("Droplet Tiling",Range(5,100))=35
 _Cull("Cull",Float)=0 _GINShaderRevision("GIN Shader Revision",Float)=7
}
SubShader { Tags {"Queue"="Transparent+1" "RenderType"="Transparent"} Cull [_Cull] ZWrite Off ZTest LEqual Offset -1,-1 Blend One OneMinusSrcAlpha
Pass {Name "WET_FILM" Tags {"LightMode"="ForwardBase"}
CGPROGRAM
#pragma target 3.0
#pragma vertex vert
#pragma fragment frag
#pragma multi_compile_fwdbase
#pragma skip_variants LIGHTMAP_ON DIRLIGHTMAP_COMBINED DYNAMICLIGHTMAP_ON VERTEXLIGHT_ON
#include "UnityCG.cginc"
#include "Lighting.cginc"
sampler2D _MainTex,_BumpMap;float4 _MainTex_ST,_SpecularColor;
float _Opacity,_Wetness,_WetDarkening,_Specular,_SpecularSize,_SpecularSoftness,_UseNormalMap,_NormalStrength,_NormalEncoding,_NormalFlipY,_Droplets,_DropletTiling;
struct app {float4 vertex:POSITION;float3 normal:NORMAL;float4 tangent:TANGENT;float2 uv:TEXCOORD0;};
struct v2f{float4 pos:SV_POSITION;float2 uv:TEXCOORD0;float3 world:TEXCOORD1;float3 normal:TEXCOORD2;float4 tangent:TEXCOORD3;};
v2f vert(app v){v2f o;o.pos=UnityObjectToClipPos(v.vertex);o.uv=TRANSFORM_TEX(v.uv,_MainTex);o.world=mul(unity_ObjectToWorld,v.vertex).xyz;o.normal=UnityObjectToWorldNormal(v.normal);o.tangent=float4(UnityObjectToWorldDir(v.tangent.xyz),v.tangent.w*unity_WorldTransformParams.w);return o;}
float2 hash2(float2 p){return frac(sin(float2(dot(p,float2(127.1,311.7)),dot(p,float2(269.5,183.3))))*43758.5453);}
float3 unit(float3 n){return n*rsqrt(max(dot(n,n),.000001));}
fixed4 frag(v2f i,fixed facing:VFACE):SV_Target {
 float4 map=tex2D(_MainTex,i.uv);float mask=saturate(map.a*_Opacity*_Wetness);clip(mask-.00001);
 float3 n=unit(i.normal)*(facing>0?1:-1),t=unit(i.tangent.xyz-n*dot(n,i.tangent.xyz)),b=unit(cross(n,t))*i.tangent.w;
 if(dot(i.tangent.xyz,i.tangent.xyz)<.001){float3 dx=ddx(i.world),dy=ddy(i.world);float2 ux=ddx(i.uv),uy=ddy(i.uv);t=unit(dx*uy.y-dy*ux.y);b=unit(cross(n,t));}
 float3 detail=float3(0,0,1);
 if(_UseNormalMap>.5){float4 sampled=tex2D(_BumpMap,i.uv);detail=_NormalEncoding>.5?sampled.xyz*2-1:UnpackNormal(sampled);detail.xy*=_NormalStrength;detail.y*=lerp(1,-1,_NormalFlipY);detail.z=sqrt(saturate(1-dot(detail.xy,detail.xy)));}
 if(_Droplets>.0001){float2 q=i.uv*_DropletTiling,cell=floor(q),p=frac(q)-(.2+.6*hash2(cell));float cap=saturate(1-dot(p,p)*20);detail.xy+=p*cap*cap*_Droplets*8;}
 n=unit(t*detail.x+b*detail.y+n*detail.z);
 float3 v=unit(_WorldSpaceCameraPos-i.world),raw=UnityWorldSpaceLightDir(i.world);float3 l=dot(raw,raw)>.0001?unit(raw):unit(float3(.4,.7,1));float3 h=unit(l+v);
 float exponent=lerp(512,8,_SpecularSize);float variance=dot(ddx(n),ddx(n))+dot(ddy(n),ddy(n));exponent=min(exponent,1/max(.002,variance));
 float highlight=smoothstep(.5-_SpecularSoftness,.5+_SpecularSoftness,pow(saturate(dot(n,h)),exponent));
 float rim=pow(1-saturate(abs(dot(n,v))),5);float alpha=mask*(_WetDarkening*.3+rim*.08);
 float3 rgb=map.rgb*alpha*.08+_SpecularColor.rgb*_LightColor0.rgb*mask*(_Specular*highlight+rim*.12);
 return fixed4(rgb,alpha);
}
ENDCG
}
}Fallback Off}
