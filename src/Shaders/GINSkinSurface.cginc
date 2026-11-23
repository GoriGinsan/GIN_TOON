// GIN skin surface, r23 (GIN original HLSL). Pore-scale relief, a two-layer highlight, a sweat film and beads.
// Everything is procedural: the skin profile has no free texture sampler.
//
// The patterns are anchored to the albedo UV so they stay on the skin when it moves. UV density differs
// between face and body and changes over the body, so each pattern picks its frequency from the measured
// size of one UV unit (ginLevels): the two nearest power-of-two frequencies are cross-faded, which keeps
// pores, wet patches and beads the same real size everywhere.
#ifndef GIN_SKIN_SURFACE_INCLUDED
#define GIN_SKIN_SURFACE_INCLUDED
float _SkinGloss,_SkinGlossSmoothness,_SkinMicro,_SkinMicroSize,_SkinSweat,_SkinDroplets,_SkinDropletSize,_SkinWetGloss,_SkinSky,_SkinWetDepth;
#ifdef GIN_SKIN_DEV
// Look development only (never shipped): the constants below come from vectors set by the capture plugin.
float4 _SkinTune0,_SkinTune1,_SkinTune2;
#define GIN_SKIN_TILT _SkinTune0.x
#define GIN_SKIN_FILM_TILT _SkinTune0.y
#define GIN_SKIN_FILM_ALPHA _SkinTune0.z
#define GIN_SKIN_WOBBLE _SkinTune0.w
#define GIN_SKIN_DRY_GAIN _SkinTune1.x
#define GIN_SKIN_WET_GAIN _SkinTune1.y
#define GIN_SKIN_DEPTH _SkinTune1.z
#define GIN_SKIN_GRAIN_PX _SkinTune1.w
#define GIN_SKIN_SWELL _SkinTune2.x
#define GIN_SKIN_TOP _SkinTune2.y
#define GIN_SKIN_BEAD_DARK _SkinTune2.z
#define GIN_SKIN_BEAD_DOT _SkinTune2.w
#else
#define GIN_SKIN_TILT .3
#define GIN_SKIN_FILM_TILT 1
#define GIN_SKIN_FILM_ALPHA .07
#define GIN_SKIN_WOBBLE .6
#define GIN_SKIN_DRY_GAIN 2.5
#define GIN_SKIN_WET_GAIN 1
#define GIN_SKIN_DEPTH .8
#define GIN_SKIN_GRAIN_PX 2.2
#define GIN_SKIN_SWELL .35
#define GIN_SKIN_TOP 1.2
#define GIN_SKIN_BEAD_DARK .1
#define GIN_SKIN_BEAD_DOT .22
#endif
// nDry: skin with pore relief. nWet: the surface of the sweat film (pores partly filled).
// aDry / aWet: GGX alpha of the two layers. wet: film coverage outside beads.
// bead: bead coverage; bd: position inside the bead (length 1 at its rim); bpx: its radius in pixels.
// n, tu, tv: surface normal and the directions of +u and +v. albedo, depth: the skin colour becomes
// pow(colour, 1+depth)*albedo.
struct GinSkin {float3 n,tu,tv,nDry,nWet;float2 bd;float aDry,aWet,wet,bead,bpx,albedo,depth;};
#ifdef SHADER_API_D3D9
// Direct3D 9 leaves no room for this layer (224 pixel-shader constant registers are already in use), so it is
// switched off there. The game runs on Direct3D 11 unless it is started with -force-d3d9.
GinSkin ginSkinSurface(float2 uv,float3 dx,float3 dy,float2 ux,float2 uy,float3 n){GinSkin s;s.n=n;s.tu=n;s.tv=n;s.nDry=n;s.nWet=n;s.bd=0;s.aDry=.3;s.aWet=.07;s.wet=0;s.bead=0;s.bpx=1;s.albedo=1;s.depth=0;return s;}
float ginSkinSpecular(GinSkin s,float3 l,float3 v){return 0;}
float ginSkinSky(GinSkin s,float3 v){return 0;}
#else
float3 ginUnit(float3 v){float l=dot(v,v);return l>1e-12?v*rsqrt(l):float3(0,1,0);}
float2 ginHash22(float2 p){float3 q=frac(float3(p.xyx)*float3(.1031,.1030,.0973));q+=dot(q,q.yzx+33.33);return frac((q.xx+q.yz)*q.zy);}
// Random tilt per cell (-1..1). flat .15: level inside a cell and blended across its border (small facets);
// flat 0: a smooth undulation.
float2 ginTilt(float2 p,float flat){float2 i=floor(p),f=smoothstep(flat,1-flat,frac(p));
 return lerp(lerp(ginHash22(i),ginHash22(i+float2(1,0)),f.x),lerp(ginHash22(i+float2(0,1)),ginHash22(i+float2(1,1)),f.x),f.y)*2-1;}
