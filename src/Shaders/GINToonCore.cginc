// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'
// Upgrade NOTE: excluded shader from DX11; has structs without semantics (struct appdata members warpA,warpB)
#pragma exclude_renderers d3d11

// GIN original ShaderLab/HLSL implementation. No purchased graph or texture.
#define GIN_LIT_PASS 1
#include "GINToonCoverage.cginc"
#include "Lighting.cginc"
#include "AutoLight.cginc"
#include "GINNativeLayers.cginc"
#include "GINGenshin.cginc"
#ifdef GIN_SKIN
#include "GINSkinSurface.cginc"
#endif
sampler2D _EmissionMap,_BumpMap,_ReflectionTex,_SoilTex,_RockTex,_ColorMask;
float4 _Color2,_Color3;float _UseColorMask;
// r28: the MatCap picture owns a separate sampler state, shared by the r28 MatCap layer (GINStyle).
// The iris profile reads it with tex2Dlod (GINEye) and keeps the plain declaration.
sampler2D _AOMap,_UnshadedMap,_PackedMap,_FaceSDF;
#ifdef GIN_HITOMI
sampler2D _MatCapTex;
#else
UNITY_DECLARE_TEX2D(_MatCapTex);
#endif
UNITY_DECLARE_DEPTH_TEXTURE(_CameraDepthTexture);
float4 _ShadowColor,_EmissionColor,_RimColor,_SSSColor,_BandColor,_CustomLightColor;
// Opt in per material. Zero retains the prior lighting/alpha/emission paths.
float _CinematicLighting,_CinematicRampMix,_CinematicSpecular,_CinematicEnvironment,_CinematicNormalTiling;
float4 _CinematicAmbientColor;

float4 _StartColor,_EndColor,_MatCapColor,_MetalShadowColor,_SpecularColor,_FoamColor;
float _ShadowThreshold,_ShadowSoftness,_Ambient,_Brightness,_Metallic,_Smoothness,_Specular;
float _EmissionStrength,_EmissionFromAlpha,_Unlit,_NormalStrength,_Pulse,_PulseSpeed;
float _VertexColor,_TerrainSplat,_TerrainTiling,_MacroTintMin,_MacroTintMax;
float _RimStrength,_RimPower,_SSSStrength,_BandStrength,_BandWidth,_AOStrength,_UseCustomLight,_LightYaw,_LightPitch;
float _UseNormalMap,_NormalFlipY,_ReceiveShadows,_EyeThroughStrength,_EyeThroughDepthMax,_IrisMaskFromColor,_EyeThroughEnabled,_HairStencilRef;
float _RampStrength,_RampWidth,_RampHardness,_SSSWidth,_UnshadedStrength,_UsePackedMap,_UseFaceSDF,_FaceYaw,_FaceSoftness,_FaceFrameMode;
float _NormalEncoding,_LightTintStrength,_LightIntensityInfluence,_AdditionalLights,_AOChannel,_UnshadedChannel,_FaceChannel;
float _MatCapStrength,_MatCapRotation,_UseMatCapTexture,_MetalDetailedShadow,_DepthRimStrength,_DepthRimWidth,_DepthRimThreshold;
float _HairSpecular,_HairSpecularWidth,_HairDirection,_HairSpecularShift,_SpecularSize,_SpecularSoftness,_EmissionChannel;
float _SheerStrength,_SheerPower;float _Wetness,_WetDarkening,_WetSmoothness,_WaterNormalScale,_WaterNormalStrength,_WaterFresnel,_WaterReflection,_DepthFade,_FoamWidth,_FoamStrength;
// Manko layer, unwrap mode. MankoWarp is a vertex table of the body (made by source/guides/unwrap.py): the vertex
// function reads, by the number of the vertex, where that vertex lies in a low-distortion unwrap of the crotch, and
// the picture is laid on that unwrap. Nothing depends on the body UV, so places where the UV is squeezed or folded
// show the picture as cleanly as the rest. Layout: 256 texels wide, four blocks of Hb rows (Hb = height / 4);
// vertex i at x = i % 256, y = i / 256 of each block.
//  block 0, 1  coordinate A, B in the picture, 12 bits per axis (R = x high 8, G = y high 8, B = x low 4 | y low 4)
//  block 2     R = distance from the border of the patch, G = selector (1 main island, 128 rim of a pocket,
//              255 inside a pocket), B = 255 for a vertex of the patch
//  block 3     the vertex's place in the rectangle centre .1565/.552, size .09 x .18 of the body UV, packed like A:
//              compared with the UV of the vertex, so the table of another body shows nothing
// The last texel is a grey marker that shows whether the picture arrived as sRGB.
UNITY_DECLARE_TEX2D_NOSAMPLER(_MankoWarp);float4 _MankoWarp_TexelSize;
#if defined(GIN_SKIN) && defined(SHADER_API_D3D11)
#define GIN_WARP 1
float3 ginWarpBytes(int x,int y,float srgb){
 float3 c=_MankoWarp.Load(int3(x,y,0)).rgb;
 float3 e=lerp(c,lerp(c*12.92,1.055*pow(max(c,1e-6),1/2.4)-.055,step(.0031308,c)),srgb);
 return floor(e*255+.5);
}
float2 ginWarp12(float3 b){float xl=floor(b.z/16);return float2(b.x*16+xl,b.y*16+b.z-xl*16)/4095;}
void ginWarpVertex(uint vid,float2 uv,out float4 wa,out float2 wb){
 wa=0;wb=0;
 if(_MankoWarp_TexelSize.z>16){
  int W=(int)(_MankoWarp_TexelSize.z+.5),Hb=(int)(_MankoWarp_TexelSize.w*.25+.5);
  int x=(int)(vid%(uint)W),y=(int)(vid/(uint)W);
  if(y<Hb){
   float srgb=step(_MankoWarp.Load(int3(W-1,4*Hb-1,0)).r,.35);
   float3 c=ginWarpBytes(x,y+2*Hb,srgb);
   float2 key=ginWarp12(ginWarpBytes(x,y+3*Hb,srgb)),w=(uv-float2(.1565,.552))/float2(.09,.18)+.5;
   if(c.b>127&&max(abs(key.x-w.x),abs(key.y-w.y))<.004){
    wa=float4(ginWarp12(ginWarpBytes(x,y,srgb)),ginWarp12(ginWarpBytes(x,y+Hb,srgb)));
    wb=float2((c.g-128)/127,c.r/255);
   }
  }
 }
}
#endif
struct appdata {float4 vertex:POSITION;float3 normal:NORMAL;float4 tangent:TANGENT;float2 uv:TEXCOORD0;
#ifdef GIN_SKIN
float2 uv1:TEXCOORD1;float2 uv2:TEXCOORD2;float2 uv3:TEXCOORD3;
#endif

#if defined(GIN_VERTEX_COLOR) || defined(GIN_SKIN)
 float4 color:COLOR;
#endif
#ifdef GIN_WARP
#ifdef GIN_TESS
 float4 warpA;float2 warpB;
#else
 uint vid:SV_VertexID;
#endif
#endif
};
struct v2f {float4 pos:SV_POSITION;float2 uv:TEXCOORD0;float3 normal:TEXCOORD1;float3 world:TEXCOORD2;float4 color:TEXCOORD3;float4 tangent:TEXCOORD4;LIGHTING_COORDS(5,6) float4 screen:TEXCOORD7;
#ifdef GIN_SKIN
float4 auxiliary:TEXCOORD8;float2 auxiliary2:TEXCOORD9;
#endif
#ifdef GIN_WARP
float4 warpA:TEXCOORD10;float2 warpB:TEXCOORD11;
#endif
};
float3 safeNormal(float3 n){float l=dot(n,n);return l>1e-10&&l<1e15?n*rsqrt(l):float3(0,1,0);}
// GGX distribution, Schlick visibility and Fresnel. Material roughness and metal
// response remain separate; dielectric stone/wood are not tinted metal mirrors.
float3 ginCinematicDirect(float3 albedo,float3 n,float3 l,float3 v,float rough,float metal,float spec,float3 color,float visibility){
 float nl=saturate(dot(n,l)),nv=max(.001,saturate(dot(n,v)));
 float3 h=safeNormal(l+v);float nh=saturate(dot(n,h)),vh=saturate(dot(v,h));
 float r=clamp(rough,.10,.98),a=r*r,a2=a*a;
 float d=a2/max(.00001,3.14159265*pow(nh*nh*(a2-1)+1,2));
 float k=(r+1)*(r+1)*.125;
 float g=(nl/max(.001,nl*(1-k)+k))*(nv/max(.001,nv*(1-k)+k));
 float3 f0=lerp(float3(.04,.04,.04),saturate(albedo),saturate(metal));
 float3 f=f0+(1-f0)*pow(1-vh,5);
 float3 brdf=d*g*f/max(.004,4*nl*nv);
 float gain=saturate(spec*4)*max(0,_CinematicSpecular);
 float3 diffuse=(1-f)*(1-saturate(metal))*albedo*nl;
 return (diffuse+brdf*nl*gain*_SpecularColor.rgb)*color*saturate(visibility);
}

