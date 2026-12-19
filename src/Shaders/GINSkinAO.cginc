// GIN skin AO Shade, r40 (GIN original HLSL). Direct3D 11 only, main pass only.
// Ambient occlusion measured in the depth buffer around the pixel: wherever something stands in front of the
// surface within Distance (a fold of the body, an arm, hair, clothes, an accessory - anything that writes depth),
// the skin takes the AO Shade colour. No map has to be painted, and it follows the pose.
// 32 reads on a disc that is turned by a fixed amount per screen pixel: every single read would otherwise draw a
// faint copy of the outline of whatever stands in front. The turn is tied to the pixel, so nothing flickers.
// Blur sets how far the shade reaches out from the contact: at 0 it hugs the contact, at 1 it is a wide gradient.
//
// r40: the measure is the angle by which the scene closes in over the pixel, taken from the depth buffer alone.
// Up to r39 every read was judged against the normal of the polygon under the pixel. That normal jumps at every
// polygon edge, so next to an occluder (chin over the neck, hair over the shoulder) each polygon of the body took
// a shade of its own and the mesh showed. Now two opposite reads form a cut through the scene, and what counts is
// the angle between the two directions in that cut: 180 degrees on any plane, however it is turned, and less only
// where the scene really closes in. The smooth vertex normal is used only where a read finds nothing within
// Distance (it then stands in for "the surface goes on"), and to limit how far a surface that falls away on one
// side may cancel an occluder on the other. It is continuous across polygon edges, so nothing jumps there.
#ifndef GIN_SKIN_AO_INCLUDED
#define GIN_SKIN_AO_INCLUDED
float _AOShade,_AOShadeDistance,_AOShadeBlur;float4 _AOShadeColor;
// A screen point at eye depth z, in camera space (x right, y up, z forward, metres).
float3 ginViewPoint(float2 uv,float z){
 return float3((uv*2-1)/abs(float2(UNITY_MATRIX_P[0][0],UNITY_MATRIX_P[1][1]))*lerp(z,1,unity_OrthoParams.w),z);
}
// Sixteen points of a disc (a spiral); every point is read together with its mirror image.
static const float2 ginAODisc[16]={float2(0.1250,0.0000),float2(-0.1782,0.1632),float2(0.0287,-0.3271),float2(0.2444,0.3188),
 float2(-0.4600,-0.0814),float2(0.4446,-0.2828),float2(-0.1512,0.5625),float2(-0.2925,-0.5633),
 float2(0.6427,0.2347),float2(-0.6761,0.2791),float2(0.3292,-0.7035),float2(0.2455,0.7827),
 float2(-0.7461,-0.4324),float2(0.8820,-0.1939),float2(-0.5421,0.7711),float2(-0.1261,-0.9730)};
// One side of a cut: the direction from the pixel to what the read found, as a unit vector in the cut
// (x along the smooth surface, towards this side: side is 1 or -1; y away from the surface), and the weight of
// the read (1 at the pixel, 0 at Distance and beyond).
float2 ginAOSide(float3 d,float3 along,float3 away,float side,float radius,float falloff,out float w){
 float2 a=float2(dot(d,along),dot(d,away));float dd=dot(a,a);
 a*=rsqrt(dd+1e-12);
 // A surface that falls away counts for 20 degrees at most: the round of a finger must not cancel the
 // finger beside it, while a polygon that lies a little off its smooth normal still cancels itself.
 if(a.y<-.342)a=float2(side*.9397,-.342);
 w=pow(saturate(1-dd/(radius*radius)),falloff);
 // A read that fell away and found nothing within Distance stands for "the smooth surface goes on".
 if(a.y<0){a=lerp(float2(side,0),a,w);a*=rsqrt(dot(a,a)+1e-8);}
 return a;
}
// smooth: the interpolated vertex normal, in camera space (z forward). Returns 0 (open) to 1 (closed in).
float ginAOShade(float2 uv,float eyeDepth,float3 smooth){
 float radius=clamp(_AOShadeDistance,.2,40)*.01;
 float3 here=ginViewPoint(uv,eyeDepth);
 float2 scale=abs(float2(UNITY_MATRIX_P[0][0],UNITY_MATRIX_P[1][1]))*.5*radius/lerp(max(eyeDepth,.01),1,unity_OrthoParams.w);
 // Very close to the camera the disc would cover the screen: it is held to a quarter of the screen height.
 scale*=min(1,.25/max(scale.y,1e-6));
 // Without a depth texture (no shadows and no depth effect in the scene) the read at this pixel is not this
 // surface, and the shade switches itself off.
 float own=depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(uv,0,0)));
 float valid=saturate(2-abs(own-eyeDepth)/(.003+eyeDepth*.004));
 // The direction from the pixel to the camera.
 float3 toEye=lerp(-normalize(here),float3(0,0,-1),unity_OrthoParams.w);
 // The turn of the disc for this pixel (interleaved gradient noise: even, without clumps).
 float2 turn;sincos(6.2831853*frac(52.9829189*frac(dot(floor(uv*_ScreenParams.xy),float2(.06711056,.00583715)))),turn.y,turn.x);
 float falloff=lerp(2.5,.6,saturate(_AOShadeBlur)),sum=0,total=0;
 UNITY_UNROLL for(int k=0;k<16;k++){
  float2 point2=ginAODisc[k];
  float2 dir=float2(point2.x*turn.x-point2.y*turn.y,point2.x*turn.y+point2.y*turn.x),reach=dir*scale,one=uv+reach,two=uv-reach;
  // The cut: the plane through the camera, the pixel and the two reads. across lies in it, at right angles to
  // the line of sight. The smooth normal is laid into the cut (away), and along is the smooth surface in it.
  float3 across=float3(dir,0);across-=toEye*dot(across,toEye);across*=rsqrt(dot(across,across)+1e-12);
  float2 lean=float2(dot(smooth,across),max(dot(smooth,toEye),.05));lean*=rsqrt(dot(lean,lean));
  float3 away=across*lean.x+toEye*lean.y,along=across*lean.y-toEye*lean.x;
  float wa,wb;
  float2 a=ginAOSide(ginViewPoint(one,depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(one,0,0))))-here,along,away,1,radius,falloff,wa);
  float2 b=ginAOSide(ginViewPoint(two,depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(two,0,0))))-here,along,away,-1,radius,falloff,wb);
  // 1 - cos of the angle by which the two sides close in (0 when they open out, as on a round shape): the
  // share of the light a wall of that slope takes away. It starts flat, so the few degrees between two polygons
  // in a hollow of the body give next to nothing, while a real occluder counts in full.
  // The weight is that of the side (or sides) that rise, and it is applied after the angle is judged: an
  // occluder near the end of Distance fades out, but its angle is not mistaken for a shallow one.
  float ra=max(a.y,0),rb=max(b.y,0);
  sum+=step(0,a.x*b.y-a.y*b.x)*saturate(1+dot(a,b))*(ra*wa+rb*wb)/(ra+rb+1e-5);
  total+=pow(1-dot(point2,point2)*.9,falloff);
 }
 return saturate(sum/total*3.2)*valid;
}
#endif
