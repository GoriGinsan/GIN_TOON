// GIN skin veins and nip options, r29 (GIN original HLSL). Direct3D 11 only: included where GIN_STYLE and GIN_SKIN are set.
// The new textures have no sampler of their own (the skin profile uses all 16 of Direct3D 11) and are read through
// the sampler of SkinOverlay1.
#ifndef GIN_SKIN_VEINS_INCLUDED
#define GIN_SKIN_VEINS_INCLUDED
UNITY_DECLARE_TEX2D_NOSAMPLER(_VeinMap);UNITY_DECLARE_TEX2D_NOSAMPLER(_VeinMask);UNITY_DECLARE_TEX2D_NOSAMPLER(_NipNormalMap);
float4 _VeinMap_TexelSize,_VeinColor,_VeinCapillaryColor,_BreastBlueColor,_NipNormalMap_ST;
float _VeinAmount,_VeinCount,_VeinUneven,_VeinWidth,_VeinSoftness,_VeinBreakup,_VeinRelief,_VeinCapillary,_VeinCapillaryWidth;
float _VeinBreast,_VeinTorso,_VeinArm,_VeinHand,_VeinLeg,_VeinFoot,_BreastBlue,_BreastBlueSpread,_BreastBlueSize,_BreastBlueHeight;
float _NipNormalFade,_NipSelfShadow,_NipSelfShadowSize,_NipSelfShadowLength,_NipSelfShadowSoftness,_NipNormalStrength,_NipNormalShading;
float4 _NormalMapDetail_TexelSize,_NipSelfShadowColor;float _DetailNormalTiling;
// r34 (2.5.0): the body's detail normal map fades out towards the head, so the seam between the body and the face does
// not show as a line where the fine relief of the body stops (user request, 2026-12-11).
float _NeckDetailFade,_NeckDetailFadeLength;
// r35 (2.6.0): vein strength above the areola and on the sides / below it (user request, 2026-12-11).
float _VeinBreastUp,_VeinBreastDown;
// Distance in cm (standard body) from the head seam, i.e. the open edge at the top of the body mesh's neck. On the body
// UV that edge is the line V .9959 from U .1198 to .1935 (front of the neck) and from .4084 to .4863 (back); the stock
// body and all 36 uncensors found in the game have it at exactly this place. One UV unit counts as 108 cm (stock body:
// within 0.5 cm rms of the true distance up to 5 cm from the seam). The front would fit 92 and the back 118, but one
// common scale keeps the fade continuous across the UV cut at the sides of the neck (step at most .03 at 5 cm).
// Nothing else of the body lies near that line in UV: within 10 cm of it there is only neck, nape and upper chest.
// Beyond 8 cm the fade would reach the shoulders, where the arm's UV island begins and the fade would step: the
// length is limited to 8 cm.
float ginNeckSeamDistance(float2 uv){
 float dv=max(.9959-uv.y,0);
 float front=max(max(.1198-uv.x,uv.x-.1935),0),back=max(max(.4084-uv.x,uv.x-.4863),0);
 return sqrt(min(front*front,back*back)+dv*dv)*108;
}
// Share of the detail normal map that is kept: 1 - Neck Detail Fade at the seam, rising smoothly to 1 at
// Neck Detail Fade Length cm below it. Neck Detail Fade 0 (the default) leaves everything as before.
float ginNeckDetailKeep(float2 uv){
 if(_NeckDetailFade<=0)return 1;
 float t=saturate(ginNeckSeamDistance(uv)/clamp(_NeckDetailFadeLength,.1,8));
 return 1-saturate(_NeckDetailFade)*(1-t*t*(3-2*t));
}
// r35 (2.6.0) Neck Seam: face and body become the same at the head seam, so its line does not show (user request,
// 2026-12-11). On the stock head and body the two meshes' own normals agree along the seam (0.2 degrees on average,
// 1.4 at most), so what shows is the difference between the two materials: their normal maps, gloss, edge shade and
// colour. Within Neck Seam Length of the seam, on each side, the normal maps, the relief of the veins and the Detail Mask
// fade out, the edge shade (Round Shade) and Light Height Flatten fade out, the gloss (highlight, sky, rim, sheen, MatCap)
// goes to Neck Seam Gloss and the colour to Neck Seam Color; at the seam itself (strength 1) both sides are lit alike and
// take the same colour.
// Body material: the seam is found on the body UV as for Neck Detail Fade (every body has it at the same place).
// Face material: the seam is the bottom edge of the face texture, the line V .015 across its whole width, on the stock
// head and on the head mods that keep its UV (122 of 290 face meshes in the production mods). Its distance in cm on the
// stock head is (v - .015) * (25.75 + 1.56 cos(2 pi (u - .5)) + 5.93 cos(4 pi (u - .5))): within 0.31 cm rms up to
// 5 cm from the seam (front of the neck about 33 cm per UV unit, sides 18, back 24); beyond 5 cm the face UV no
// longer follows the distance, so the length is limited to 5 cm. A head with a UV of its own has its neck elsewhere:
// leave Neck Seam Face at 0 there. Neck Seam Body and Neck Seam Face are separate so each material uses its own seam.
// Shadow Saturation (ShadowChroma) goes to Neck Seam Shadow Chroma at the seam: on the test card the face had 0.25 and the
// body 1, and that alone made a step of 7-9 / 255 in green across the seam under the chin, also with the same seam colour
// on both sides (verification/seam4). Its default is the shader's own default for Shadow Saturation, the same on both
// materials, so both sides take the same value unless it is changed on one only. The other shading values that differed
// on the card (SSS Width, Ramp Strength, Contact Shadow Width) made no step there and are left to the materials.
float _NeckSeamBody,_NeckSeamFace,_NeckSeamLength,_NeckSeamGloss,_NeckSeamShadowChroma;float4 _NeckSeamColor;
float ginFaceSeamDistance(float2 uv){
 float c=6.2831853*(uv.x-.5);
 return max(uv.y-.015,0)*(25.75+1.56*cos(c)+5.93*cos(2*c));
}
// Guard: each formula acts only on the mesh it was made for, should a value land on the other material (copied face
// settings on the body would otherwise change the feet, which lie on the face's seam band of the UV). The two meshes are
// told apart by their size on the UV: the world length of one UV unit, along the shorter of the two UV directions.
// - Face formula: on the stock head it acts where that length is at most 45 cm within 1.5 cm of the seam and at most 67
//   cm further out. On the stock body it would land on the soles and under the toes (the lowest 3.5 cm of the foot), at
//   65 cm and more; the toes have as much texture per cm as the face (14 triangles under 86 cm, all within 1 cm of the
//   face formula's seam). So the limit is 52 cm (fading out by 64) within 1.5 cm of the seam and rises to 70 (fading out
//   by 82) at 2.5 cm. With 70-85 everywhere, two toe triangles took the colour in the test game (verification/seam2).
// - Body formula: acts on the body where the length is at least 74 cm; on the face it would act at most at 35 cm.
// Taken from the screen derivatives of the world position and the UV (exact inside a triangle). The lengths are those of
// the standard body at scale 1; a body made smaller than about 0.95 could let a faint tint through on the two toe
// triangles, and only when Neck Seam Face is set on the body material, where it does not belong.
float ginUVSizeCm(float3 wdx,float3 wdy,float2 tdx,float2 tdy){
 float det=abs(tdx.x*tdy.y-tdx.y*tdy.x);
 float lu=length(wdx*tdy.y-wdy*tdx.y),lv=length(wdy*tdx.x-wdx*tdy.x);
 return min(lu,lv)/max(det,1e-14)*100;
}
// Weight of the seam blend: the strength at the seam, falling smoothly to 0 at Neck Seam Length. No branch: the screen
// derivatives are taken on every pixel.
float ginNeckSeamWeight(float2 uv,float3 wdx,float3 wdy){
 float size=ginUVSizeCm(wdx,wdy,ddx(uv),ddy(uv));
 float len=clamp(_NeckSeamLength,.1,5);
 float db=ginNeckSeamDistance(uv),df=ginFaceSeamDistance(uv),tb=saturate(db/len),tf=saturate(df/len);
 float body=saturate(_NeckSeamBody)*(1-tb*tb*(3-2*tb))*smoothstep(40,60,size);
 float limit=lerp(52,70,saturate(df-1.5));
 float face=saturate(_NeckSeamFace)*(1-tf*tf*(3-2*tf))*(1-smoothstep(limit,limit+12,size));
 return max(body,face);
}
// The vein map stores, per channel, the distance to the edge of the nearest vein: e = 4.5 - 6 * value [mm], negative
// inside a vein. Red: main veins. Green: + branches. Blue: + twigs. Alpha: capillaries. Black = no vein anywhere.
// The map is an ordinary picture file for MaterialEditor, so its colour channels arrive gamma-decoded; alpha does not.
#define GIN_VEIN_FAR 4.5
#define GIN_VEIN_RANGE 6.0
// Millimetres per UV unit of the body texture (median of the game's body mesh, 1.66 to 1.72 m).
#define GIN_VEIN_MM_PER_UV 1700.0
float4 ginVeinDistance(float2 uv,float2 dx,float2 dy){
 float4 s=_VeinMap.SampleGrad(GIN_CAP_SAMPLER,uv,dx,dy);s.rgb=LinearToGammaSpace(s.rgb);
 return GIN_VEIN_FAR-GIN_VEIN_RANGE*s;
}
// k 0..3: from 0 to 1 the main veins grow in, from 1 to 2 the branches, from 2 to 3 the twigs. Each level contains
// the one before it, so the distance only ever shrinks and the veins lengthen and thicken without popping.
float ginVeinLevel(float4 e,float k){
 return k<1?e.r+(1-k)*1.6:k<2?lerp(e.r,e.g,k-1):lerp(e.g,e.b,k-2);
}
// Parts of the body on the body UV (x 0-0.59: front and back of trunk and legs, x 0.6-1: the two arm strips).
// breast: the red vertex colour of the game's body mesh (the area the nipple layer is mapped on).
float ginVeinRegion(float2 uv,float breast,float2 uv1){
 float arm=smoothstep(.586,.598,uv.x);
 float hand=uv.y>.733?smoothstep(.865,.89,uv.x):1-smoothstep(.672,.697,uv.x);
 float leg=1-smoothstep(.565,.60,uv.y),foot=1-smoothstep(.10,.125,uv.y);
 float w=lerp(lerp(lerp(_VeinTorso,_VeinLeg,leg),_VeinFoot,foot),lerp(_VeinArm,_VeinHand,hand),arm);
 // r35: on the breast, Vein Breast Up applies above the areola (within about 60 degrees of straight up from the nipple)
 // and Vein Breast Down on the sides and below it, with a soft change between them. The nipple-layer UV runs
 // upwards with the body (+v = up on both breasts); right at the nipple the two are mixed half and half.
 float2 p=uv1-.5;float r=length(p);
 float up=lerp(.5,smoothstep(.1,.55,p.y/max(r,1e-4)),smoothstep(.01,.08,r));
 return max(lerp(w,_VeinBreast*lerp(_VeinBreastDown,_VeinBreastUp,up),saturate(breast)),0);
}
// tint: what the skin colour is multiplied by. relief: tilt of the surface in the directions of +u and +v.
struct GinVein {float3 tint;float2 relief;};
// dx, dy: screen derivatives of uv, taken outside any branch. uv1: the nipple-layer UV (centre .5,.5 on the nipple).
GinVein ginVeins(float2 uv,float2 dx,float2 dy,float2 uv1,float breast){
 GinVein o;o.tint=1;o.relief=0;
 if(_VeinAmount+_VeinCapillary+_BreastBlue>.0001){
  float4 e=ginVeinDistance(uv,dx,dy);
  float4 mask=_VeinMask.SampleGrad(GIN_CAP_SAMPLER,uv,dx,dy);
  float region=ginVeinRegion(uv,breast,uv1);
  // One pixel in millimetres: an edge is never sharper than the screen or the map (0.85 mm per texel) can show.
  float px=max(length(dx),length(dy))*GIN_VEIN_MM_PER_UV;
  float soft=max(max(_VeinSoftness,.35),px*.75);
  // Patches about 3 cm across: where more or fewer veins show, and where a vein dives out of sight.
  float patch=ginPatch(uv*57+float2(3.1,7.7))*.65+ginPatch(uv*131+float2(11.3,2.9))*.35;
  float deep=ginPatch(uv*83+float2(41.7,13.3));
  float k=clamp(saturate(_VeinCount)*3+(patch-.5)*2*saturate(_VeinUneven),0,3);
  float d=ginVeinLevel(e,k)-_VeinWidth;
  float cover=1-smoothstep(-soft,soft,d);
  float show=lerp(1,smoothstep(.2,.7,deep),saturate(_VeinBreakup));
  float a=saturate(cover*show*_VeinAmount*region*mask.r*_VeinColor.a);
  o.tint=lerp(float3(1,1,1),_VeinColor.rgb,a);
  if(_VeinCapillary>.0001){
   // A thread is thinner than a texel of the map (0.85 mm), where the stored distance cannot reach its lowest value:
   // the threshold sits 0.4 mm out, so the thread stays one unbroken line about a millimetre wide.
   float cs=max(.3,px*.75);
   float c=1-smoothstep(-cs,cs,e.a-.4-_VeinCapillaryWidth);
   // Thread veins sit in patches of their own, not evenly over the whole body.
   o.tint*=lerp(float3(1,1,1),_VeinCapillaryColor.rgb,saturate(c*_VeinCapillary*region*mask.g*_VeinCapillaryColor.a*lerp(1,smoothstep(.15,.6,patch),saturate(_VeinUneven))));
  }
  if(_VeinRelief>.0001){
   // A swollen vein: the slope of a rounded ridge along the vein, from two more reads of the map.
   float t=max(_VeinMap_TexelSize.x,1e-5)*1.5;
   float du=ginVeinLevel(ginVeinDistance(uv+float2(t,0),dx,dy),k)-_VeinWidth-d,dv=ginVeinLevel(ginVeinDistance(uv+float2(0,t),dx,dy),k)-_VeinWidth-d;
   float2 grad=float2(du,dv)/(t*GIN_VEIN_MM_PER_UV);
   float w=max(soft,.8),x=saturate((d+w)/(2*w));
   o.relief=grad*(6*x*(1-x)/(2*w))*(.9*saturate(_VeinRelief)*show*saturate(region)*mask.r);
  }
  if(_BreastBlue>.0001){
   // The faint blue of breast skin: the veins seen out of focus through the skin (two blurred reads of the map,
   // about 1.5 cm and 5 cm wide), or an even veil. Strongest on the upper side by default, fading out towards
   // the edge of the breast. Kept faint: at full strength the skin loses about a tenth of its red.
   float lod=.5*log2(max(max(dot(dx,dx),dot(dy,dy))*_VeinMap_TexelSize.z*_VeinMap_TexelSize.z,1e-12));
   float near=LinearToGammaSpace(_VeinMap.SampleLevel(GIN_CAP_SAMPLER,uv,max(lod,4)).ggg).g;
   float wide=LinearToGammaSpace(_VeinMap.SampleLevel(GIN_CAP_SAMPLER,uv,max(lod,6)).ggg).g;
   float haze=saturate(smoothstep(.03,.38,near)*.5+smoothstep(.015,.2,wide)*.65);
   float2 p=uv1-.5;float size=max(_BreastBlueSize,.05);
   float area=saturate(breast)*(1-smoothstep(.2*size,.9*size,length(p)));
   area*=saturate(1+_BreastBlueHeight*clamp(p.y*3,-1,1));
   float b=saturate(area*lerp(haze,1,saturate(_BreastBlueSpread))*_BreastBlue*.45*mask.b*_BreastBlueColor.a);
   o.tint*=lerp(float3(1,1,1),_BreastBlueColor.rgb,b);
  }
 }
 return o;
}
// Nip normal map, read on the nipple-layer coordinate. MaterialEditor converts only the game's own normal-map
// properties, so both kinds of file are decoded here: the game's packed form (x in alpha, y in green) and an
// ordinary blue normal map (alpha 1; its channels arrive gamma-decoded).
float2 ginNipNormal(float2 coord,float2 dx,float2 dy){
 // frac: the borrowed sampler may clamp, and the map has to repeat when it is tiled.
 float4 p=_NipNormalMap.SampleGrad(GIN_CAP_SAMPLER,frac(coord*_NipNormalMap_ST.xy+_NipNormalMap_ST.zw),dx*_NipNormalMap_ST.xy,dy*_NipNormalMap_ST.xy);
 float2 packed=float2(p.a,p.g),plain=LinearToGammaSpace(p.rgb).rg;
 return (p.a<.999?packed:plain)*2-1;
}
#if defined(SHADOWS_SCREEN) && !defined(UNITY_NO_SCREENSPACE_SHADOWS) && defined(DIRECTIONAL) && !defined(GIN_FORWARD_ADD)
// The normal of the surface around a point with the point's own small shape left out (xyz, world; w: trust):
// a plane fitted by least squares to the depth buffer around the point. Eight directions, six reads along each:
// the inner three (.6, .8 and 1 radius) are fitted, the outer three only tell whether the surface goes on.
// A read counts by how many of the next three reads outwards are still on the surface, so it fades out in steps
// of a third well before the silhouette reaches it, and by how steeply the surface runs towards it (measured
// from the depth of the inner ring, so a point on top of a bump is at no disadvantage). Near the edge of the body
// the fit therefore leans on the side that is still there, and the trust falls as the reads that remain stop
// spanning a plane.
// ray: world movement per metre of view depth. tx, ty: world movement per unit of screen UV at this depth.
// varied: 1 turns the directions from pixel to pixel (a measurement of its own for every pixel), 0 keeps them fixed
// (one measurement shared by many pixels, which must not differ between them).
float4 ginWideNormal(float2 uv,float3 world,float eyeDepth,float3 ray,float3 tx,float3 ty,float radius,float3 facing,float varied){
 float2 scale=abs(float2(UNITY_MATRIX_P[0][0],UNITY_MATRIX_P[1][1]))*.5*radius/lerp(max(eyeDepth,.01),1,unity_OrthoParams.w);
 static const float ring[6]={.6,.8,1,1.2,1.4,1.6};
 float z[48],on[48];int k,j;
 // The eight directions are turned, and the radius changed a little, from pixel to pixel: where a read drops out
 // at the silhouette the small step that is left shows as fine grain instead of a line.
 float grain=frac(52.9829189*frac(dot(floor(uv*_ScreenParams.xy),float2(.06711056,.00583715))))*varied;
 float2 turn;sincos(grain*.7853982,turn.y,turn.x);
 scale*=.9+.2*frac(grain*7.31);
 UNITY_UNROLL for(k=0;k<8;k++){
  float2 fixed8=float2(cos(k*.7853982),sin(k*.7853982)),dir=float2(fixed8.x*turn.x-fixed8.y*turn.y,fixed8.x*turn.y+fixed8.y*turn.x);
  UNITY_UNROLL for(j=0;j<6;j++){
   float d=depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(uv+dir*scale*ring[j],0,0)))-eyeDepth;
   z[k*6+j]=d;on[k*6+j]=saturate(2-abs(d)/(radius*2));
  }
 }
 float sum=0,weight=0;
 UNITY_UNROLL for(k=0;k<8;k++){float w=on[k*6]*(on[k*6+1]+on[k*6+2]+on[k*6+3])*.3333333;sum+=z[k*6]*w;weight+=w;}
 float inner=sum/max(weight,1e-3);
 float sw=0,sx=0,sy=0,sz=0,sxx=0,sxy=0,syy=0,sxz=0,syz=0;
 UNITY_UNROLL for(k=0;k<8;k++){
  float2 fixed8=float2(cos(k*.7853982),sin(k*.7853982)),dir=float2(fixed8.x*turn.x-fixed8.y*turn.y,fixed8.x*turn.y+fixed8.y*turn.x);
  UNITY_UNROLL for(j=0;j<3;j++){
   float2 o=dir*ring[j];float d=z[k*6+j]-inner;
   float w=on[k*6+j]*(on[k*6+j+1]+on[k*6+j+2]+on[k*6+j+3])*.3333333*saturate(2-abs(d)/(radius*ring[j]*1.2));
   sw+=w;sx+=w*o.x;sy+=w*o.y;sz+=w*d;sxx+=w*o.x*o.x;sxy+=w*o.x*o.y;syy+=w*o.y*o.y;sxz+=w*o.x*d;syz+=w*o.y*d;
  }
 }
 float inv=1/max(sw,1e-3);
 float cxx=sxx-sx*sx*inv,cxy=sxy-sx*sy*inv,cyy=syy-sy*sy*inv,cxz=sxz-sx*sz*inv,cyz=syz-sy*sz*inv;
 float det=cxx*cyy-cxy*cxy;
 // Depth per unit of offset to the right and upwards on the screen, and the plane's depth at the point itself.
 float2 slope=float2(cxz*cyy-cyz*cxy,cyz*cxx-cxz*cxy)/max(det,1e-4);
 float here=inner+(sz-dot(slope,float2(sx,sy)))*inv;
 float wider=lerp(1+here/max(eyeDepth,.01),1,unity_OrthoParams.w);
 float3 n=cross(tx*(scale.x*wider)+ray*slope.x,ty*(scale.y*wider)+ray*slope.y);float l=dot(n,n);
 n=l>1e-20?n*rsqrt(l):facing;
 // 64 = the determinant with every read counting; with half of the directions left it is about .05 of that.
 return float4(dot(n,facing)<0?-n:n,smoothstep(.01,.14,det/64.)*step(1e-20,l));
}
// Main-light shadow of the surroundings: the shadow mask on two rings around the point (world radius), without the
// middle, so a small thing at the point itself (the nipple) does not count. x: shadow mask, y: trust.
float2 ginRingShadow(float2 uv,float eyeDepth,float radius){
 float2 scale=abs(float2(UNITY_MATRIX_P[0][0],UNITY_MATRIX_P[1][1]))*.5*radius/lerp(max(eyeDepth,.01),1,unity_OrthoParams.w);
 float sum=0,weight=0;
 UNITY_UNROLL for(int k=0;k<12;k++){
  float a=k*.5235988+.26;float2 offset=float2(cos(a),sin(a))*scale*((k&1)?1:.8);
  float4 tap=float4(uv+offset,0,0);
  float w=saturate(2-abs(depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,tap))-eyeDepth)/(radius*1.5));
  sum+=tex2Dlod(_ShadowMapTexture,tap).r*w;weight+=w;
 }
 return float2(sum/max(weight,1e-3),saturate((weight-1)*.34));
}
// r31 Nip tip shadow: walks through the depth buffer from the point towards the light, in camera space (x right,
// y up, z forward, metres). The scene's shadow map cannot resolve a tip of half a centimetre; the depth buffer holds
// its real shape, whatever the body sliders, the pose or the mesh are. Returns 0 (free) to 1 (the tip stands
// between the point and the light).
// toLight: unit vector. reach: length of a walk. tall: the tallest tip (deeper under a surface than that is something
// else, not the tip). slack: depth that still counts as the point's own surface.
// soft: depth over which a walk's shadow fades in (the edge of the shadow is where the walk only grazes the tip).
// middle, around: only what stands within this distance of the middle of the nipple counts. A walk that runs low
// over the breast would otherwise also meet the breast's own curve and polygons, the other breast or a hand.
// axis, spread: four walks, fanned out around the axis by up to +-spread (radians), are averaged: the light has a
// width, so the sides of the shadow are soft and widen with the distance from the tip, as a real shadow's do.
// Something else in front of the skin at the point itself (a clear cloth that writes depth) gives no shadow.
float ginNipTipShadow(float2 uv,float eyeDepth,float3 toLight,float reach,float tall,float slack,float soft,float3 middle,float around,float3 axis,float spread){
 float2 lens=abs(float2(UNITY_MATRIX_P[0][0],UNITY_MATRIX_P[1][1]));
 float own=depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(uv,0,0)));
 float3 here=float3((uv*2-1)/lens*lerp(eyeDepth,1,unity_OrthoParams.w),eyeDepth);
 float thick=tall*1.3+.003,shade=0;
 float3 side=cross(axis,toLight),up=axis*dot(axis,toLight);
 UNITY_UNROLL for(int j=0;j<4;j++){
  float turn=spread*(j*.6666667-1),deepest=0;float2 sc;sincos(turn,sc.x,sc.y);
  float3 way=(toLight-up)*sc.y+side*sc.x+up;
  UNITY_UNROLL for(int k=1;k<=16;k++){
   float t=k*.0625;float3 q=here+way*(reach*t*(.35+.65*t));
   float2 at=q.xy*lens/lerp(max(q.z,.01),1,unity_OrthoParams.w)*.5+.5;
   float gap=q.z-depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(at,0,0)));
   deepest=max(deepest,gap*(1-smoothstep(thick*.6,thick,gap))*(1-smoothstep(around,around*1.5,distance(q,middle))));
  }
  shade+=smoothstep(slack,slack+soft,deepest);
 }
 return shade*.25*(1-smoothstep(.003,.006,abs(own-eyeDepth)));
}
#endif
#endif