v2f vert(appdata v){v2f o;UNITY_INITIALIZE_OUTPUT(v2f,o);v.vertex.xyz+=ginInflate(v.uv,v.normal);float4 p=mul(unity_ObjectToWorld,v.vertex);o.world=p.xyz;
 if(_Sky>.5){p.xyz+=_WorldSpaceCameraPos;o.pos=mul(UNITY_MATRIX_VP,p);
#if defined(UNITY_REVERSED_Z)
 o.pos.z=o.pos.w*.000001;
#else
 o.pos.z=o.pos.w*.999999;
#endif
 }else {
 // Use Unity's clip-position helper consistently with the depth and shadow passes.
 o.pos=UnityObjectToClipPos(v.vertex);
 }
 
#ifdef GIN_SKIN
 o.uv=v.uv;o.auxiliary=float4(v.uv1,v.uv2);o.auxiliary2=v.uv3;
#ifdef GIN_WARP
#ifdef GIN_TESS
 o.warpA=v.warpA;o.warpB=v.warpB;
#else
 ginWarpVertex(v.vid,v.uv,o.warpA,o.warpB);
#endif
#endif
#elif defined(GIN_HITOMI)
 o.uv=v.uv;
#else
 o.uv=TRANSFORM_TEX(v.uv,_MainTex);
#endif
 o.normal=UnityObjectToWorldNormal(v.normal);
 o.tangent=float4(mul((float3x3)unity_ObjectToWorld,v.tangent.xyz),v.tangent.w*unity_WorldTransformParams.w);
#if defined(GIN_VERTEX_COLOR) || defined(GIN_SKIN)
 o.color=v.color;
#else
 o.color=1;
#endif
 TRANSFER_VERTEX_TO_FRAGMENT(o);o.screen=ComputeScreenPos(o.pos);return o;
}
float2 sphereUV(float3 n){return float2(atan2(n.x,n.z)*.15915494+.5,asin(clamp(n.y,-1,1))*.31830989+.5);}
float depthEye(float raw){
 float perspective=LinearEyeDepth(raw);
#if defined(UNITY_REVERSED_Z)
 float ortho=lerp(_ProjectionParams.z,_ProjectionParams.y,raw);
#else
 float ortho=lerp(_ProjectionParams.y,_ProjectionParams.z,raw);
#endif
 return lerp(perspective,ortho,unity_OrthoParams.w);
}
// Color positions are in lighting space. SSS continues into the deep shadow;
// hardness only sharpens the terminator, never quantizes color or time.
float3 coloredRamp(float h){
 float aa=max(fwidth(h)*.7,.0005),soft=max(aa,_ShadowSoftness);
 float band=smoothstep(_ShadowThreshold-soft,_ShadowThreshold+soft,h);
 float w=max(_RampWidth,aa),lo=_ShadowThreshold-w*.5,hi=_ShadowThreshold+w*.5;
 float borderSoft=max(aa,soft*.3*(1-_RampHardness));
 float3 scatter=lerp(_ShadowColor.rgb,_SSSColor.rgb,saturate(_SSSStrength));
 float3 tone=lerp(_ShadowColor.rgb,scatter,smoothstep(lo-max(.001,_SSSWidth),lo,h));
 tone=lerp(tone,_EndColor.rgb,smoothstep(lo-borderSoft,lo+borderSoft,h));
 tone=lerp(tone,_StartColor.rgb,smoothstep(lo,hi,h));
 tone=lerp(tone,float3(1,1,1),smoothstep(hi,hi+max(borderSoft,aa),h));
 tone=lerp(lerp(_ShadowColor.rgb,float3(1,1,1),band),tone,saturate(_RampStrength));
 if(_BandStrength>.0001){float border=1-smoothstep(0,max(aa,_BandWidth*.25),abs(h-_ShadowThreshold));tone=lerp(tone,_BandColor.rgb,border*_BandStrength);}
 return tone;
}
float3 studioMatCap(float2 uv,float rough){
 float2 p=uv*2-1;float z=sqrt(saturate(1-dot(p,p))),spread=1+rough*1.5;
 float key=exp(-pow(abs((p.x+.38)/(.24*spread)),4)-pow(abs((p.y-.22)/(.68*spread)),4));
 float fill=exp(-pow(abs((p.x-.62)/(.15*spread)),4)-pow(abs((p.y+.1)/(.50*spread)),4))*.58;
 return saturate(float3(.12,.14,.19)+float3(.24,.23,.25)*z+float3(.57,.56,.50)*key+float3(.45,.50,.58)*fill+pow(1-z,3)*.35);
}
float3 decodeNormal(float4 p){
 float3 nm;
 if(_NormalEncoding>.5){nm=p.xyz*2-1;nm.xy*=_NormalStrength;nm.z=sqrt(saturate(1-dot(nm.xy,nm.xy)));}
 else {nm=UnpackNormal(p);nm.xy*=_NormalStrength;nm.z=sqrt(saturate(1-dot(nm.xy,nm.xy)));}
 nm.y*=lerp(1,-1,_NormalFlipY);return safeNormal(nm);
}
// r28 style layer. Direct3D 9 has neither the samplers nor the constant registers for it.
#if defined(SHADER_API_D3D11) && !defined(GIN_HITOMI) && !defined(GIN_WATER)
#define GIN_STYLE 1
#include "GINStyle.cginc"
#ifdef GIN_SKIN
#include "GINSkinVeins.cginc"
#include "GINSkinHip.cginc"
#include "GINSkinShade.cginc"
#ifndef GIN_FORWARD_ADD
#include "GINSkinAO.cginc"
#endif
#endif
#endif
#if defined(SHADOWS_SCREEN) && !defined(UNITY_NO_SCREENSPACE_SHADOWS) && defined(DIRECTIONAL) && !defined(GIN_FORWARD_ADD)
// Soft main-light shadow. Unity 5.6 hands forward shaders one screen-space shadow mask whose
// edges follow the shadow-map texel grid; that grid slides under a moving character, so any
// threshold on the mask crawls. The mask is averaged over a disc of fixed WORLD radius (so
// the softness is the same at any zoom) and each tap is kept only if the depth buffer there
// lies on the plane of this surface, which stops the background's shadow bleeding across
// silhouettes. Fixed taps, no noise: the result is stable from frame to frame.
static const float2 ginDisc[16]={float2(.1768,0),float2(-.2258,.2068),float2(.0346,-.3938),float2(.2846,.3712),
 float2(-.5222,-.0924),float2(.4947,-.3147),float2(-.1655,.6155),float2(-.3156,-.6076),
 float2(.6846,.25),float2(-.7123,.294),float2(.3434,-.7337),float2(.2537,.8089),
 float2(-.7647,-.4432),float2(.8971,-.1972),float2(-.5475,.7788),float2(-.1265,-.9761)};
