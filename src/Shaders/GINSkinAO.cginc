// GIN skin AO Shade, r30 (GIN original HLSL). Direct3D 11 only, main pass only.
// Ambient occlusion measured in the depth buffer around the pixel: wherever something stands in front of the
// surface within Distance (a fold of the body, an arm, hair, clothes, an accessory - anything that writes depth),
// the skin takes the AO Shade colour. No map has to be painted, and it follows the pose.
// 32 reads on a disc that is turned by a fixed amount per screen pixel: every single read would otherwise draw a
// faint copy of the outline of whatever stands in front. The turn is tied to the pixel, so nothing flickers.
// Blur sets how far the shade reaches out from the contact: at 0 it hugs the contact, at 1 it is a wide gradient.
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
// Height of the point over the surface, as the sine of the angle, times its weight (0 beyond Distance).
float ginAORise(float3 d,float3 flat,float radius,float falloff){
 float dd=dot(d,d);
 return max(dot(d,flat)*rsqrt(dd+1e-8),-.2)*pow(saturate(1-dd/(radius*radius)),falloff);
}
// flat: the normal of the polygon under the pixel, in camera space (z forward). Returns 0 (open) to 1 (closed in).
float ginAOShade(float2 uv,float eyeDepth,float3 flat){
 float radius=clamp(_AOShadeDistance,.2,40)*.01;
 float3 here=ginViewPoint(uv,eyeDepth);
 float2 scale=abs(float2(UNITY_MATRIX_P[0][0],UNITY_MATRIX_P[1][1]))*.5*radius/lerp(max(eyeDepth,.01),1,unity_OrthoParams.w);
 // Very close to the camera the disc would cover the screen: it is held to a quarter of the screen height.
 scale*=min(1,.25/max(scale.y,1e-6));
 // Without a depth texture (no shadows and no depth effect in the scene) the read at this pixel is not this
 // surface, and the shade switches itself off.
 float own=depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(uv,0,0)));
 float valid=saturate(2-abs(own-eyeDepth)/(.003+eyeDepth*.004));
 // The turn of the disc for this pixel (interleaved gradient noise: even, without clumps).
 float2 turn;sincos(6.2831853*frac(52.9829189*frac(dot(floor(uv*_ScreenParams.xy),float2(.06711056,.00583715)))),turn.y,turn.x);
 float falloff=lerp(2.5,.6,saturate(_AOShadeBlur)),sum=0,total=0;
 UNITY_UNROLL for(int k=0;k<16;k++){
  // Two opposite points are judged together: what one side rises, the other side of an open surface falls.
  // A flat or rounded surface then gives nothing however its polygons and its normals lie (the vertex normals
  // are not used at all: on a face they are drawn by hand and do not follow the shape). Only a fold, or
  // something standing in front of the skin, closes the angle.
  float2 point2=ginAODisc[k];
  float2 reach=float2(point2.x*turn.x-point2.y*turn.y,point2.x*turn.y+point2.y*turn.x)*scale,one=uv+reach,two=uv-reach;
  float rise=ginAORise(ginViewPoint(one,depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(one,0,0))))-here,flat,radius,falloff)
            +ginAORise(ginViewPoint(two,depthEye(SAMPLE_DEPTH_TEXTURE_LOD(_CameraDepthTexture,float4(two,0,0))))-here,flat,radius,falloff);
  sum+=saturate(rise-.03);total+=pow(1-dot(point2,point2)*.9,falloff);
 }
 return saturate(sum/total*1.5)*valid;
}
#endif
