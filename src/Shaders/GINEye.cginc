// GIN eye layer, r25 (GIN original HLSL). Depth, shading and light for the iris of the game's flat eye mesh.
//
// Two coordinate systems are used. The mesh UV is fixed to the eye opening (the eyelid shadow lives there).
// The texture UV (mesh UV through _MainTex_ST) follows the gaze, because the game moves the iris by changing
// _MainTex_ST; everything that belongs to the iris itself is placed there. The iris picture is an ellipse
// around the middle of its texture: d is the position inside it, length 1 at its edge.
#ifndef GIN_EYE_INCLUDED
#define GIN_EYE_INCLUDED
float _EyeDepth,_EyePupilSize,_EyeIrisSize,_EyeLidShadow,_EyeLidShadowHeight,_EyeLimbus,_EyeFiber,_EyeCaustic,_EyeGlow;
float _EyeHighlightGlow,_EyeShimmer,_EyeShimmerSpeed,_EyeMatCap;
float4 _EyeLidShadowColor;
// uv: texture coordinate of the iris picture. d: position in the iris. n, tu, tv: the face of the eye mesh and the
// world directions of +u and +v on it. lid: eyelid shadow amount.
struct GinEye {float2 uv,d;float3 n,tu,tv;float lid;};
// The vectors come from products of screen derivatives and are tiny (1e-8), so the zero test must be far lower.
float3 ginEyeUnit(float3 v){float l=dot(v,v);return l>1e-30?v*rsqrt(l):float3(0,1,0);}
float ginEyeHash(float x){return frac(sin(x*12.9898)*43758.5453);}
// Smooth noise around a circle: a 0..1 once around, n cells, closed at the seam.
float ginEyeRing(float a,float n){float x=frac(a)*n,i=floor(x),f=x-i;f=f*f*(3-2*f);return lerp(ginEyeHash(i+n*3.7),ginEyeHash(fmod(i+1,n)+n*3.7),f);}
GinEye ginEyeSetup(float2 meshUV,float3 dx,float3 dy,float2 ux,float2 uy,float3 view){
 GinEye e;
 float det=ux.x*uy.y-ux.y*uy.x,sg=det<0?-1:1;
 float3 pu=(dx*uy.y-dy*ux.y)*sg,pv=(dy*ux.x-dx*uy.x)*sg;
 // The mesh normals of the eye are not reliable; the face itself is.
 e.n=ginEyeUnit(cross(dx,dy));e.n*=dot(e.n,view)<0?-1:1;
 e.tu=ginEyeUnit(pu-e.n*dot(e.n,pu));e.tv=ginEyeUnit(pv-e.n*dot(e.n,pv));
 float2 centre=float2(.5,.505),radius=float2(.185,.26)*max(_EyeIrisSize,.1);
 float2 d=(meshUV*_MainTex_ST.xy+_MainTex_ST.zw-centre)/radius;
 // Depth: the iris is a shallow bowl under the cornea. Seen from the side its middle is reached through a
 // point nearer the viewer, so the pupil moves towards the near edge while the edge itself stays put.
 float2 slant=float2(dot(view,e.tu),dot(view,e.tv))/max(dot(view,e.n),.35);
 d-=slant*saturate(1-dot(d,d))*saturate(_EyeDepth)*.3;
 // Pupil size: the middle of the picture is magnified or reduced, fading out towards the edge.
 d*=lerp(1/clamp(_EyePupilSize,.3,3),1,smoothstep(0,.75,length(d)));
 e.d=d;e.uv=centre+d*radius;
 // Eyelid shadow: from the top of the eye opening downwards.
 float v=(meshUV.y-.186)/.558,h=1-saturate(_EyeLidShadowHeight)*.8;
 e.lid=smoothstep(h-.16,h+.16,v)*saturate(_EyeLidShadow);
 return e;
}
// Changes to the painted iris: fine radial fibres, a darker edge, the eyelid shadow.
float3 ginEyeIris(GinEye e,float3 c){
 float r=length(e.d),a=atan2(e.d.y,e.d.x)*.15915494+.5;
 // Two sets of strands that change over from the inner to the outer half, so they do not run straight through.
 float fibre=lerp(ginEyeRing(a,150),ginEyeRing(a+.5,150),smoothstep(.45,.75,r))*.6+ginEyeRing(a+.37,331)*.4;
 c*=1+(fibre-.5)*saturate(_EyeFiber)*.7*smoothstep(.3,.5,r)*(1-smoothstep(.82,1,r));
 c*=1-saturate(_EyeLimbus)*.75*smoothstep(.6,1,r);
 return c*lerp(float3(1,1,1),_EyeLidShadowColor.rgb,e.lid);
}
// The two highlight pictures of the game, drawn over the iris. rgb is premultiplied, a is their coverage.
// Shimmer lets them tremble and swell slightly, as on a moist eye.
float4 ginEyeHighlights(float2 meshUV,float time){
 float w=saturate(_EyeShimmer),t=time*_EyeShimmerSpeed,swell=1+sin(t*7.3)*.06*w;
 float2 tremble=float2(sin(t*5.1),cos(t*4.3))*.004*w;
 float4 a=tex2D(_overtex1,(meshUV*_overtex1_ST.xy+_overtex1_ST.zw-.5)/swell+.5+tremble);
 float4 b=tex2D(_overtex2,(meshUV*_overtex2_ST.xy+_overtex2_ST.zw-.5)/swell+.5-tremble);
 float a1=saturate(a.a*_overcolor1.a),a2=saturate(b.a*_overcolor2.a);
 return float4(lerp(a.rgb*_overcolor1.rgb*a1,b.rgb*_overcolor2.rgb,a2),1-(1-a1)*(1-a2));
}
// Light added after the shading. base: the lit colour of the iris picture; lit: 1 in light, 0 in cast shadow.
// No highlight of the scene light is ever drawn: on a flat eye mesh it covers the whole iris like a veil.
float3 ginEyeLight(GinEye e,float3 base,float3 light,float3 view,float3 lighting,float lit){
 float r=length(e.d),inside=1-smoothstep(.9,1.02,r);
 // Gathered light: the cornea bends the light onto the far side of the iris, so a soft crescent glows opposite
 // the light (at the bottom for a light from above or from the front).
 float2 from=float2(dot(light,e.tu),dot(light,e.tv))+float2(0,.55);from/=max(length(from),1e-4);
 float crescent=smoothstep(.1,.8,dot(e.d,-from))*smoothstep(.25,.6,r)*(1-smoothstep(.8,1,r));
 float3 add=(base*.9+.04)*crescent*max(_EyeCaustic,0)*lighting*lerp(.5,1,lit);
 // Glow: the iris keeps some light of its own in a dark scene.
 add+=base*max(_EyeGlow,0)*inside;
 // Cornea reflection: a dome over the iris mirrors a MatCap. Without a texture it mirrors a soft band of sky
 // across the upper half and one small window below it, and nothing else, so the iris keeps its colour.
 if(_EyeMatCap>.0001){
  float3 dome=ginEyeUnit(e.n+(e.tu*e.d.x+e.tv*e.d.y)*.8);
  float3 vn=mul((float3x3)UNITY_MATRIX_V,dome);float turn=radians(_MatCapRotation);
  float2 m=float2(vn.x*cos(turn)-vn.y*sin(turn),vn.x*sin(turn)+vn.y*cos(turn))*.49+.5;
  float2 q=m*2-1;
  float windows=smoothstep(.08,.4,q.y)*(1-smoothstep(.45,.7,q.y))*(1-smoothstep(.3,.7,abs(q.x)))*.55+exp(-pow(abs((q.x-.32)/.09),4)-pow(abs((q.y+.28)/.07),4))*.6;
  float3 cap=lerp(float3(.9,.95,1)*windows,tex2Dlod(_MatCapTex,float4(m,0,0)).rgb,step(.5,_UseMatCapTexture));
  add+=cap*_MatCapColor.rgb*saturate(_EyeMatCap)*inside*lighting*lerp(.5,1,lit);
 }
 return add;
}
#endif
