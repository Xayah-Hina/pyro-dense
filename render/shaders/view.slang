module view;

public struct Camera {
    public float4 eye;
    public float4 forward;
    public float4 right;
    public float4 up;
};

public struct Domain {
    public float4 minimum;
    public float3 size;
    public uint colored_smoke;
};

public struct View {
    public Camera camera;
    public Domain domain;
    public float4 optics;
    public float4 background;
};
public struct Lighting {
    public Domain domain;
    public float4 sun;
    public float4 optics;
};