float ginSoftMainShadow(float2 uv,float eyeDepth,float2 depthPerUV,float radius){
 // Branch-free on purpose: D3D9 rejects texture reads with computed coordinates inside
 // dynamic flow control.
 float center=tex2Dlod(_ShadowMapTexture,float4(uv,0,0)).r;
 float2 pixel=1/max(float2(1,1),_ScreenParams.xy);
 float2 scale=abs(float2(UNITY_MATRIX_P[0][0],UNITY_MATRIX_P[1][1]))*.5*radius/lerp(max(eyeDepth,.01),1,unity_OrthoParams.w);
 scale=clamp(scale,pixel*1.5,pixel*160);
 float tolerance=radius*2+eyeDepth*.003,sum=center,weight=1;
 // The disc is turned by a per-pixel angle that depends only on the pixel position, so the
 // 16 taps do not print one repeated pattern into detailed shadows (fur, hair strands); the
 // residue is fine static grain well below the lit/shadow colour difference.
 float turn=6.2831853*frac(52.9829189*frac(dot(uv*_ScreenParams.xy,float2(.06711056,.00583715))));
 float2 spin=float2(cos(turn),sin(turn));
 UNITY_UNROLL for(int k=0;k<16;k++){
  float2 offset=float2(ginDisc[k].x*spin.x-ginDisc[k].y*spin.y,ginDisc[k].x*spin.y+ginDisc[k].y*spin.x)*scale;
  float4 tap=float4(uv+offset,0,0);
  float expected=eyeDepth+dot(offset,depthPerUV);
  float w=saturate(2-2*abs(depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,tap))-expected)/tolerance);
  sum+=tex2Dlod(_ShadowMapTexture,tap).r*w;weight+=w;
 }
 return radius<.00005?center:sum/weight;
}
#endif
#ifdef GIN_SKIN
// r22: deepen thin dark lines baked into the skin texture. The ring is wider than a paint stroke, so its brightest
// texel is the skin beside the line. Explicit gradients keep the samples valid inside the branch.
float _PaintDensity;
float3 ginPaintDensity(float3 c,float2 uv){
 float2 dx=ddx(uv),dy=ddy(uv);
#ifndef SHADER_API_D3D9
 if(_PaintDensity<=.0001)return c;
#endif
 float r=max(.00195,1.5*max(length(dx),length(dy))),q=r*.7071;
 float3 ref=c;
 ref=max(ref,tex2Dgrad(_MainTex,uv+float2(r,0),dx,dy).rgb);ref=max(ref,tex2Dgrad(_MainTex,uv-float2(r,0),dx,dy).rgb);
 ref=max(ref,tex2Dgrad(_MainTex,uv+float2(0,r),dx,dy).rgb);ref=max(ref,tex2Dgrad(_MainTex,uv-float2(0,r),dx,dy).rgb);
 ref=max(ref,tex2Dgrad(_MainTex,uv+float2(q,q),dx,dy).rgb);ref=max(ref,tex2Dgrad(_MainTex,uv-float2(q,q),dx,dy).rgb);
 ref=max(ref,tex2Dgrad(_MainTex,uv+float2(q,-q),dx,dy).rgb);ref=max(ref,tex2Dgrad(_MainTex,uv-float2(q,-q),dx,dy).rgb);
 float ink=1-ginLuma(c)/max(ginLuma(ref),.001);
 float3 deep=ref*pow(saturate(c/max(ref,.001)),1+4*saturate(_PaintDensity));
 return lerp(c,deep,smoothstep(.03,.12,ink));
}
#endif
#ifdef GIN_HITOMI
#include "GINEye.cginc"
#endif
fixed4 frag(v2f i,fixed facing:VFACE):SV_Target {
 float time=ginTime(),edge=0;
 // Screen derivatives used by the shadow filter, taken before any clip or branch.
 float viewDepth=-mul(UNITY_MATRIX_V,float4(i.world,1)).z;
 float2 screenUV=i.screen.xy/max(i.screen.w,.00001);
 float2 uvStep=float2(ddx(screenUV.x),ddy(screenUV.y));
 uvStep=float2(abs(uvStep.x)<1e-7?1e-7:uvStep.x,abs(uvStep.y)<1e-7?1e-7:uvStep.y);
 float2 depthStep=float2(ddx(viewDepth),ddy(viewDepth));
 float2 depthPerUV=clamp(depthStep,-.05,.05)/uvStep;
 float nipGloss=0,overlayMask=0,glossKeep=1,contact=0,nipCover=0,nipTip=0,areaCap=0,seamW=0;float3 overlayFlat=0;float2 nipCoord=0,veinRelief=0;float4 hip=0;float hipArea=0;
#ifdef GIN_SKIN
 float2 uv=TRANSFORM_TEX(i.uv,_MainTex);ginSkinClip(i.uv);ginUserMask(i.uv);
#elif defined(GIN_HITOMI)
 // r25: the iris picture is read where depth and pupil size put it.
 GinEye eye=ginEyeSetup(i.uv,ddx(i.world),ddy(i.world),ddx(i.uv),ddy(i.uv),safeNormal(lerp(_WorldSpaceCameraPos-i.world,UNITY_MATRIX_V[2].xyz,unity_OrthoParams.w)));
 float2 uv=eye.uv;
#else
 float2 uv=ginUV(i.uv);
#ifdef GIN_USER_MASK
 // r30: the mask follows the tiling of the base texture, but not UV scroll or rotation.
 ginUserMask(i.uv);
#endif
#endif
 float4 t=tex2D(_MainTex,uv);
#ifdef GIN_SKIN
 t.rgb=ginPaintDensity(t.rgb,uv);
 float3 skinBase=lerp(_Color.rgb,t.rgb,t.a);
#ifdef GIN_STYLE
 // r29: veins, capillaries and the blue of the breast tint the bare skin, under the nipple layer, the paint
 // layers and the overlays.
 GinVein vein=ginVeins(i.uv,ddx(i.uv),ddy(i.uv),i.auxiliary.xy,i.color.r*step(.5,_UseNativeSkin));
 skinBase*=vein.tint;veinRelief=vein.relief;
 // r33 Manko layer: a picture of its own on one rectangle of the body UV. It takes the place of the body texture
 // there: the nipple layer, the pubic hair, the paint layers and the overlays stay above it.
 GinArea area=ginAreaSetup(i.uv,i.warpA,i.warpB);float2 areaPx=abs(area.dx)+abs(area.dy);skinBase=ginAreaColor(skinBase,area);areaCap=_MankoMatCapStrength*area.cap;
#endif
 t.rgb=ginSkinColor(skinBase,i.auxiliary.xy,i.auxiliary.zw,i.auxiliary2,i.color,nipGloss,nipCover,nipCoord);
 float2 nipDx=ddx(nipCoord),nipDy=ddy(nipCoord);
 // Paint baked into the skin texture is far darker than skin: gloss added on top would turn ink grey.
 glossKeep=1-saturate(_PaintKeepColor)*smoothstep(.72,.38,ginLuma(ginToDisplay(t.rgb)));
#ifdef GIN_STYLE
 // r39 nail colour (alpha: how much); the paint layers stay above it.
 {float2 nails=ginNails(i.uv);t.rgb=lerp(t.rgb,_NailColor.rgb,nails.x*saturate(_NailColor.a));t.rgb=lerp(t.rgb,_NailToeColor.rgb,nails.y*saturate(_NailToeColor.a));}
#endif
 t.rgb=ginSkinOverlays(t.rgb,i.uv,overlayFlat,overlayMask);glossKeep*=1-overlayMask;
#ifdef GIN_STYLE
 // r35 Neck Seam: towards the head seam the colour goes to Neck Seam Color and the gloss to Neck Seam Gloss; the relief of
 // the veins goes with the normal maps.
 seamW=ginNeckSeamWeight(i.uv,ddx(i.world),ddy(i.world));veinRelief*=1-seamW;
 t.rgb=lerp(t.rgb,_NeckSeamColor.rgb,saturate(_NeckSeamColor.a)*seamW);glossKeep*=lerp(1,saturate(_NeckSeamGloss),seamW);
 // r37 Hip Reject: from the crotch to the buttocks, the share of the light through flesh (x), of the shade (y), of the round
 // shade (z) and of the rim and sheen (w) that is refused. r39: hipArea is the area itself, for the Hip shade steps.
 hip=ginHipReject(i.uv,_HipShadeSteps,hipArea);
#endif
#endif
#ifdef GIN_HITOMI
 t.rgb=ginEyeIris(eye,t.rgb);
 float4 eyeHighlights=ginEyeHighlights(i.uv,time);
 t.rgb=t.rgb*(1-eyeHighlights.a)+eyeHighlights.rgb;
#endif
 
 float opacity=ginCoverage(uv,t,edge);
#ifdef GIN_EYE_OVERLAY
 // Fail closed by default. Explicit opt in is required even for old saved values.
 clip(_EyeThroughEnabled-.5);clip(_EyeThroughStrength-.00001);
#endif

#ifndef GIN_SIMPLE
 if(_TerrainSplat>.5){
  float3 local=mul(unity_WorldToObject,float4(i.world,1)).xyz;
  float3 w=max(i.color.rgb,0);w/=max(w.x+w.y+w.z,.00001);
  float3 ng=pow(abs(safeNormal(cross(ddx(local),ddy(local)))),4);ng/=max(ng.x+ng.y+ng.z,.00001);
  float3 p=local*_TerrainTiling,rock=tex2D(_RockTex,p.yz).rgb*ng.x+tex2D(_RockTex,p.xz).rgb*ng.y+tex2D(_RockTex,p.xy).rgb*ng.z;
  t.rgb=(t.rgb*w.x+tex2D(_SoilTex,uv).rgb*w.y+rock*w.z)*lerp(_MacroTintMin,_MacroTintMax,saturate(i.color.a));
 }

#endif
 t.rgb*=lerp(float3(1,1,1),i.color.rgb,_VertexColor);
 float3 n=safeNormal(i.normal),geometric=n;
 float3 dx=ddx(i.world),dy=ddy(i.world);float2 ux=ddx(i.uv),uy=ddy(i.uv);
 float det=ux.x*uy.y-ux.y*uy.x,sgn=det<0?-1:1;
 float3 tangent=i.tangent.xyz-n*dot(n,i.tangent.xyz);
 float hand=i.tangent.w;
 if(dot(tangent,tangent)<.00001||abs(hand)<.1){tangent=(dx*uy.y-dy*ux.y)*sgn;hand=sgn;}
 tangent=safeNormal(tangent-n*dot(n,tangent));float3 bitangent=safeNormal(cross(n,tangent))*hand;
 if(facing<0){n=-n;bitangent=-bitangent;}
 // nSpec: the fully detailed normal, used by the highlight only. n keeps the share of the
 // normal map that the toon shading may see.
 float3 nSpec=n;
#ifdef GIN_SKIN
 float4 detailMask=tex2D(_DetailMask,i.uv*_DetailMask_ST.xy+_DetailMask_ST.zw);
 detailMask*=1-seamW;
#endif
 if(_UseNormalMap>.5
#ifdef GIN_SKIN
 ||_UseNativeSkin>.5
#endif
 ){
  
#ifdef GIN_SKIN
  // Stretch: world length of one unit of u against one unit of v. Skin UVs are close to
  // uniform at rest; when a joint opens (inner thigh, armpit) one direction is pulled out and
  // fine normal detail smears into streaks, so the normal maps fade out there.
  float3 worldU=dx*uy.y-dy*ux.y,worldV=dy*ux.x-dx*uy.x;
  float lengthU=dot(worldU,worldU),lengthV=dot(worldV,worldV);
  float stretch=sqrt(max(lengthU,lengthV)/max(min(lengthU,lengthV),1e-24));
  float keep=1-saturate((stretch-1.6)/1.6)*saturate(_NormalStretchFade);
  float3 nm=UnpackNormal(tex2D(_NormalMap,i.uv*_NormalMap_ST.xy+_NormalMap_ST.zw));
  float2 fineScale=_NormalMapDetail_ST.xy,shadeTilt=float2(0,0);
#ifdef GIN_STYLE
  // r29: a small tile texture left at Scale 1 (the bundled skin detail) repeats Detail Normal Tiling times.
  // A texture with a Scale of its own, or a large one (a detail map painted for the whole body), is left alone.
  if(abs(fineScale.x-1)+abs(fineScale.y-1)<.0001&&_NormalMapDetail_TexelSize.z<513)fineScale=max(_DetailNormalTiling,.01);
#endif
  float3 fine=UnpackNormal(tex2D(_NormalMapDetail,i.uv*fineScale+_NormalMapDetail_ST.zw));
  float fineStrength=_DetailNormalMapScale;
#ifdef GIN_STYLE
  // r34: the detail normal map fades out towards the head seam (Neck Detail Fade, body material).
  fineStrength*=ginNeckDetailKeep(i.uv);
#endif
  float2 full=(nm.xy*_NormalStrength+fine.xy*fineStrength)*keep*(1-seamW);
#ifdef GIN_STYLE
  // r29: the nipple area can drop the body's normal maps and take a normal map of its own; veins can stand out.
  full*=1-saturate(_NipNormalFade)*nipCover;
  float2 nipTilt=float2(0,0);
  if(nipCover*_NipNormalStrength>.0001)nipTilt=ginNipNormal(nipCoord,nipDx,nipDy);
  nipTilt=(abs(nipTilt.x)+abs(nipTilt.y)<.012?float2(0,0):nipTilt)*(_NipNormalStrength*nipCover);
  shadeTilt=veinRelief+nipTilt*saturate(_NipNormalShading);
  float2 fullSpec=full+veinRelief+nipTilt;
#else
  float2 fullSpec=full;
#endif
  nSpec=safeNormal(tangent*fullSpec.x+bitangent*fullSpec.y+n*sqrt(saturate(1-dot(fullSpec,fullSpec))));
  // Diffuse light scatters under the skin and cannot resolve pore-scale relief: the shading
  // normal takes only part of the map, the highlight takes all of it.
  nm.xy=full*saturate(_DiffuseNormal)+shadeTilt;nm.z=sqrt(saturate(1-dot(nm.xy,nm.xy)));
#else
  float2 normalUV=uv;if(_CinematicLighting>.0001)normalUV*=max(.001,_CinematicNormalTiling);
  float3 nm=decodeNormal(tex2D(_BumpMap,normalUV));
#endif
 
#ifdef GIN_WATER
  float2 second=i.uv*_WaterNormalScale-float2(.63,.9)*(time*_FlowSpeed);
  float3 nm2=decodeNormal(tex2D(_BumpMap,second));nm.xy+=nm2.xy*_WaterNormalStrength;nm=safeNormal(nm);
#endif
  n=safeNormal(tangent*nm.x+bitangent*nm.y+n*nm.z);
#ifndef GIN_SKIN
  nSpec=n;
#endif
 }
#if defined(GIN_TESS) && defined(GIN_STYLE)
 // r30 Tess profiles: the displacement map's relief turns the normal of both the shading and the highlight.
 if(_DisplaceStrength!=0&&_DisplaceNormal>.0001){
  float2 tilt=ginDisplaceTilt(i.uv,dx,dy,ux,uy);float3 lean=tangent*tilt.x+bitangent*tilt.y;
  n=safeNormal(n-lean);nSpec=safeNormal(nSpec-lean);
 }
#endif
#ifdef GIN_SKIN
 // r23: pore relief, sweat film and beads; used by the highlight only.
 GinSkin skin=ginSkinSurface(i.uv,dx,dy,ux,uy,nSpec);
#endif
 float yaw=radians(_LightYaw),pitch=radians(_LightPitch);
 float3 customLight=float3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch));
 float3 light=safeNormal(lerp(UnityWorldSpaceLightDir(i.world),customLight,_UseCustomLight)),sun=light;
