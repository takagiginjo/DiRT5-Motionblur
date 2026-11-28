// Snapshot the native TAA motion SRV without transitioning the game's texture.
Texture2D<float4> NativeMotion : register(t0);
RWByteAddressBuffer Snapshot : register(u0);
cbuffer CaptureSettings : register(b0) { uint Width; uint Height; uint RowPitch; };
[numthreads(16,8,1)]
void main(uint3 tid : SV_DispatchThreadID) {
    if(tid.x>=Width || tid.y>=Height) return;
    float4 v=NativeMotion.Load(int3(tid.xy,0));
    uint4 p=f32tof16(v);
    Snapshot.Store2(tid.y*RowPitch+tid.x*8,uint2(p.x|(p.y<<16),p.z|(p.w<<16)));
}
