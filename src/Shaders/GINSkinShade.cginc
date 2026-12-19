// GIN skin shade steps and nail colour, r39 (GIN original HLSL). Direct3D 11 only: included where GIN_STYLE and GIN_SKIN are set.
// Shade steps: two flat shade colours, each with a Step (where on the half Lambert value, 0 turned away .. 1 facing the
// light, the colour ends) and a Feather (how far below the Step it is mixed in). The values mean what 1st_ / 2nd_ShadeColor
// _Step and _Feather mean in UTS-type shaders, so numbers can be carried over. One set for the whole skin (Shade...)
// and one for the Hip Reject area (HipShade...), each with an amount: 0 = the usual shading, 1 = the two steps only.
// A cast shadow always takes the first colour; the second one comes from the angle to the light alone.
#ifndef GIN_SKIN_SHADE_INCLUDED
#define GIN_SKIN_SHADE_INCLUDED
float _ShadeSteps,_Shade1stStep,_Shade1stFeather,_Shade2ndStep,_Shade2ndFeather;
float _HipShadeSteps,_HipShade1stStep,_HipShade1stFeather,_HipShade2ndStep,_HipShade2ndFeather;
float4 _Shade1stColor,_Shade2ndColor,_HipShade1stColor,_HipShade2ndColor,_NailColor,_NailToeColor;
float ginShadeMask(float h,float aa,float at,float feather){
 feather=max(feather,max(aa,.0001));
 return 1-saturate((h-(at-feather))/feather);
}
// rgb: factor on the skin colour, a: 1 lit .. 0 in shade
float4 ginShadeSteps(float h,float aa,float cast,float4 c1,float s1,float f1,float4 c2,float s2,float f2){
 float first=max(ginShadeMask(h,aa,s1,f1),1-saturate(cast)),second=ginShadeMask(h,aa,s2,f2);
 return float4(lerp(float3(1,1,1),lerp(c1.rgb,c2.rgb,second),first),1-first);
}
// The nails have three places of their own on the body UV: all finger nails lie on one, the big toes on the second, the
// other toes on the third (the same on every body that keeps the game's UV). x: finger nails, y: toe nails. The margins
// around the places are empty, so a hard box is exact.
float ginNailBox(float2 uv,float4 box){float2 inside=step(box.xy,uv)*step(uv,box.zw);return inside.x*inside.y;}
float2 ginNails(float2 uv){
 return float2(ginNailBox(uv,float4(.801,.9213,.8453,.9975)),
               max(ginNailBox(uv,float4(.8492,.9189,.9197,.9998)),ginNailBox(uv,float4(.9288,.935,.9906,.9899))));
}
#endif