#ifdef GIN_STYLE
 // Light Height Flatten: the light is laid towards the horizon, which keeps shadows under the nose, lips
 // and chin small whatever the height of the scene light. Cast shadows still follow the real light.
 // r35: at the head seam (Neck Seam) both sides take the light as it is.
 float3 level=float3(light.x,light.y*(1-saturate(_LightFlatten)*(1-seamW)),light.z);
 if(dot(level,level)>1e-4)light=normalize(level);
#endif
 float3 view=safeNormal(lerp(_WorldSpaceCameraPos-i.world,UNITY_MATRIX_V[2].xyz,unity_OrthoParams.w));
 UNITY_LIGHT_ATTENUATION(atten,i,i.world);
#if defined(GIN_FORWARD_ADD) && defined(DIRECTIONAL)
 // Unity 5.6 supplies one screen-space directional shadow mask. Reusing it
 // for another directional light produces moire. Additional directionals are fill lights.
 atten=1;
#elif defined(GIN_FORWARD_ADD) && defined(DIRECTIONAL_COOKIE)
 atten=tex2D(_LightTexture0,lightCoord).w;
#elif defined(SHADOWS_SCREEN) && !defined(UNITY_NO_SCREENSPACE_SHADOWS) && defined(DIRECTIONAL) && !defined(GIN_FORWARD_ADD)
 // World-radius, depth-aware average of the shadow mask (ShadowBlur is in centimetres).
 float stable=ginSoftMainShadow(screenUV,viewDepth,depthPerUV,max(_ShadowBlur,0)*.01);
#ifdef GIN_STYLE
 if(_ContactShadow>.0001)contact=ginContactShadow(screenUV,viewDepth,depthPerUV,mul((float3x3)UNITY_MATRIX_V,light).xy)*saturate(_ReceiveShadows)*(1-step(.5,_UseCustomLight));
