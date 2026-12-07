// GIN style layer, r28 (GIN original HLSL): the MatCap layer (r30: one layer, the second was removed), round shade, contact shadow, cloth and flesh thickness looks.
// Direct3D 11 only (GINToonCore defines GIN_STYLE there). Every strength is 0 by default, and each feature sits
// behind a real branch, so a material that does not use it pays for a comparison only.
#ifndef GIN_STYLE_INCLUDED
#define GIN_STYLE_INCLUDED
// The new textures borrow an existing sampler: the skin profile already uses all 16 of Direct3D 11.
// The sampler's owner must be a texture the profile really reads, or its state is never bound.
#ifdef GIN_SKIN
#define GIN_CAP_SAMPLER sampler_SkinOverlay1
UNITY_DECLARE_TEX2D_NOSAMPLER(_MatCap1Tex);
#elif defined(GIN_SIMPLE)
#define GIN_CAP_SAMPLER sampler_MatCap1Tex
UNITY_DECLARE_TEX2D(_MatCap1Tex);
#else
#define GIN_CAP_SAMPLER sampler_MatCapTex
UNITY_DECLARE_TEX2D_NOSAMPLER(_MatCap1Tex);
#endif
UNITY_DECLARE_TEX2D_NOSAMPLER(_MatCapMask);
#ifdef GIN_SKIN
#define GIN_CAP_AREA(a) 1
#else
#define GIN_CAP_AREA(a) ginCapArea(a,areas)
#endif
float4 _MatCap1Tex_TexelSize,_MatCap1Color;
float _MatCapPerspective,_MatCapWorldUp;
float _MatCap1Preset,_MatCap1Strength,_MatCap1Blend,_MatCap1Blur,_MatCap1Zoom,_MatCap1Rotation,_MatCap1Normal,_MatCap1Shadow,_MatCap1Albedo,_MatCap1Area;
float _RoundShade,_RoundShadePower,_ContactShadow,_ContactShadowWidth,_LightFlatten,_BackFaceShade,_FuzzStrength,_FuzzPower;
float4 _RoundShadeColor,_BackFaceColor,_FuzzColor,_ContactShadowColor;
#ifdef GIN_SKIN
float _FleshGlow,_FleshThickness;float4 _FleshGlowColor;
#endif
#ifdef GIN_SKIN
// r33 Manko layer: a picture and a MatCap of their own on one rectangle of the body UV. The body texture gives the
// genitals (or any other small part) a few thousand pixels; the rectangle gets a whole texture.
//  X, Y, Width, Height  the rectangle on the first UV (the UV of the body texture). The picture's lower left corner
//                       lies at X - Width/2, Y - Height/2. The defaults frame the genitals of the game's body and
//                       of every body built on its UV layout.
//  Fade      share of the way from the middle to the edge over which the layer fades out (rounded corners)
//  Strength  opacity of the picture; its alpha says where it covers
//  Blend     0 the picture replaces the skin; 1 the picture only tones the skin: skin * picture / Skin Color.
//            Skin Color is the colour the picture uses for untouched skin (white for a picture drawn on white), so
//            the same picture fits a pale and a tanned body.
//  Hue, Saturation, Brightness, Color   adjust the picture before it is blended
//  Mask      red channel: where the Manko MatCap shows (white without a picture: the whole rectangle)
//  Warp      the vertex table of the body: unwrap mode (see GINToonCore.cginc). X, Y, Width and Height are not used then.
// The picture is part of the skin's base colour: it is lit, shaded and filter-compensated like skin.
UNITY_DECLARE_TEX2D_NOSAMPLER(_MankoTex);UNITY_DECLARE_TEX2D_NOSAMPLER(_MankoMask);UNITY_DECLARE_TEX2D_NOSAMPLER(_MankoMatCapTex);
float4 _MankoColor,_MankoSkinColor,_MankoMatCapColor,_MankoMatCapTex_TexelSize;
float _MankoStrength,_MankoX,_MankoY,_MankoWidth,_MankoHeight,_MankoFade,_MankoBlend,_MankoHue,_MankoSaturation,_MankoBrightness,_MankoGuide;
float _MankoMatCapStrength,_MankoMatCapPreset,_MankoMatCapBlend,_MankoMatCapBlur,_MankoMatCapNormal;
// at: 0..1 inside the picture. dx, dy: its screen derivatives. fade: 1 in the middle, 0 at and beyond the edge.
// cover: where the picture was drawn. cap: where the Manko MatCap shows. edge: unwrap mode only, 0 at the border of
// the patch .. 1 well inside; -1 otherwise.
struct GinArea{float2 at;float2 dx;float2 dy;float fade;float cover;float cap;float edge;};
// wa, wb: what the vertex function read from the vertex table (ginWarpVertex), interpolated. wa = coordinate A, B;
// wb = selector, distance from the border of the patch. The selector is above 0 on the triangles of a pocket.
GinArea ginAreaSetup(float2 uv,float4 wa,float2 wb){
 GinArea a;a.cover=0;a.cap=0;a.edge=-1;
 float4 wx=ddx(wa),wy=ddy(wa);float2 ux=ddx(uv),uy=ddy(uv);
 if(_MankoWarp_TexelSize.z>16){
  bool pocket=wb.x>0;
  a.at=pocket?wa.zw:wa.xy;a.dx=pocket?wx.zw:wx.xy;a.dy=pocket?wy.zw:wy.xy;
  a.edge=saturate(wb.y);a.fade=smoothstep(0,max(saturate(_MankoFade),.004),a.edge)*step(.0005,a.edge);
 }else{
  float2 size=max(float2(_MankoWidth,_MankoHeight),1e-4);
  a.at=(uv-float2(_MankoX,_MankoY))/size+.5;a.dx=ux/size;a.dy=uy/size;
  float2 d=abs(a.at-.5)*2;float f=max(saturate(_MankoFade),.004);
  a.fade=(1-smoothstep(0,1,length(saturate((d-(1-f))/f))))*step(max(d.x,d.y),1);
 }
 return a;
}
float3 ginAreaTone(float3 c){
 float s,co;sincos(_MankoHue*6.2831853,s,co);float3 k=float3(.57735,.57735,.57735);
 c=c*co+cross(k,c)*s+k*dot(k,c)*(1-co);
 return max(lerp(dot(c,float3(.2126,.7152,.0722)).xxx,c,_MankoSaturation)*_MankoBrightness,0)*_MankoColor.rgb;
}
float3 ginAreaColor(float3 base,inout GinArea a){
 if(a.fade<=0)return base;
 float2 gx=a.dx,gy=a.dy;
 a.cap=_MankoMask.SampleGrad(GIN_CAP_SAMPLER,a.at,gx,gy).r*a.fade;
 if(_MankoStrength<=.0001)return base;
 float4 p=_MankoTex.SampleGrad(GIN_CAP_SAMPLER,a.at,gx,gy);
 // Tone: the picture divided by its own skin colour is what the picture does to skin. The colour controls act on
 // that, so the picture's plain skin stays the body's own skin at any hue or saturation.
 float blend=saturate(_MankoBlend);float3 c=ginAreaTone(lerp(p.rgb,p.rgb/max(_MankoSkinColor.rgb,.02),blend));
 a.cover=saturate(p.a*_MankoColor.a*_MankoStrength)*a.fade;
 return lerp(base,lerp(c,base*c,blend),a.cover);
}
// Guide: the rectangle in red, the part at full strength in light blue, the middle line dotted.
// px: fwidth of at, taken outside any branch.
float3 ginAreaGuide(float3 result,GinArea a,float2 px){
 if(a.edge>=0){
  // unwrap mode: a grid of 16 x 16 squares of the picture, the border of the patch in red; nothing outside the patch
  if(a.edge<=.0005)return result;
  px=clamp(px,1e-6,.03);float2 g=abs(frac(a.at*16+.5)-.5)/(px*16);float grid=1-saturate(min(g.x,g.y)/1.2);
  result=lerp(result,float3(.2,.75,1),max(.12,grid*.85));
  return lerp(result,float3(1,0,0),1-smoothstep(.02,.06,a.edge));
 }
 px=max(px*2,1e-6);float2 d=abs(a.at-.5)*2;float f=1-saturate(_MankoFade),inside=step(max(d.x,d.y),1);
 float frame=max((1-saturate(abs(d.x-1)/(px.x*2.5)))*step(d.y,1+px.y*2.5),(1-saturate(abs(d.y-1)/(px.y*2.5)))*step(d.x,1+px.x*2.5));
 float full=max((1-saturate(abs(d.x-f)/(px.x*1.5)))*step(d.y,f),(1-saturate(abs(d.y-f)/(px.y*1.5)))*step(d.x,f));
 float middle=(1-saturate(abs(a.at.x-.5)*2/(px.x*1.2)))*inside*step(.5,frac(a.at.y*20));
 result=lerp(result,float3(.2,.75,1),max(inside*.12,max(full,middle)*.85));
 return lerp(result,float3(1,0,0),frame);
}
#endif
#ifdef GIN_TESS
// r30 Tess profiles: the relief of the displacement map, for the lighting. The tessellation stage moves the surface
// along its normal but cannot turn the normal; here the slope of the height map does, measured over one texel of
// the mip level in use. Returns the tilt along the tangent and the bitangent.
// dx,dy: screen derivatives of the world position. ux,uy: of the texture coordinate.
// The skin profile has no sampler to spare and borrows one that every lit pass binds; the others use the map's own.
#ifdef GIN_SKIN
#define GIN_DISPLACE_SAMPLER sampler_SkinOverlay1
#else
#define GIN_DISPLACE_SAMPLER sampler_DisplaceMap
#endif
float2 ginDisplaceTilt(float2 uv,float3 dx,float3 dy,float2 ux,float2 uy){
 float det=ux.x*uy.y-ux.y*uy.x;
 float2 scale=_DisplaceMap_ST.xy,gx=ux*scale,gy=uy*scale,at=uv*scale+_DisplaceMap_ST.zw;
 float2 d=max(_DisplaceMap_TexelSize.xy,max(length(gx),length(gy)));
 float h=_DisplaceMap.SampleGrad(GIN_DISPLACE_SAMPLER,at,gx,gy).r;
 float hu=_DisplaceMap.SampleGrad(GIN_DISPLACE_SAMPLER,at+float2(d.x,0),gx,gy).r,hv=_DisplaceMap.SampleGrad(GIN_DISPLACE_SAMPLER,at+float2(0,d.y),gx,gy).r;
 // World length of one unit of the map's u and v.
 float2 metres=float2(length(dx*uy.y-dy*ux.y),length(dy*ux.x-dx*uy.x))/max(abs(det*scale),1e-12);
 float2 slope=float2(hu-h,hv-h)*(_DisplaceStrength*.001)/max(d*metres,1e-7);
 return abs(det)<1e-14?float2(0,0):clamp(slope,-4,4)*_DisplaceNormal;
}
#endif
// Built-in MatCap pictures. p: the normal seen from the camera, -1..1 (x right, y up). blur 0..1 widens every shape.
// 1 Studio softbox  2 Soft top light  3 Rim  4 Anime gloss  5 Vinyl  6 Satin band  7 Hair ring  8 Volume (for Multiply)  9 Chrome
float3 ginCapPreset(float preset,float2 p,float blur){
 float k=floor(preset+.5),b=saturate(blur),r2=dot(p,p),z=sqrt(saturate(1-r2));float3 c=0;
 // The softbox picture without its ambient floor, so that it can be added on top of a lit surface.
 if(k<1.5)c=saturate(studioMatCap(p*.5+.5,b)-float3(.36,.37,.44))*1.55;
 else if(k<2.5){float2 d=p-float2(-.1,.5);c=exp(-dot(d,d)/(.10+b*.6));}
 else if(k<3.5)c=pow(1-z,lerp(5,1.5,b))*lerp(.35,1,saturate(p.y*.6+.6));
 else if(k<4.5){
  // A hard-edged oval window and a small second dot: the drawn highlight of cel animation.
  float2 q=p-float2(-.36,.42);q=float2(q.x*.906+q.y*.423,-q.x*.423+q.y*.906);
  float aa=.04+b*.6,m=1-smoothstep(1-aa,1+aa,length(q/float2(.30,.15)));
  float m2=1-smoothstep(1-aa*2,1+aa*2,length((p-float2(.02,.13))/float2(.075,.05)));
  c=saturate(m+m2*.8);
 }
 else if(k<5.5){
  // Two strip lights and a thin edge line: vinyl, latex, wet leather.
  float s1=exp(-pow((p.x+.5)/(.09+b*.3),2))*smoothstep(-.7,-.2,p.y)*(1-smoothstep(.55,.85,p.y));
  float s2=exp(-pow((p.x-.58)/(.05+b*.2),2))*.6*smoothstep(-.5,0,p.y)*(1-smoothstep(.4,.8,p.y));
  c=saturate(s1+s2+pow(1-z,6)*.5);
 }
 else if(k<6.5){float y=p.y-.30+.18*p.x*p.x;c=exp(-pow(y/(.16+b*.5),2))*(1-.5*r2);}
 else if(k<7.5){float y=p.y-.32+.10*p.x*p.x;c=exp(-pow(y/(.035+b*.25),2))*(1-smoothstep(.55,.95,abs(p.x)));}
 else if(k<8.5)c=lerp(saturate(dot(float3(p,z),float3(-.204,.765,.611))*.6+.5),1,b*.8);
 else{
  float t=smoothstep(-.02-b*.4,.02+b*.4,p.y);
  float3 sky=lerp(float3(.85,.92,1),float3(.25,.42,.8),saturate(p.y)),ground=lerp(float3(.30,.26,.22),float3(.06,.05,.05),saturate(-p.y*1.4));
  float2 sun=p-float2(-.3,.55);
  c=lerp(ground,sky,t)+exp(-pow(p.y/(.05+b*.3),2))*.5+exp(-dot(sun,sun)/(.01+b*.2))*.8;
 }
 return c;
}
float2 ginCapPoint(float3 right,float3 up,float3 n,float rotation,float zoom){
 float2 p=float2(dot(n,right),dot(n,up));float a=radians(rotation),s=sin(a),c=cos(a);
 return float2(p.x*c-p.y*s,p.x*s+p.y*c)/max(zoom,.05);
}
// 0 Add  1 Multiply  2 Screen  3 Mix. Light colour tints everything except Multiply.
float3 ginCapBlend(float3 r,float3 c,float3 lighting,float mode,float w){
 float3 lit=c*lighting;
 return mode<.5?r+lit*w:mode<1.5?r*lerp(float3(1,1,1),c,saturate(w)):mode<2.5?r+lit*w*(1-saturate(r)):lerp(r,lit,saturate(w));
}
// 0 everywhere, 1-3 the red, green or blue area of the game's colour mask, 4 the area outside the mask.
float ginCapArea(float area,float3 areas){
 float k=floor(area+.5);
 return k<.5?1:k<1.5?areas.r:k<2.5?areas.g:k<3.5?areas.b:1-saturate(max(areas.r,max(areas.g,areas.b)));
}
// lod of a MatCap picture: by blur, and never finer than the screen can resolve (variance = how fast the normal
// turns per pixel, measured outside any branch).
float ginCapLod(float blur,float variance,float zoom,float width){
 return max(saturate(blur)*7,.5*log2(max(variance,1e-12))+log2(.49*max(width,1)/max(zoom,.05)));
}
#if defined(SHADOWS_SCREEN) && !defined(UNITY_NO_SCREENSPACE_SHADOWS) && defined(DIRECTIONAL) && !defined(GIN_FORWARD_ADD)
// Contact shadow: a short walk through the depth buffer towards the light. Whatever lies a little in front of
// this surface on that walk (hair over the forehead, a collar, a hem, a strap) shades it, at any zoom and
// without depending on the shadow map's resolution. Width is how far the shadow reaches in centimetres,
// which reads as how thick the thing above the surface is.
// lightXY: the light direction in view space. depthPerUV: slope of this surface, so it does not shade itself.
// An occluder is a jump in depth from one step of the walk to the next: another object (or another part of the
// body) coming in front. The surface the walk started on never jumps, however it folds or rises (nose, eye socket,
// low-polygon cloth), so it does not stain itself. A step is never shorter than a pixel, or a steep slope seen
// from far away would look like a jump.
float ginContactShadow(float2 uv,float eyeDepth,float2 depthPerUV,float2 lightXY){
 float2 perMetre=abs(float2(UNITY_MATRIX_P[0][0],UNITY_MATRIX_P[1][1]))*.5/lerp(max(eyeDepth,.01),1,unity_OrthoParams.w);
 float width=max(_ContactShadowWidth,0)*.01;
 float2 reach=lightXY*perMetre*width;
 float pixel=lerp(max(eyeDepth,.01),1,unity_OrthoParams.w)*2/(abs(UNITY_MATRIX_P[1][1])*max(_ScreenParams.y,1));
 float jump=max(length(lightXY)*width*.0625,pixel)*2.5+.0008+eyeDepth*.0005,range=width*3+.03,occlusion=0,previous=0;
 UNITY_UNROLL for(int k=1;k<=16;k++){
  float2 offset=reach*(k*.0625);
  float gap=eyeDepth+dot(offset,depthPerUV)-depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(uv+offset,0,0)));
  occlusion=max(occlusion,smoothstep(jump,jump*1.5,min(gap-previous,gap))*(1-smoothstep(range*.6,range,gap)));
  previous=gap;
 }
 return occlusion*saturate(_ContactShadow);
}
#endif
#endif
