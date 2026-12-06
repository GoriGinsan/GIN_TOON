#include "GINToonCoverage.cginc"
#include "GINNativeLayers.cginc"
float _OutlineWidth;float4 _OutlineColor;
struct outlineOut{float4 pos:SV_POSITION;float2 uv:TEXCOORD0;};
outlineOut outlineVert(appdata_base v){outlineOut o;o.uv=v.texcoord;v.vertex.xyz+=ginInflate(v.texcoord.xy,v.normal);float3 p=mul(unity_ObjectToWorld,v.vertex).xyz+UnityObjectToWorldNormal(v.normal)*_OutlineWidth;o.pos=mul(UNITY_MATRIX_VP,float4(p,1));if(_OutlineWidth<=.000001)o.pos=float4(2,2,2,1);return o;}
fixed4 outlineFrag(outlineOut i):SV_Target{clip(_OutlineWidth-.000001);
#ifdef GIN_SKIN
ginSkinClip(i.uv);
#endif
#ifdef GIN_SKIN
ginUserMask(i.uv);
#elif defined(GIN_USER_MASK)
ginUserMask(TRANSFORM_TEX(i.uv,_MainTex));
#endif
float edge;float2 uv=ginUV(TRANSFORM_TEX(i.uv,_MainTex));float alpha=ginCoverage(uv,tex2D(_MainTex,uv),edge);return fixed4(_OutlineColor.rgb,alpha*_OutlineColor.a);}