#ifdef GIN_SKIN
 // r29 Nip Self Shadow: below 1 the nipple is lit as the breast around it is. Its shading normal turns to the
 // normal of the surface 1 to 1.7 cm around it (a plane fitted to the depth buffer, at size 1), and its cast shadow is
 // taken from a ring around it, so the nipple neither shades one side of itself nor drops a shadow on the
 // areola, while the shadow of an arm or of hair still crosses it.
 // The area is the nipple itself, by its place on the nipple-layer UV (0.6 cm around the middle, fading out to
 // 1 cm at size 1 on the standard breast), not the coverage of the layer picture: an areola picture can reach over half the breast.
 float nipRelease=smoothstep(.75,.98,i.color.r)*step(.5,_UseNativeSkin)*(1-smoothstep(.045*_NipSelfShadowSize,.075*_NipSelfShadowSize,length(i.auxiliary.xy-.5)))*(1-saturate(_NipSelfShadow));
 if(nipRelease>.0001){
  float3 ray=lerp((i.world-_WorldSpaceCameraPos)/max(viewDepth,.01),-UNITY_MATRIX_V[2].xyz,unity_OrthoParams.w);
  float reach=.017*sqrt(_NipSelfShadowSize);
  float4 wide=ginWideNormal(screenUV,i.world,viewDepth,ray,(dx-ray*depthStep.x)/uvStep.x,(dy-ray*depthStep.y)/uvStep.y,reach,view,1);
  n=safeNormal(lerp(n,wide.xyz,nipRelease*wide.w));
  float2 around=ginRingShadow(screenUV,viewDepth,reach*.75);
  stable=lerp(stable,max(stable,around.x),nipRelease*around.y);
  contact*=1-nipRelease;
 }
 // r31 Nip Self Shadow above 1: the shadow that the tip of the nipple drops on the areola is drawn, so the tip reads
 // as standing out, also from the front. The tip's real shape is read from the depth buffer (ginNipTipShadow).
 // The walk goes towards a light that is laid down on the breast: the side the shadow falls to follows the scene
 // light, its length does not. At Length 1 it is the shadow of a light 60 degrees off the direction the breast
 // faces, 1.7 times as long as the tip is tall; Length multiplies that. (The game's nipple is a blunt bump with
 // sloping sides: under a steeper light its shadow does not reach past its own foot, and under the real light the
 // length would jump between nothing and a long bar as the light moves. A light from straight ahead has no side
 // to fall to; the shadow then falls downwards, as from a light above.)
 // "The direction the breast faces":
 // - on the tip and up to its foot (0.075 of the nipple layer around its middle, 1 cm on the standard breast, at
 //   Size 1) it is measured once, at the middle of the nipple: the plane fitted to the depth buffer 1 to 1.7 cm
 //   around the middle (ginWideNormal). The normals of the tip itself point sideways and those at its foot lean
 //   away from it; with them the far side of the tip would stay lit and the shadow would break off at the foot.
 // - further out (from 0.13) it is the mesh normal at the pixel, so the laid-down light follows the curve of the
 //   breast. With one plane for everything the shadow never comes down on a strongly curved breast: a bar.
 // The middle is found from the pixel's nipple-layer coordinate and how it changes across the screen, followed
 // in a straight line; pixels on different polygons land on slightly different points, which the wide fit and the
 // generous distances below do not notice.
 // Only the tip throws this shadow: what the walk meets must lie within 2.2 cm (at Size 1) of the middle, and
 // the shadow fades out between 0.11 and 0.21 of the nipple layer from the middle (1.5 to 2.8 cm).
 // Softness: how gently the shadow begins where a walk only grazes the tip (0.3 to 4 mm of depth), and how wide the
 // light is (walks fanned out by 2 to 12 degrees to either side): soft sides that widen away from the tip.
 // Size: how tall a tip is searched for (1.2 cm at 1), how wide it may be and how far around it the shadow may fall.
 float2 nipFrom=i.auxiliary.xy-.5,nipFromX=ddx(i.auxiliary.xy),nipFromY=ddy(i.auxiliary.xy);
 float nipDraw=saturate(_NipSelfShadow-1)*smoothstep(.75,.98,i.color.r)*step(.5,_UseNativeSkin)*step(.0001,_NipSelfShadowLength);
 if(nipDraw>.0001){
  float away=length(nipFrom),area=1-smoothstep(.11*_NipSelfShadowSize,.21*_NipSelfShadowSize,away);
  if(area>.0001){
   float turned=nipFromX.x*nipFromY.y-nipFromX.y*nipFromY.x;turned=abs(turned)<1e-12?1e-12:turned;
   // pixels to the right and down from here to the middle of the layer
   float2 back=float2(nipFrom.y*nipFromY.x-nipFrom.x*nipFromY.y,nipFrom.x*nipFromX.y-nipFrom.y*nipFromX.x)/turned;
   float3 shift=dx*back.x+dy*back.y;shift*=min(1,.06/max(length(shift),1e-6));
   float3 middleWorld=i.world+shift,middle=mul(UNITY_MATRIX_V,float4(middleWorld,1)).xyz;middle.z=-middle.z;
   float3 plane=facing<0?-geometric:geometric;
   float onTip=1-smoothstep(.075*_NipSelfShadowSize,.13*_NipSelfShadowSize,away);
   if(onTip>.0001){
    float2 lens=abs(float2(UNITY_MATRIX_P[0][0],UNITY_MATRIX_P[1][1]));
    float2 middleUV=middle.xy*lens/lerp(max(middle.z,.01),1,unity_OrthoParams.w)*.5+.5;
    float middleDepth=depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(middleUV,0,0)));
    float wider=lerp(middleDepth/max(viewDepth,.01),1,unity_OrthoParams.w);
    float3 ray=lerp((i.world-_WorldSpaceCameraPos)/max(viewDepth,.01),-UNITY_MATRIX_V[2].xyz,unity_OrthoParams.w);
    float3 middleRay=lerp((middleWorld-_WorldSpaceCameraPos)/max(middle.z,.01),-UNITY_MATRIX_V[2].xyz,unity_OrthoParams.w);
    float4 wide=ginWideNormal(middleUV,middleWorld,middleDepth,middleRay,(dx-ray*depthStep.x)/uvStep.x*wider,(dy-ray*depthStep.y)/uvStep.y*wider,.017*sqrt(_NipSelfShadowSize),view,0);
    plane=safeNormal(lerp(plane,wide.xyz,onTip*wide.w*(1-smoothstep(.012,.02,abs(middleDepth-middle.z)))));
   }
   float upright=dot(sun,plane);float3 along=sun-plane*upright,above=float3(0,1,0)-plane*plane.y;
   float slope=1.7*_NipSelfShadowLength,tall=.012*_NipSelfShadowSize;
   float3 lean=safeNormal(safeNormal(along+above*.15)*slope+plane);
   if(upright>.0001){
    float3 seen=mul((float3x3)UNITY_MATRIX_V,lean),axis=mul((float3x3)UNITY_MATRIX_V,plane);
    float slack=(abs(depthStep.x)+abs(depthStep.y))*.75+.0002+viewDepth*.0002+slope*.00012;
    nipTip=ginNipTipShadow(screenUV,viewDepth,float3(seen.xy,-seen.z),min(tall*sqrt(1+slope*slope),.07),tall,slack,lerp(.0003,.004,saturate(_NipSelfShadowSoftness)),
                           middle,.022*_NipSelfShadowSize,float3(axis.xy,-axis.z),lerp(.035,.21,saturate(_NipSelfShadowSoftness)))
           *nipDraw*area*smoothstep(.02,.2,upright);
   }
  }
 }
#endif
#endif
 if(_ReceiveShadows>.0001&&_UseCustomLight<.5&&_Unlit<.9999){
  float zDist=dot(_WorldSpaceCameraPos-i.world,UNITY_MATRIX_V[2].xyz);
  float fade=UnityComputeShadowFade(UnityComputeShadowFadeDistance(i.world,zDist));
  atten=UnityMixRealtimeAndBakedShadows(stable,1,fade);
 }
#endif

 opacity*=lerp(1,i.color.a,_VertexColor);
 float h=dot(n,light)*.5+.5,rough=1-_Smoothness,metal=_Metallic,spec=_Specular,ao=1,unshaded=0;

#ifndef GIN_SIMPLE
 if(_UsePackedMap>.5){float4 packed=tex2D(_PackedMap,uv);rough=saturate(packed.r);metal*=packed.g;spec*=packed.b;ao=packed.a;}
 if(_AOStrength>.0001)ao*=ginChannel(tex2D(_AOMap,uv),_AOChannel);
 if(_UnshadedStrength>.0001)unshaded=ginChannel(tex2D(_UnshadedMap,uv),_UnshadedChannel)*_UnshadedStrength;
 if(_UseFaceSDF>.5){
  float3 localLight=mul((float3x3)unity_WorldToObject,light);
  // Authored flat normal/tangent input follows Unity's skinned vertex frame.
  // This requires suitable authored face data; arbitrary face meshes do not supply it.
  if(_FaceFrameMode>.5)localLight=float3(dot(light,tangent),dot(light,bitangent),dot(light,geometric));
  float a=radians(_FaceYaw);float2 frontal=float2(localLight.x*cos(a)-localLight.z*sin(a),localLight.x*sin(a)+localLight.z*cos(a));
  frontal=normalize(frontal+float2(.00001,0));float2 fuv=uv;fuv.x=frontal.x<0?1-fuv.x:fuv.x;
  float sdf=ginChannel(tex2D(_FaceSDF,fuv),_FaceChannel);
  h=smoothstep((1-frontal.y)*.5-_FaceSoftness,(1-frontal.y)*.5+_FaceSoftness,sdf);
 }

#endif

 // cast: 1 lit, 0 in cast shadow. It stays a smooth factor; only N.L (hGeo) is thresholded
 // by the Genshin terminator. Legacy lighting keeps the combined value.
 float castSoft=max(_CastShadowSoftness,.02);
 float cast=lerp(1,smoothstep(.5-.5*castSoft,.5+.5*castSoft,atten),saturate(_ReceiveShadows)*(1-_UseCustomLight));
#ifndef GIN_SIMPLE
 h=min(h,lerp(1,ao,_AOStrength));
 float hGeo=lerp(h,1,saturate(unshaded));
 cast=lerp(cast,1,saturate(unshaded));
