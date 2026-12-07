// GIN original tessellation stage, r30 (Direct3D 11, shader model 5), for the Tess profiles.
// Include AFTER the pass's ordinary vertex function. The pass sets:
//   GIN_TESS_OUT   the ordinary vertex function's output struct
//   GIN_TESS_FULL  defined for the lit passes (vertex function "vert" taking the core appdata);
//                  otherwise GIN_TESS_BASE_VERT names a function taking appdata_base.
// - Divisions follow the size on screen: every edge is cut until its pieces are about Tess Edge Length pixels
//   long, between Tess Minimum and Tess Maximum. An edge's count depends on its two ends only, so two triangles
//   (or two materials with the same values) that share an edge cut it alike and cannot crack.
// - Smoothing is Phong tessellation: the new points are pushed out to follow the vertex normals, so the silhouette
//   is a curve and not a polygon. Tess Smoothing Mask (red) holds it back where it must not round or swell.
// - Displacement moves the surface along its normal by a height map, in millimetres.
// Every pass of the shader (outline, forward, forward add, shadow caster / camera depth) uses the same counts and
// the same shape. The counts are taken from values of the scene camera that Unity leaves untouched while it draws
// the shadow map (camera position, projection, screen size), never from the matrices of the pass.
#ifndef GIN_TESS_INCLUDED
#define GIN_TESS_INCLUDED
#ifdef GIN_SKIN
#define GIN_TESS_UV(uv) (uv)
#else
#define GIN_TESS_UV(uv) TRANSFORM_TEX(uv,_MainTex)
#endif
struct ginTessIn{float4 vertex:POSITION;float3 normal:NORMAL;float4 tangent:TANGENT;float2 uv:TEXCOORD0;
#ifdef GIN_SKIN
 float2 uv1:TEXCOORD1;float2 uv2:TEXCOORD2;float2 uv3:TEXCOORD3;
#endif
#if defined(GIN_VERTEX_COLOR) || defined(GIN_SKIN)
 float4 color:COLOR;
#endif
#if defined(GIN_WARP) && defined(GIN_TESS_FULL)
 uint vid:SV_VertexID;
#endif
};
struct ginTessPoint{float4 vertex:INTERNALTESSPOS;float3 normal:NORMAL;float4 tangent:TANGENT;float2 uv:TEXCOORD0;
#ifdef GIN_SKIN
 float4 uv12:TEXCOORD1;float2 uv3:TEXCOORD2;
#endif
#if defined(GIN_VERTEX_COLOR) || defined(GIN_SKIN)
 float4 color:COLOR;
#endif
#if defined(GIN_WARP) && defined(GIN_TESS_FULL)
 float4 warpA:TEXCOORD3;float2 warpB:TEXCOORD4;
#endif
};
struct ginTessFactors{float edge[3]:SV_TessFactor;float inside:SV_InsideTessFactor;};
ginTessPoint ginTessVert(ginTessIn v){
 ginTessPoint o;o.vertex=v.vertex;o.normal=v.normal;o.tangent=v.tangent;o.uv=v.uv;
#ifdef GIN_SKIN
 o.uv12=float4(v.uv1,v.uv2);o.uv3=v.uv3;
#endif
#if defined(GIN_VERTEX_COLOR) || defined(GIN_SKIN)
 o.color=v.color;
#endif
#if defined(GIN_WARP) && defined(GIN_TESS_FULL)
 ginWarpVertex(v.vid,v.uv,o.warpA,o.warpB);
#endif
 return o;
}
// Divisions of the edge between two world points.
float ginTessEdge(float3 a,float3 b){
 float pixels=distance(a,b)*abs(unity_CameraProjection[1][1])*.5*_ScreenParams.y/lerp(max(distance((a+b)*.5,_WorldSpaceCameraPos),.01),1,unity_OrthoParams.w);
 float least=clamp(_TessMin,1,32);
 return clamp(pixels/max(_TessEdgeLength,1),least,clamp(_TessMax,least,32));
}
ginTessFactors ginTessConstant(InputPatch<ginTessPoint,3> p){
 ginTessFactors o;float3 f=float3(1,1,1);
 if(_Tessellation>.5){
  float3 w0=mul(unity_ObjectToWorld,float4(p[0].vertex.xyz,1)).xyz,w1=mul(unity_ObjectToWorld,float4(p[1].vertex.xyz,1)).xyz,w2=mul(unity_ObjectToWorld,float4(p[2].vertex.xyz,1)).xyz;
  f=float3(ginTessEdge(w1,w2),ginTessEdge(w2,w0),ginTessEdge(w0,w1));
 }
#ifdef GIN_TESS_OUTLINE
 // A disabled outline draws nothing: drop the patch instead of subdividing it.
 if(_OutlineWidth<=.000001)f=float3(0,0,0);
#endif
 o.edge[0]=f.x;o.edge[1]=f.y;o.edge[2]=f.z;o.inside=(f.x+f.y+f.z)*.33333333;return o;
}
[UNITY_domain("tri")]
[UNITY_partitioning("fractional_odd")]
[UNITY_outputtopology("triangle_cw")]
[UNITY_patchconstantfunc("ginTessConstant")]
[UNITY_outputcontrolpoints(3)]
ginTessPoint ginHull(InputPatch<ginTessPoint,3> p,uint id:SV_OutputControlPointID){return p[id];}
[UNITY_domain("tri")]
GIN_TESS_OUT ginDomain(ginTessFactors factors,const OutputPatch<ginTessPoint,3> p,float3 b:SV_DomainLocation){
 float3 flat=p[0].vertex.xyz*b.x+p[1].vertex.xyz*b.y+p[2].vertex.xyz*b.z;
 float3 n0=normalize(p[0].normal),n1=normalize(p[1].normal),n2=normalize(p[2].normal);
 // Phong tessellation: project the flat point onto each corner's tangent plane and blend the projections.
 float3 curved=(flat-dot(flat-p[0].vertex.xyz,n0)*n0)*b.x+(flat-dot(flat-p[1].vertex.xyz,n1)*n1)*b.y+(flat-dot(flat-p[2].vertex.xyz,n2)*n2)*b.z;
 float2 uv=p[0].uv*b.x+p[1].uv*b.y+p[2].uv*b.z,mapUV=GIN_TESS_UV(uv);
 float smooth=saturate(_TessSmooth)*_TessSmoothMap.SampleLevel(sampler_TessSmoothMap,mapUV*_TessSmoothMap_ST.xy+_TessSmoothMap_ST.zw,0).r;
 float3 normal=normalize(n0*b.x+n1*b.y+n2*b.z);
 // The push is held to 9 % of the length of the edges around the point (the bulge of an arc that turns
 // about 40 degrees over one edge). Normals that disagree with the shape (finger joints, nail seams, hard edges)
 // would otherwise raise lumps. On a shared edge only that edge's length counts, so both sides agree.
 float3 push=curved-flat;
 float3 pair=float3(b.y*b.z,b.z*b.x,b.x*b.y);
 float reach=dot(pair,float3(distance(p[1].vertex.xyz,p[2].vertex.xyz),distance(p[2].vertex.xyz,p[0].vertex.xyz),distance(p[0].vertex.xyz,p[1].vertex.xyz)))/max(pair.x+pair.y+pair.z,1e-6)*.09;
 float far=length(push);
 float3 position=flat+push*(smooth*min(1,reach/max(far,1e-9)));
 if(_DisplaceStrength!=0){
  // The mip level whose texels are as large as the pieces of this triangle: finer detail than the mesh can
  // hold would only make the surface crawl while the camera moves.
  float2 e0=GIN_TESS_UV(p[1].uv)-GIN_TESS_UV(p[0].uv),e1=GIN_TESS_UV(p[2].uv)-GIN_TESS_UV(p[1].uv),e2=GIN_TESS_UV(p[0].uv)-GIN_TESS_UV(p[2].uv);
  float2 size=_DisplaceMap_ST.xy*_DisplaceMap_TexelSize.zw;
  float span=sqrt(max(dot(e0*size,e0*size),max(dot(e1*size,e1*size),dot(e2*size,e2*size))));
  float h=_DisplaceMap.SampleLevel(sampler_DisplaceMap,mapUV*_DisplaceMap_ST.xy+_DisplaceMap_ST.zw,log2(max(span/max(factors.inside,1),1))).r;
  position+=ginAlongNormal(normal,(h-_DisplaceMiddle)*_DisplaceStrength*.001);
 }
#ifdef GIN_TESS_FULL
 appdata v;v.vertex=float4(position,1);v.normal=normal;v.tangent=p[0].tangent*b.x+p[1].tangent*b.y+p[2].tangent*b.z;v.uv=uv;
#ifdef GIN_SKIN
 float4 uv12=p[0].uv12*b.x+p[1].uv12*b.y+p[2].uv12*b.z;v.uv1=uv12.xy;v.uv2=uv12.zw;v.uv3=p[0].uv3*b.x+p[1].uv3*b.y+p[2].uv3*b.z;
#endif
#if defined(GIN_VERTEX_COLOR) || defined(GIN_SKIN)
 v.color=p[0].color*b.x+p[1].color*b.y+p[2].color*b.z;
#endif
#ifdef GIN_WARP
 v.warpA=p[0].warpA*b.x+p[1].warpA*b.y+p[2].warpA*b.z;v.warpB=p[0].warpB*b.x+p[1].warpB*b.y+p[2].warpB*b.z;
#endif
 return vert(v);
#else
 appdata_base v;v.vertex=float4(position,1);v.normal=normal;v.texcoord=float4(uv,0,0);
 return GIN_TESS_BASE_VERT(v);
#endif
}
#endif
