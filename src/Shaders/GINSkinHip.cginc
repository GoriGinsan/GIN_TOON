// GIN skin Hip Reject, r37 (GIN original HLSL). Direct3D 11 only: included where GIN_STYLE and GIN_SKIN are set.
// On the area from the crotch to the buttocks the light through flesh (Flesh Glow) and the shade that the light makes
// (the toon shade, cast shadows, the contact shadow) can be refused, each by an amount of its own (user request,
// 2026-12-19).
//  Hip Reject Flesh   0 = as before, 1 = no light through flesh on the area
//  Hip Reject Shadow  0 = as before, 1 = the light makes no shade on the area. r38: it only keeps the skin from getting
//                     darker (odd shadows on the thighs), it never makes it lighter than lit skin is at the same place. Round
//                     Shade and AO Shade, which do not come from the light, stay and keep the form (r37 took them away
//                     and went to white: the crotch was blown out, user report 2026-12-19)
//  Hip Reject Round   r39: 1 = no Round Shade on the area (the shade that deepens as the surface turns away from the camera)
//  Hip Reject Rim     r39: 1 = no Rim Light and no Skin Sheen on the area
//  Hip Reject Range   how wide the area is. Full up to half of the range, then fading out smoothly to nothing at it
// The area is fixed to the skin, so it follows the pose. It is measured on the body as it stands in its bind pose: the
// distance in cm from the line that runs over the skin's middle from the mound over the crotch into the cleft of the
// buttocks; up and down count 1.5 times and the front up to 1.35 times as far, so the buttocks are covered long before the belly
// and the thighs. About 6: the slit and the cleft only; 14 to 18: the buttocks, the vulva and the groin creases; 24 and
// more: the whole hip.
// The distance cannot be computed in the shader (a skinned mesh does not bring its bind pose along), so it is kept as a
// table over the body UV: 13 x 25 places on the front and as many on the back, left and right folded together. The table
// was fitted to the stock body; on it and on the 37 other female bodies in the game's mods it is right within 0.1 to 0.7 cm rms
// (one muscle body 1.3). The strip of the UV that holds the skin between the thighs lies beside the inner thighs on
// the texture, so it has a rule of its own. Body material only: the face has other things at this place of its UV.
#ifndef GIN_SKIN_HIP_INCLUDED
#define GIN_SKIN_HIP_INCLUDED
float _HipRejectFlesh,_HipRejectShadow,_HipRejectRound,_HipRejectRim,_HipRejectRange;
static const float ginHipTable[650]={
45,45.89,49.24,52.19,54.5,55.95,56.33,55.6,53.91,51.52,48.63,45.44,45,
45,45,45.39,49,52.23,54.39,55.1,54.27,52.1,49.09,45.85,45,45,
45,45,41.54,45.78,49.95,52.67,53.67,52.85,50.35,46.66,43.06,45,45,
45,45,37.83,42.43,47.36,50.33,51.53,50.95,48.6,44.56,40.52,37.49,45,
45,45,34.67,38.69,43.37,46.69,47.97,47.85,46.01,41.83,38.01,35.26,45,
45,27.12,31.25,34.77,38.74,41.24,42.31,42.71,41.77,38.64,35.01,32.57,45,
45,23.14,26.55,30.01,33.44,35.2,36.13,37.08,36.88,34.76,31.58,29.33,27.3,
45,19.12,22.59,25.94,28.78,30.06,31.06,32.31,32.72,31.45,28.78,26.56,24.84,
45,14.88,18.38,21.43,23.76,24.84,26.12,27.63,28.52,27.98,26,23.92,22.53,
45,10.22,13.52,16.03,17.91,19.28,21.04,22.86,24.2,24.26,22.95,21.22,20.32,
45,5.46,8.24,10.98,12.9,14.84,17.02,19.17,20.89,21.47,20.62,19.22,18.51,
0.78,2.06,3.15,5.83,8.8,11.67,14.31,16.77,18.67,19.51,19,17.77,17.27,
0.15,2.23,2.73,3.9,7.16,10.34,13.3,16.07,18.07,18.87,18.37,17.15,16.5,
0,1.85,4.52,6.27,7.76,10.44,13.43,16.15,18.26,19.17,18.82,17.38,16.05,
3.46,4.27,6.1,8.38,10.59,12.62,14.9,17.25,18.89,19.43,19.27,17.69,45,
9.35,9.73,10.76,12.26,14.04,15.9,17.75,19.57,20.59,20.99,19.38,17.16,45,
14.37,14.63,15.43,16.64,18.09,19.72,21.43,22.77,23.41,21.8,18.98,16.7,45,
19.41,19.62,20.25,21.24,22.49,23.92,25.6,26.85,25.3,22.35,19.56,45,45,
24.42,24.59,25.12,25.95,27.01,28.5,30.12,29.34,26.59,23.71,20.2,45,45,
29.27,29.44,29.9,30.65,31.67,32.75,32.99,30.99,27.69,24.1,45,45,45,
33.96,34.14,34.64,35.23,35.4,35.76,35.43,32.15,27.65,23.83,45,45,45,
38.62,38.69,38.69,38.67,38.74,39.06,37.51,32.38,27.75,45,45,45,45,
42.46,42.37,42.27,42.23,42.31,42.45,39.32,32.71,45,45,45,45,45,
46.23,46.17,46.08,46.01,46.01,45.87,42.36,36.32,45,45,45,45,45,
49.98,50.02,50.09,50.18,50.05,49.11,46.39,41.6,45,45,45,45,45,
50.62,50.32,50.13,50.15,50.38,50.72,51.02,51.25,51.45,51.67,51.94,52.29,52.7,
47.85,46.97,46.24,46.16,46.6,47.04,47.45,47.69,47.78,47.97,48.37,48.87,49.38,
45,43.67,42.38,42.31,42.84,43.28,43.77,44.14,44.11,44.28,44.87,45.47,46.01,
45,40.2,38.42,38.5,39.03,39.53,40.08,40.54,40.56,40.66,41.48,45,45,
45,36.31,34.35,34.51,35.05,35.64,36.25,36.76,36.95,36.95,37.94,45,45,
33.2,31.57,30,30.37,30.99,31.68,32.32,32.91,33.24,33.24,33.86,45,45,
28.44,26.12,25.29,26.06,26.78,27.55,28.23,28.91,29.28,29.23,29.59,30.62,45,
23.9,21.7,21.46,22.32,23.2,24.05,24.86,25.65,26.12,26.17,26.27,27.2,45,
18.99,17.28,17.59,18.62,19.59,20.53,21.52,22.52,23.16,23.34,23.26,23.99,45,
13.58,12.61,13.42,14.53,15.67,16.91,18.2,19.36,20.21,20.65,20.49,21.05,45,
7.64,8.21,9.6,11.2,12.66,14.11,15.61,16.98,17.94,18.61,18.58,19.01,45,
1.71,4.19,6.72,8.72,10.41,12.08,13.83,15.39,16.44,17.17,17.18,17.81,45,
0.13,3.36,5.64,7.46,9.28,11.13,13,14.62,15.78,16.45,16.5,17.59,45,
0.29,2.64,4.77,6.82,8.78,10.79,12.71,14.39,15.69,16.26,16.85,18.34,45,
0,1.51,3.85,6.09,8.29,10.49,12.51,14.28,15.6,16.31,17.78,19.48,45,
3.26,3.76,5.25,7.19,9.26,11.25,13.01,14.56,15.73,16.65,18.66,20.99,45,
7.97,8.48,9.31,10.47,11.91,13.44,14.82,16.03,16.8,17.96,20.44,45,45,
11.66,11.97,12.78,13.7,14.82,16.04,17.22,18.08,19.02,21.14,23.9,45,45,
15.39,15.51,16.1,16.94,17.77,18.72,19.63,20.54,23.16,26.15,45,45,45,
18.74,18.83,19.19,19.92,20.64,21.41,22.07,24.38,28.38,31.28,45,45,45,
21.97,22,22.19,22.71,23.43,23.87,25.19,28.77,32.78,45,45,45,45,
24.93,25.01,25.23,25.67,26.15,26.8,29.05,32.89,36.97,45,45,47.46,50.61,
27.89,27.99,28.21,28.57,29.01,30.4,33.25,37.22,45,45.55,49.39,53.04,56.59,
30.84,30.87,31.08,31.34,32,33.86,37.53,42.03,46.32,50.52,54.62,58.62,60,
34.03,34.07,34.25,34.56,35.44,37.8,42,46.85,51.3,55.6,59.89,60,60};
// Distance in cm as described above; 99 where the UV belongs to another part of the body.
float ginHipDistance(float2 uv){
 // From u .5876 the finger tips of one hand begin; the hip ends at .5861.
 if(uv.x<0||uv.x>.587||uv.y<0.405||uv.y>0.765)return 99;
 bool back=uv.x>.3085;float du=abs(uv.x-(back?0.4474:0.1566));
 if(!back&&du<0.0223&&uv.y<0.579)return -0.034+99.5*du;
 float2 at=float2(saturate(du/0.156)*12,(uv.y-0.405)/0.360*24),cell=min(floor(at),float2(11,23)),f=at-cell;
 int k=(int)(cell.y*13+cell.x+.5)+(back?325:0);
 return lerp(lerp(ginHipTable[k],ginHipTable[k+1],f.x),lerp(ginHipTable[k+13],ginHipTable[k+14],f.x),f.y);
}
// x: share of the light through flesh that is refused, y: of the shade, z: of Round Shade, w: of Rim Light and Skin Sheen.
// area: 1 in the middle of the area .. 0 outside; only worked out when one of these or want (the Hip shade steps) is used.
float4 ginHipReject(float2 uv,float want,out float area){
 float4 amount=saturate(float4(_HipRejectFlesh,_HipRejectShadow,_HipRejectRound,_HipRejectRim));
 area=0;if(dot(amount,1)+want<=.0001)return 0;
 float range=max(_HipRejectRange,.5);
 area=1-smoothstep(range*.5,range,ginHipDistance(uv));
 return amount*area;
}
#endif