#else
 float hGeo=h;
#endif
#ifdef GIN_SKIN
 // Native detail mask, green: painted shadow lines (collarbone, navel, knees).
 cast*=1-saturate(detailMask.g)*saturate(_DetailShadow);
 // r31: the drawn shadow of the nipple's tip is a cast shadow like any other (it takes the shade colour).
 cast*=1-nipTip;
#endif
 h=hGeo*cast;
 float3 nativeTint=_Color.rgb;
#if !defined(GIN_SKIN) && !defined(GIN_HITOMI)
 // The game's colour mask: red, green and blue areas take colour 1, 2 and 3; unmasked areas keep
 // the texture's own colour. Profiles without the property (UseColorMask 0) tint everything by colour 1.
 float3 areas=tex2D(_ColorMask,uv).rgb;
 float3 masked=lerp(lerp(lerp(float3(1,1,1),_Color.rgb,areas.r),_Color2.rgb,areas.g),_Color3.rgb,areas.b);
 nativeTint=lerp(nativeTint,masked,step(.5,_UseColorMask));
#endif
#ifdef GIN_SKIN
 nativeTint=lerp(nativeTint,float3(1,1,1),step(.5,_UseNativeSkin));
#endif
 float3 base=t.rgb*_BaseTint.rgb*nativeTint*lerp(1,1-_WetDarkening,_Wetness);
#ifdef GIN_STYLE
 // Inner Side: the back of a cloth (inside of a hem, sleeve or hood) takes its own tone, so the cloth reads as a sheet with two sides.
 if(facing<0)base*=lerp(float3(1,1,1),_BackFaceColor.rgb,saturate(_BackFaceShade));
#endif
#ifdef GIN_SKIN
 if(skin.depth>.0001)base=pow(max(base,1e-6),1+skin.depth);base*=skin.albedo;
#endif
 rough=lerp(rough,1-_WetSmoothness,_Wetness);spec=lerp(spec,max(spec,.55),_Wetness);
 // nip_specular: the green channel of the native layer-1 texture also drives a real highlight.
 spec=max(spec,nipGloss*.6);rough=lerp(rough,min(rough,.3),saturate(nipGloss));
 float3 lc=lerp(_LightColor0.rgb,_CustomLightColor.rgb,_UseCustomLight);
 float intensity=max(lc.r,max(lc.g,lc.b));float3 hue=lc/max(.0001,intensity);
 float3 lighting=lerp(float3(1,1,1),hue,(1-_Ambient)*_LightTintStrength);
 lighting*=lerp(1,lerp(_Ambient,max(0,intensity),1-unshaded),_LightIntensityInfluence);
 lighting=lerp(lighting,float3(1,1,1),saturate(unshaded));
 float3 halfv=safeNormal(light+view);
 float specPower=lerp(256,4,saturate(_SpecularSize*(.3+rough*.7)));
 float specVariance=dot(ddx(nSpec),ddx(nSpec))+dot(ddy(nSpec),ddy(nSpec));specPower=min(specPower,1/max(.002,specVariance));
 float highlight=smoothstep(.5-_SpecularSoftness,.5+_SpecularSoftness,pow(saturate(dot(nSpec,halfv)),specPower))*glossKeep;
 float band=smoothstep(_ShadowThreshold-max(.001,_ShadowSoftness),_ShadowThreshold+max(.001,_ShadowSoftness),h);
#ifdef GIN_WATER
 float waterDelta=0;
 if(_DepthFade>.0001||(_FoamWidth>.0001&&_FoamStrength>.0001)){
  float eyeDepth=-mul(UNITY_MATRIX_V,float4(i.world,1)).z;
  float sceneDepth=depthEye(SAMPLE_DEPTH_TEXTURE_PROJ(_CameraDepthTexture,UNITY_PROJ_COORD(i.screen)));
  waterDelta=max(0,sceneDepth-eyeDepth);
  if(_DepthFade>.0001)opacity*=saturate(waterDelta/_DepthFade);
 }
#endif
#ifdef GIN_FORWARD_ADD
 clip(_AdditionalLights-.00001);clip(.5-_UseCustomLight);clip(.5-_Sky);
 float direct=smoothstep(_ShadowThreshold-max(.001,_ShadowSoftness),_ShadowThreshold+max(.001,_ShadowSoftness),dot(n,light)*.5+.5);
 float3 added=(base*direct+highlight*spec*_SpecularColor.rgb)*_LightColor0.rgb*atten*_AdditionalLights*(1-_Unlit)*(1-unshaded);
#ifdef GIN_SKIN
 added+=ginSkinSpecular(skin,light,view)*_SpecularColor.rgb*_LightColor0.rgb*atten*_AdditionalLights*(1-_Unlit)*glossKeep;
#endif

 if(_CinematicLighting>.0001){
  float3 physicallyLit=ginCinematicDirect(base,n,light,view,rough,metal,spec,_LightColor0.rgb,atten);
  added=lerp(added,physicallyLit*_AdditionalLights*(1-_Unlit)*(1-unshaded),saturate(_CinematicLighting));
 }
 return fixed4(added*(1-overlayMask),opacity);
#endif
 // Derivatives are taken before any material-dependent branch.
 float hw=fwidth(hGeo);
 // r38 Hip Reject Shadow: no cast shadow, and never deeper than the middle of the light border. Lit skin keeps its value.
 float hOpen=lerp(h,max(h,max(hGeo,_ShadowThreshold)),hip.y);
 float3 legacyTone=coloredRamp(hOpen);
 float genshin=step(.5,_GenshinLighting);
 float3 result;
 // litTone: lit for the colour of the skin; on the Hip Reject area the light makes no shade. The highlights, the sheen and the
 // MatCap keep lit / band, so no gloss appears inside a shadow that was taken away.
 float lit=band,litTone=lerp(band,1,hip.y);
#if defined(GIN_SKIN) && defined(GIN_STYLE)
 // r39 shade steps (GINSkinShade.cginc): the set of the whole skin, then the set of the Hip area over it.
 float4 steps=ginShadeSteps(hGeo,hw,cast,_Shade1stColor,_Shade1stStep,_Shade1stFeather,_Shade2ndColor,_Shade2ndStep,_Shade2ndFeather);
 float stepMix=saturate(_ShadeSteps),hipMix=saturate(_HipShadeSteps)*hipArea;
 steps=lerp(steps,ginShadeSteps(hGeo,hw,cast,_HipShade1stColor,_HipShade1stStep,_HipShade1stFeather,_HipShade2ndColor,_HipShade2ndStep,_HipShade2ndFeather),
  hipMix/max(stepMix+hipMix-stepMix*hipMix,.0001));
 stepMix=stepMix+hipMix-stepMix*hipMix;
 steps.rgb=lerp(steps.rgb,float3(1,1,1),max(hip.y,saturate(unshaded)));steps.a=lerp(steps.a,1,saturate(unshaded));
#endif
 // Flattened: both sides are arithmetic only, and D3D9 may not sink fwidth() into a branch.
 UNITY_FLATTEN if(genshin>.5){
  base=ginDecodeAlbedo(base);
  float3 gtone=ginGenshinTone(hGeo,hw,unshaded,cast,n.y*.5+.5,lit);
#if defined(GIN_SKIN) && defined(GIN_STYLE)
  // r38 Hip Reject Shadow: shade goes to the tone this very place has when the light reaches it (the lit side of the
  // same curve, Form Shade included), not to white. Skin that is lit already has that tone and does not change.
  float litOpen;gtone=lerp(gtone,ginGenshinTone(hGeo,hw,1,1,n.y*.5+.5,litOpen),hip.y);
#endif
  lighting=ginLightTint(lc,unshaded);
#if defined(GIN_SKIN) && defined(GIN_STYLE)
  float litUsual=lit;lit=lerp(lit,steps.a,stepMix);
#endif
  band=lit;
  // Shadowed albedo keeps its lightness but gains saturation, so shade reads as a deeper
  // colour instead of a grey veil.
  float chroma=_ShadowChroma;
#if defined(GIN_SKIN) && defined(GIN_STYLE)
  chroma=lerp(chroma,_NeckSeamShadowChroma,seamW);
#endif
  float3 shadowBase=max(lerp(ginLuma(base).xxx,base,1+max(chroma,0)),0);
#if defined(GIN_SKIN) && defined(GIN_STYLE)
  litTone=lerp(lit,1,hip.y);
  result=lerp(lerp(shadowBase,base,lerp(litUsual,1,hip.y))*gtone,base*steps.rgb,stepMix)*lighting*_LitBrightness;
#else
  litTone=lit;
  result=lerp(shadowBase,base,lit)*gtone*lighting*_LitBrightness;
#endif
 }else{
  float3 tone=lerp(legacyTone,float3(1,1,1),unshaded);
#if defined(GIN_SKIN) && defined(GIN_STYLE)
  tone=lerp(tone,steps.rgb,stepMix);lit=band=lerp(band,steps.a,stepMix);litTone=lerp(lit,1,hip.y);
#endif
  result=base*tone*lighting*_Brightness;
 }
