// GIN Genshin lighting with Studio colour-filter compensation (GIN original HLSL).
// The Studio colour filters (AmplifyColor LUTs) crush display values below ~0.3 and stretch
// the rest. Albedo is decoded through the selected filter curve, Genshin-style lighting is
// evaluated on that "as the viewer will see it" colour, and the result is re-encoded with the
// inverse curve so the filter maps it back. Curves were fitted per channel to the shipped
// LUTs: Day = studio/filter Lut_Amount, MOD_A = zmr_filter Lut_000, Night = Lut_TimeNight1.
//
// r17: cast shadows are never thresholded. The screen-space shadow mask is blurred over a
// world-space radius (GINToonCore) and multiplies the lit factor after the N.L terminator,
// so shadow-map texel noise cannot become a hard, crawling edge. Skin adds a per-channel
// scatter terminator, a soft sheen and a yellow-to-pink hue correction.
#ifndef GIN_GENSHIN_INCLUDED
#define GIN_GENSHIN_INCLUDED
float _GenshinLighting,_FilterMode,_ShadowPosition,_ShadowEdge,_TerminatorWidth,_LightTint,_LightFollow,_LitBrightness,_GRimStrength,_GRimWidth,_GRimFoldFix,_GRimFoldDepth;
float _TextureGamma,_Saturation,_ShadowBlur,_CastShadowSoftness,_FilterStrength,_ShadowChroma;
float ginLuma(float3 c){return dot(c,float3(.2126,.7152,.0722));}
float4 _ShadowTint,_TerminatorColor,_GRimColor;
#ifdef GIN_SKIN
float _ScatterWidth,_SkinPink,_SheenStrength,_SheenPower,_FormShade;
float4 _ScatterColor,_SheenColor;
#endif