float ginPatch(float2 p){float2 i=floor(p),f=frac(p);f=f*f*(3-2*f);
 return lerp(lerp(ginHash22(i).x,ginHash22(i+float2(1,0)).x,f.x),lerp(ginHash22(i+float2(0,1)).x,ginHash22(i+float2(1,1)).x,f.x),f.y);}
// cell: wanted cell size in UV. x, y: the two frequencies around it; z: weight of the finer one; w: level index.
float4 ginLevels(float cell){float l=-log2(max(cell,1e-6)),k=floor(l);return float4(exp2(k),exp2(k+1),l-k,k);}
// One bead per cell, kept inside its cell so no neighbour search is needed.
// xy: position inside the bead (length 1 at its rim); z: coverage; w: radius in pixels.
float4 ginBeads(float2 p,float cellPx,float density){
 float2 i=floor(p),h1=ginHash22(i+.37),h2=ginHash22(i+71.13);
 float r=lerp(.2,.44,h2.x*h2.x);
 float2 d=(frac(p)-(.5+(h1-.5)*(1-2*r)*.95))/r;float t=length(d);
 float rpx=r*cellPx,aa=clamp(1.2/max(rpx,.01),.05,.7);
 float m=(1-smoothstep(1-aa,1,t))*step(h2.y,density)*saturate(rpx*.8-.7);
 return float4(d,m,rpx);
}
// dx, dy: screen derivatives of the world position; ux, uy: of the UV. n: detailed surface normal.
GinSkin ginSkinSurface(float2 uv,float3 dx,float3 dy,float2 ux,float2 uy,float3 n){
 GinSkin s;s.n=n;s.tu=n;s.tv=n;s.nDry=n;s.nWet=n;s.bd=0;s.aDry=.3;s.aWet=.07;s.wet=0;s.bead=0;s.bpx=1;s.albedo=1;s.depth=0;
 if(_SkinGloss+_SkinSweat+_SkinDroplets>.0001){
 float det=ux.x*uy.y-ux.y*uy.x,sg=det<0?-1:1;
 // Directions of +u and +v on the surface, and the length of one UV unit in metres.
 float3 pu=(dx*uy.y-dy*ux.y)*sg,pv=(dy*ux.x-dx*uy.x)*sg;
 float3 tu=ginUnit(pu-n*dot(n,pu)),tv=ginUnit(pv-n*dot(n,pv));
 float m=clamp(sqrt(length(cross(dx,dy))/max(abs(det),1e-14)),.05,20);
 float px=max(max(length(ux),length(uy)),1e-7);
 // Pores: never smaller than the screen can show; faded once they would have to be drawn far too large.
 float cellW=max(_SkinMicroSize,.1)*.001/m,cell=max(cellW,GIN_SKIN_GRAIN_PX*px);
 float fade=1-smoothstep(3,10,cell/cellW);
 float4 lv=ginLevels(cell);float nrm=rsqrt((1-lv.z)*(1-lv.z)+lv.z*lv.z);
 float2 o0=lv.w*float2(7.31,3.17),o1=o0+float2(7.31,3.17);
 float2 wobble=(ginTilt(uv*lv.x*.25+o0.yx+11,0)*(1-lv.z)+ginTilt(uv*lv.y*.25+o1.yx+11,0)*lv.z)*nrm;
 // The cells are pushed about by the coarser undulation, or their square lattice would show in a sharp highlight.
 float2 grain=(ginTilt(uv*lv.x+o0+wobble*.45,.08)*(1-lv.z)+ginTilt(uv*lv.y+o1+wobble*.45,.08)*lv.z)*nrm;
 float amp=saturate(_SkinMicro)*GIN_SKIN_TILT;
 float2 tilt=(grain+wobble*GIN_SKIN_WOBBLE)*amp*fade;
 // Sweat film: patches about 4.5 cm across with finer detail; the edge breaks up along the pores.
 float4 fv=ginLevels(.045/m);float2 q0=fv.w*float2(5.3,9.7),q1=q0+float2(5.3,9.7);
 float patch=lerp(ginPatch(uv*fv.x+q0),ginPatch(uv*fv.y+q1),fv.z)*.62+lerp(ginPatch(uv*fv.x*3.1+q0.yx+3),ginPatch(uv*fv.y*3.1+q1.yx+3),fv.z)*.38;
 float sweat=saturate(_SkinSweat),th=lerp(.86,.04,sweat);
 float film=smoothstep(th-.07,th+.07,patch+grain.x*.04)*step(.0001,sweat);
 // The film is uneven (about 2 cm): its surface leans a little this way and that, so the light is caught in
 // several separate places instead of one tidy spot.
 float2 swell=lerp(ginTilt(uv*fv.x*2.3+q0+31,0),ginTilt(uv*fv.y*2.3+q1+31,0),fv.z)*GIN_SKIN_SWELL;
 // Beads: gathered where the film gathers, a few elsewhere.
 float4 bv=ginLevels(max(_SkinDropletSize,.2)*.0024/m);float bw=smoothstep(.35,.65,bv.z);
 float drops=saturate(_SkinDroplets),dens=drops*drops*(.02+.3*smoothstep(.3,.75,patch));
 float4 b0=ginBeads(uv*bv.x+bv.w*13.7,1/(bv.x*px),dens),b1=ginBeads(uv*bv.y+(bv.w+1)*13.7,1/(bv.y*px),dens);
 b0.z*=1-bw;b1.z*=bw;float4 bead=b0.z>b1.z?b0:b1;
 // Skin oil follows half of the relief; the water surface shows it in full (its highlight is far sharper).
 s.nDry=ginUnit(n+(tu*tilt.x+tv*tilt.y)*.5);
 float2 wt=tilt*GIN_SKIN_FILM_TILT+swell;
 s.nWet=ginUnit(n+tu*wt.x+tv*wt.y);
 // Relief too small to draw widens the highlight instead.
 float rough=lerp(.75,.3,saturate(_SkinGlossSmoothness)),lost=amp*(1-fade)*.7;
 s.aDry=sqrt(rough*rough*rough*rough+lost*lost*.25);
 // The water layer is sharp: widen it by how fast its normal turns from pixel to pixel so it cannot flicker.
 float3 gx=ddx(s.nWet),gy=ddy(s.nWet);
 s.aWet=sqrt(GIN_SKIN_FILM_ALPHA*GIN_SKIN_FILM_ALPHA+min((dot(gx,gx)+dot(gy,gy))*.25,.04)+lost*lost);
 s.wet=film*(1-bead.z);s.bead=bead.z;s.bd=bead.xy;s.bpx=bead.w;s.n=n;s.tu=tu;s.tv=tv;
 // Wet skin scatters less white light at its surface: its colour is deeper everywhere, not only under the
 // patches (a patch-shaped tone reads as a stain). A bead is a touch darker towards its rim, like a lens.
 s.depth=GIN_SKIN_DEPTH*saturate(_SkinWetDepth)*max(sweat,drops*.5);
 float t2=dot(bead.xy,bead.xy);s.albedo=1-GIN_SKIN_BEAD_DARK*bead.z*t2*t2;
 }
 return s;
}
// GGX distribution, Schlick visibility and Fresnel of one dielectric layer, times N.L.
// (pi is left out to match Unity's light units.)
float ginSkinLobe(float3 n,float3 l,float3 v,float3 h,float a,float f0){
 float nl=saturate(dot(n,l)),nv=saturate(abs(dot(n,v))),nh=saturate(dot(n,h)),vh=saturate(dot(v,h));
 float a2=a*a,d=nh*nh*(a2-1)+1,k=a*.5;
 return a2/max(d*d,1e-6)*.25/((nl*(1-k)+k)*(nv*(1-k)+k))*(f0+(1-f0)*pow(1-vh,5))*nl;
}
// A bead is a small dome: somewhere on it the surface faces the half vector h, and the light shows there as
// one round dot, whatever the dome is sitting on. Evaluated directly (a dot of a fixed share of the bead,
// never under 1.5 pixels) because a microfacet lobe on so small a dome shrinks below a pixel and vanishes.
// The far side of the bead is lit faintly from inside (the light the dome gathers).
float ginSkinBead(GinSkin s,float3 h){
 float2 g=float2(dot(h,s.tu),dot(h,s.tv))/max(dot(h,s.n),.25);
 float len=length(g),r0=max(GIN_SKIN_BEAD_DOT,1.5/max(s.bpx,.5));
 float dot0=1-smoothstep(r0*.45,r0,length(s.bd-g/sqrt(1+len*len)*.8));
 float far=smoothstep(.15,.9,-dot(s.bd,g/max(len,1e-4)))*saturate(len*4);
 return (dot0*1.6+far*.2)*s.bead;
}
// Highlight of one light: skin oil (broad) under water (sharp), and the dot on each bead.
float ginSkinSpecular(GinSkin s,float3 l,float3 v){
 float3 h=ginUnit(l+v);
 float dry=ginSkinLobe(s.nDry,l,v,h,s.aDry,.028)*GIN_SKIN_DRY_GAIN*_SkinGloss*(1-.3*s.wet);
 float wet=ginSkinLobe(s.nWet,l,v,h,s.aWet,.04)*GIN_SKIN_WET_GAIN*s.wet+ginSkinBead(s,h)*saturate(dot(s.n,l)*1.5+.4);
 return min(dry+wet*_SkinWetGloss,4);
}
// Skin and water also mirror their surroundings. There is no reflection probe in the game, so a plain sky
// stands in for it: a soft light overhead, leaning towards the viewer, and for water a brighter horizon at
// grazing angles. This is what keeps the sheen from collapsing into the single spot of the one scene light.
float ginSkinSky(GinSkin s,float3 v){
 float3 top=ginUnit(float3(0,1,0)+v*.35),h=ginUnit(top+v);
 float dry=ginSkinLobe(s.nDry,top,v,h,s.aDry,.028)*GIN_SKIN_DRY_GAIN*_SkinGloss*(1-.3*s.wet);
 float glint=ginSkinLobe(s.nWet,top,v,h,max(s.aWet,.1),.04)*GIN_SKIN_WET_GAIN;
 float nv=saturate(abs(dot(s.nWet,v)));float3 r=reflect(-v,s.nWet);
 float rim=pow(1-nv,4)*saturate(r.y*.5+.65);
 return min((dry+((glint+rim)*s.wet+ginSkinBead(s,h)*.5)*_SkinWetGloss)*GIN_SKIN_TOP,2)*_SkinSky;
}
#endif
#endif