#ifdef GIN_STYLE
 float capVariance=dot(ddx(n),ddx(n))+dot(ddy(n),ddy(n));
 // Round Shade: the colour deepens as the surface turns away from the viewer, independent of the light, so
 // limbs, the bust and loose cloth read as round, thick volumes even inside a flat lit or flat shadow area.
 if(_RoundShade>.0001)result*=lerp(float3(1,1,1),_RoundShadeColor.rgb,pow(1-saturate(abs(dot(n,view))),max(_RoundShadePower,.1))*saturate(_RoundShade)*(1-saturate(unshaded))*(1-seamW)*(1-hip.z));
 // Contact Shadow: its own colour, a little lighter inside shade (skin shade is pale, so it must stay visible there).
 if(contact>.0001)result*=lerp(float3(1,1,1),_ContactShadowColor.rgb,contact*(1-hip.y)*lerp(.6,1,band));
#ifdef GIN_SKIN
 // r31: the drawn shadow of the nipple's tip takes a colour of its own on top of the shade, so it also shows
 // where the breast is in shade already.
 if(nipTip>.0001)result*=lerp(float3(1,1,1),_NipSelfShadowColor.rgb,nipTip);
#endif
#if defined(GIN_SKIN) && !defined(GIN_FORWARD_ADD)
 // r30 AO Shade: its own colour, a little lighter inside shade, like the contact shadow.
 if(_AOShade>.0001){
  // r40: the smooth vertex normal goes in (the polygon normal made every polygon a shade of its own).
  float3 seen=mul((float3x3)UNITY_MATRIX_V,facing<0?-geometric:geometric);
  float closed=ginAOShade(screenUV,viewDepth,float3(seen.xy,-seen.z))*(1-saturate(unshaded));
  result*=lerp(float3(1,1,1),_AOShadeColor.rgb,closed*saturate(_AOShade)*lerp(.7,1,band));
 }
#endif
#endif
#ifdef GIN_HITOMI
 result+=ginEyeLight(eye,base,light,view,lighting,band)+eyeHighlights.rgb*max(_EyeHighlightGlow,0);
#else
 result+=highlight*spec*_SpecularColor.rgb*lerp(float3(1,1,1),base,metal)*lighting*band;
#endif
#ifdef GIN_SKIN
 result+=(ginSkinSpecular(skin,light,view)*band+ginSkinSky(skin,view)*lerp(.4,1,band))*_SpecularColor.rgb*lighting*glossKeep;
#endif
#ifdef GIN_SKIN
 // Native detail mask, red: painted highlights.
 result+=pow(saturate(detailMask.r*1.667),3)*_SpecularColor.rgb*max(_DetailSpecular,0)*lit*lighting*glossKeep;
#endif

#ifndef GIN_SIMPLE
 if(_MatCapStrength>.0001&&metal>.0001){
  float3 vn=mul((float3x3)UNITY_MATRIX_V,n);float a=radians(_MatCapRotation);
  float2 m=float2(vn.x*cos(a)-vn.y*sin(a),vn.x*sin(a)+vn.y*cos(a))*.49+.5;
  float3 cap=studioMatCap(m,rough);
#if defined(SHADER_API_D3D11)
  if(_UseMatCapTexture>.5)cap=_MatCapTex.SampleBias(sampler_MatCapTex,m,rough*5).rgb;
#else
  if(_UseMatCapTexture>.5)cap=tex2Dbias(_MatCapTex,float4(m,0,rough*5)).rgb;
#endif
  float3 metalTone=lerp(_MetalShadowColor.rgb,float3(1,1,1),lerp(band,h,_MetalDetailedShadow));
  result=lerp(result,base*(.20+cap*_MatCapColor.rgb*1.8)*metalTone*lighting,saturate(metal*_MatCapStrength));
 }

#endif
 if(_HairSpecular>.0001){
  float3 strand=safeNormal(lerp(bitangent,tangent,_HairDirection)+n*_HairSpecularShift);
  float d=dot(strand,halfv),hair=pow(saturate(1-d*d),lerp(160,4,_HairSpecularWidth));
  result+=_SpecularColor.rgb*hair*_HairSpecular*band*lighting;
 }

 if(_CinematicLighting>.0001&&genshin<.5){
  float shadow=lerp(lerp(1,atten,saturate(_ReceiveShadows)*(1-step(.5,_UseCustomLight))),1,hip.y);
  float ambient=saturate(_Ambient),occlusion=lerp(1,ao,saturate(_AOStrength));
  float3 indirect=base*(1-saturate(metal))*_CinematicAmbientColor.rgb*ambient*occlusion;
  float3 direct=ginCinematicDirect(base,n,light,view,rough,metal,spec,lighting,shadow)*(1-ambient);
  float3 cinematic=(indirect+direct)*_Brightness;
  cinematic*=lerp(float3(1,1,1),coloredRamp(hOpen),saturate(_CinematicRampMix));
  if(_CinematicEnvironment>.0001){
   float nv=saturate(abs(dot(n,view))),r=clamp(rough,.10,.98);
   float3 f0=lerp(float3(.04,.04,.04),saturate(base),saturate(metal));
   float3 f=f0+(1-f0)*pow(1-nv,5);
   float3 environment=tex2Dbias(_ReflectionTex,float4(sphereUV(reflect(-view,n)),0,r*5)).rgb;
   cinematic+=environment*f*_CinematicEnvironment*(1-r*.65)*occlusion;
  }
  cinematic=lerp(cinematic,base,saturate(unshaded));
  result=lerp(result,cinematic,saturate(_CinematicLighting));
 }
 float fresnel=pow(1-saturate(abs(dot(n,view))),4);
 float rimEdge=1-saturate(abs(dot(n,view))),rimW=fwidth(rimEdge);
#if defined(GIN_SKIN) && defined(GIN_STYLE)
 // Rim Fold Fix. The rim, the sheen and the light through flesh take every surface seen at a grazing angle for the edge
 // of a limb. With the legs folded up, the wall of the crease between pubis and thigh is such a surface, a few cm wide
 // on the screen, and they draw a wide band on it. At the real edge of a limb whatever lies beyond the edge is far
 // behind; beyond the wall of a crease the skin goes on at about the same depth. The depth buffer tells them apart:
 // 0.6 and 1.4 cm from the point towards the side the surface turns to, how far behind is the scene (counted up to
 // Rim Fold Depth)? The edge value stays where the mean of the two is 0.6 of that depth or more and goes to nothing
 // below 0.15. Where a thigh leaves the body the answer changes from one pixel to the next, so the question is asked
 // at five places along the edge (1.2 cm to either side) and the answers are averaged: the band fades out over a
 // couple of cm instead of ending in a cut. Skin pressed against skin (thighs together, an arm on the body,
 // neighbouring fingers) loses its rim the same way.
 if(_GRimFoldFix>.0001){
  float2 foldDir=mul((float3x3)UNITY_MATRIX_V,geometric).xy;float foldLen=length(foldDir);
  float2 foldUnit=abs(float2(UNITY_MATRIX_P[0][0],UNITY_MATRIX_P[1][1]))*.5/lerp(max(viewDepth,.01),1,unity_OrthoParams.w);
  foldDir/=max(foldLen,1e-4);float2 foldOut=foldDir*foldUnit,foldAlong=float2(-foldDir.y,foldDir.x)*foldUnit;
  float foldReach=max(_GRimFoldDepth,.1)*.01,foldReal=0,foldOwn=viewDepth;
  UNITY_UNROLL for(int foldK=-2;foldK<=2;foldK++){
   float2 foldAt=screenUV+foldAlong*(.006*foldK);
   float foldHere=depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(foldAt,0,0)));
   if(foldK==0)foldOwn=foldHere;
   // A place along the edge that is no longer on this surface (the reads there start from another depth) asks from the point's own depth.
   foldHere=abs(foldHere-viewDepth)<.01+viewDepth*.01?foldHere:viewDepth;
   float foldBehind=clamp(depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(foldAt+foldOut*.006,0,0)))-foldHere,0,foldReach)
                   +clamp(depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(foldAt+foldOut*.014,0,0)))-foldHere,0,foldReach);
   foldReal+=smoothstep(.15,.6,foldBehind/(2*foldReach));
  }
  float2 foldEnd=screenUV+foldOut*.014;
  // Only where the reads mean something: on the screen, the point itself in the depth buffer, a direction to go.
  float foldValid=step(0,min(min(foldEnd.x,foldEnd.y),1-max(foldEnd.x,foldEnd.y)))*step(abs(foldOwn-viewDepth),.004+viewDepth*.01)*smoothstep(.2,.4,foldLen);
  rimEdge*=lerp(1,foldReal*.2,saturate(_GRimFoldFix)*foldValid);
 }