void ginFilterParams(float mode,out float3 b,out float3 g,out float3 w){
 b=float3(0,0,0);g=float3(1,1,1);w=float3(1,1,1);
 // r24, mode 4: the mean of the Day and MOD_A curves, for skin that is too white on 1 and too tanned on 2.
 if(mode>3.5){b=float3(.3075,.32,.295);g=float3(.79,.92,.88);w=float3(1.105,1.095,1.12);}
 else if(mode>2.5){b=float3(.27,.275,.265);g=float3(1.56,1.13,.74);w=float3(.92,.97,1.02);}
 else if(mode>1.5){b=float3(.31,.32,.295);g=float3(.78,.95,.90);w=float3(1.16,1.16,1.19);}
 else if(mode>.5){b=float3(.305,.32,.295);g=float3(.80,.89,.86);w=float3(1.05,1.03,1.05);}
}
float3 ginFilterForward(float3 x,float mode){float3 b,g,w;ginFilterParams(mode,b,g,w);return saturate(w*pow(saturate((x-b)/(1-b)),g));}
float3 ginFilterInverse(float3 y,float mode){float3 b,g,w;ginFilterParams(mode,b,g,w);return b+(1-b)*pow(saturate(y/w),1/g);}
#ifdef UNITY_COLORSPACE_GAMMA
float3 ginToDisplay(float3 c){return max(c,0);}
float3 ginToLinear(float3 c){return max(c,0);}
#else
float3 ginToDisplay(float3 c){return LinearToGammaSpace(max(c,0));}
float3 ginToLinear(float3 c){return GammaToLinearSpace(max(c,0));}
#endif
// Intended albedo: most KK/ported textures are stored washed (one extra encode); a hue-preserving
// power decode restores them (TextureGamma 1 = texture already correct). The final picture is
// albedo x lighting, independent of which supported Studio filter is active.
float3 ginDecodeAlbedo(float3 lin){
 float3 d=pow(saturate(ginToDisplay(lin)),max(_TextureGamma,.01));
 d=max(lerp(ginLuma(d).xxx,d,_Saturation),0);
#ifdef GIN_SKIN
 // Skin tones are r>g>b; a low blue channel reads yellow. Lift blue towards (and slightly
 // past) green so the same lightness reads as a pale rose. Colours with b>=target are kept.
 float rose=d.g+(d.r-d.g)*.25;
 d.b=max(d.b,lerp(d.b,rose,saturate(_SkinPink)));
#endif
 return ginToLinear(d);
}
// FilterStrength 1 cancels the selected Studio filter completely (the picture is exactly albedo x
// lighting); lower values leave part of the filter's own contrast and saturation in place, which
// is what gives cloth its deep, rich darks. 0 behaves like an uncompensated shader.
float3 ginEncodeOutput(float3 lin){if(_FilterMode<.5)return lin;float3 d=ginToDisplay(lin);return ginToLinear(lerp(d,ginFilterInverse(d,_FilterMode),saturate(_FilterStrength)));}
// Light colour changes hue only; luminance follows the albedo, with a small optional
// brightness follow so night lighting still reads darker.
float3 ginLightTint(float3 lc,float unshaded){
 float intensity=max(lc.r,max(lc.g,lc.b));
 float3 hue=lc/max(intensity,.0001);
 float3 tint=lerp(float3(1,1,1),hue,saturate(_LightTint));
 tint=min(tint/max(ginLuma(tint),.05),2);
 tint*=lerp(1,saturate(intensity),saturate(_LightFollow));
 return lerp(tint,float3(1,1,1),saturate(unshaded));
}
// Terminator from N.L only (pixel-width anti-aliasing, hw = fwidth(h) taken outside flow
// control); warm band just inside the shadow, then the shadow tint. cast (1 = lit) is the
// already-smooth cast-shadow factor: it scales the lit amount and pushes the shade colour
// from the warm band to the full shadow tint, so a penumbra reads like a soft terminator.
// up = world normal y remapped to 0..1 (used by the skin form shading only).
float3 ginGenshinTone(float h,float hw,float unshaded,float cast,float up,out float lit){
 float aa=max(hw*.75,max(_ShadowEdge,.002));
 float litNL=smoothstep(_ShadowPosition-aa,_ShadowPosition+aa,h);
 lit=litNL*cast;
 float depth=saturate((_ShadowPosition-h)/max(_TerminatorWidth,.001));
 float deep=max(smoothstep(0,1,depth),1-cast);
 float3 shade=lerp(_TerminatorColor.rgb,_ShadowTint.rgb,deep);
 float3 lit3=float3(lit,lit,lit);
#ifdef GIN_SKIN
 // Subsurface look: long wavelengths travel further under the skin, so each channel leaves
 // the shadow at a different point. Only the shadow side is widened (all channels reach 1 at
 // the same place), which keeps r>=g>=b and avoids a cyan fringe on the lit side.
 float3 sw=max(_ScatterWidth,0)*saturate(_ScatterColor.rgb);
 float3 lo=float3(_ShadowPosition-aa,_ShadowPosition-aa,_ShadowPosition-aa)-sw;
 float hi=_ShadowPosition+aa;
 float3 t=saturate((float3(h,h,h)-lo)/(float3(hi,hi,hi)-lo));
 float3 nl3=t*t*(3-2*t);
 float3 c3=saturate(cast*(1+sw*5));c3=c3*c3*(3-2*c3);
 lit3=nl3*c3;
 // Form: a flat lit area and a flat shadow area hide the body's volume. The lit side eases
 // from a trace of the terminator colour up to full light as the surface turns to the light;
 // the shadow side darkens slightly where the surface faces away from the sky.
 float form=saturate(_FormShade);
 float turn=saturate((h-_ShadowPosition)/max(1-_ShadowPosition,.001));
 float3 full=lerp(lerp(float3(1,1,1),_TerminatorColor.rgb,form*.55),float3(1,1,1),turn*(2-turn));
 shade*=1-form*.12*(1-saturate(up));
 return lerp(shade,full,max(lit3,saturate(unshaded)));
#else
 return lerp(shade,float3(1,1,1),max(lit3,saturate(unshaded)));
#endif
}
// Thin silhouette rim, strongest on the lit side. edge = 1-|N.V|, ew = fwidth(edge).
float ginGenshinRim(float edge,float ew,float ndl){
 float t=1-saturate(_GRimWidth)*.5,aa=max(ew,.01);
 return smoothstep(t-aa,t+aa,edge)*saturate(ndl*.75+.5);
}
#endif