#endif
 if(genshin>.5){
  if(_GRimStrength>.0001)result+=ginGenshinRim(rimEdge,rimW,dot(n,light))*_GRimStrength*_GRimColor.rgb*(base+.04)*lighting*glossKeep*(1-hip.w);
#ifdef GIN_SKIN
  // Soft grazing-angle sheen (the pale bloom of fine skin texture): wide falloff, no edge,
  // dimmer inside shadow so it never reads as a light source of its own.
  if(_SheenStrength>.0001)result+=_SheenColor.rgb*pow(rimEdge,max(_SheenPower,.1))*_SheenStrength*lerp(.45,1,lit)*lighting*glossKeep*(1-hip.w);
#endif
 }else{
 if(_RimStrength>.0001)result+=_RimColor.rgb*pow(1-saturate(abs(dot(n,view))),max(.1,_RimPower))*_RimStrength*(1-hip.w);
 if(_DepthRimStrength>.0001){
  float eyeDepth=-mul(UNITY_MATRIX_V,float4(i.world,1)).z;
  float2 suv=i.screen.xy/i.screen.w,off=mul((float3x3)UNITY_MATRIX_V,n).xy/max(float2(1,1),_ScreenParams.xy)*_DepthRimWidth;
  float outside=depthEye(SAMPLE_DEPTH_TEXTURE(_CameraDepthTexture,suv+off));
  float rim=smoothstep(_DepthRimThreshold,_DepthRimThreshold*2,outside-eyeDepth);
  result+=_RimColor.rgb*rim*_DepthRimStrength*saturate(dot(n,light)*.5+.5);
 }
 }
#ifdef GIN_STYLE
 // r28: MatCap layer (r30: the second layer was removed). The picture is looked up by the normal as the camera sees it; with perspective correction
 // the camera axis is replaced by the line of sight, so the picture does not slide towards the screen edges.
 if(_MatCap1Strength>.0001||areaCap>.0001){
  float3 capFwd=safeNormal(lerp(UNITY_MATRIX_V[2].xyz,view,saturate(_MatCapPerspective)));
  float3 capRight=cross(lerp(UNITY_MATRIX_V[1].xyz,float3(0,1,0),saturate(_MatCapWorldUp)),capFwd);
  capRight=dot(capRight,capRight)>1e-4?normalize(capRight):UNITY_MATRIX_V[0].xyz;
  float3 capUp=cross(capFwd,capRight),nFlat=facing<0?-geometric:geometric;
  float4 capMask=_MatCapMask.SampleGrad(GIN_CAP_SAMPLER,uv,ux,uy);
  if(_MatCap1Strength>.0001){
   float2 p=ginCapPoint(capRight,capUp,safeNormal(lerp(nFlat,n,saturate(_MatCap1Normal))),_MatCap1Rotation,_MatCap1Zoom);float3 c;
   if(_MatCap1Preset>.5)c=ginCapPreset(_MatCap1Preset,p,_MatCap1Blur);
   else c=_MatCap1Tex.SampleLevel(GIN_CAP_SAMPLER,clamp(p*.49+.5,.004,.996),ginCapLod(_MatCap1Blur,capVariance,_MatCap1Zoom,_MatCap1Tex_TexelSize.z)).rgb;
   c*=_MatCap1Color.rgb*lerp(float3(1,1,1),base,saturate(_MatCap1Albedo));
   result=ginCapBlend(result,c,lighting,_MatCap1Blend,_MatCap1Strength*capMask.r*GIN_CAP_AREA(_MatCap1Area)*lerp(1,band,saturate(_MatCap1Shadow))*glossKeep);
  }
#ifdef GIN_SKIN
  // r33: the Manko layer's own MatCap, inside its rectangle and mask only.
  if(areaCap>.0001){
   float2 p=ginCapPoint(capRight,capUp,safeNormal(lerp(nFlat,n,saturate(_MankoMatCapNormal))),0,1);float3 c;
   if(_MankoMatCapPreset>.5)c=ginCapPreset(_MankoMatCapPreset,p,_MankoMatCapBlur);
   else c=_MankoMatCapTex.SampleLevel(GIN_CAP_SAMPLER,clamp(p*.49+.5,.004,.996),ginCapLod(_MankoMatCapBlur,capVariance,1,_MankoMatCapTex_TexelSize.z)).rgb;
   result=ginCapBlend(result,c*_MankoMatCapColor.rgb,lighting,_MankoMatCapBlend,areaCap*glossKeep);
  }
#endif
 }
#ifdef GIN_SKIN
 // Light through flesh: seen against the light, the edge of a limb is the short way through it. Thin flesh lets
 // a wide band glow, thick flesh only the very edge. The skin colour is pulled towards the glow colour instead of
 // having light added: lit toon skin is close to white already, and added light would only bleach it.
 if(_FleshGlow>.0001){
  float through=saturate(dot(view,-light)*.5+.5);
  float glow=saturate(pow(rimEdge,lerp(1.2,7,saturate(_FleshThickness)))*(.3+.7*through*through)*_FleshGlow)*glossKeep*(1-hip.x);
  result=lerp(result,base*_FleshGlowColor.rgb*1.6*lighting,glow);
 }
#else
 // Fabric fuzz: the fibres of a thick cloth (wool, velvet, towelling) catch light at grazing angles.
 if(_FuzzStrength>.0001)result+=_FuzzColor.rgb*lerp(base,float3(1,1,1),.35)*pow(rimEdge,max(_FuzzPower,.1))*_FuzzStrength*lerp(.45,1,band)*lighting;
#endif
#endif
#if (defined(GIN_ALPHA) && !defined(GIN_SIMPLE)) || defined(GIN_WATER)
 float3 reflected=tex2D(_ReflectionTex,sphereUV(reflect(-view,n))).rgb;
#ifdef GIN_WATER
 result=lerp(result,reflected,saturate((.04+fresnel*_WaterFresnel)*_WaterReflection));
 if(_FoamWidth>.0001&&_FoamStrength>.0001)result+=_FoamColor.rgb*(1-smoothstep(0,_FoamWidth,waterDelta))*_FoamStrength;
#else
 result=lerp(result,reflected,saturate(fresnel*.4*spec));
#endif
#endif
#ifdef GIN_SKIN
 // Skin overlays with Keep Color: the painted colour, darkened only by the shadow tint.
 result=result*(1-overlayMask)+overlayFlat*lerp(_ShadowTint.rgb,float3(1,1,1),litTone)*lighting;
#endif
#if defined(GIN_SKIN) && defined(GIN_STYLE)
 if(_MankoGuide>.5)result=ginAreaGuide(result,area,areaPx);
#endif
 result=lerp(result,base,_Unlit);
 // Re-encode for the selected Studio filter; emission stays additive after it.
 if(genshin>.5)result=ginEncodeOutput(result);
 if(_EmissionStrength>.0001){float4 e=tex2D(_EmissionMap,uv);float3 emission=_EmissionChannel<-.5?e.rgb:ginChannel(e,_EmissionChannel).xxx;
  result+=emission*_EmissionColor.rgb*lerp(1,t.a,_EmissionFromAlpha)*_EmissionStrength*max(0,1+_Pulse*sin(time*_PulseSpeed));}
 result+=edge*_DissolveEdgeColor.rgb*_DissolveEdgeStrength;
#ifdef GIN_EYE_OVERLAY
 float sceneDepth=depthEye(SAMPLE_DEPTH_TEXTURE_PROJ(_CameraDepthTexture,UNITY_PROJ_COORD(i.screen)));
 float eyeDepth=-mul(UNITY_MATRIX_V,float4(i.world,1)).z;clip(_EyeThroughDepthMax-max(0,eyeDepth-sceneDepth));
 float chroma=max(t.r,max(t.g,t.b))-min(t.r,min(t.g,t.b)),luma=dot(t.rgb,float3(.2126,.7152,.0722));
 opacity*=_EyeThroughStrength*lerp(1,saturate(chroma*3+(1-luma)*.8),_IrisMaskFromColor);
#endif
#if defined(GIN_ALPHA) && !defined(GIN_WATER)
 // Sheer fabric (tights, veils): the view ray crosses more threads at grazing angles, so the
 // cloth turns opaque towards the silhouette and lets the skin show where it faces the camera.
 if(_SheerStrength>.0001)opacity+=(1-opacity)*pow(1-saturate(abs(dot(n,view))),max(_SheerPower,.1))*saturate(_SheerStrength)*step(.00001,opacity);
#endif
 clip(opacity-.00001);return fixed4(result,opacity);
}
