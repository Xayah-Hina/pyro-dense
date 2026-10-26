module view;

public struct Camera {
    public float4 eye;
    public float4 forward;
    public float4 right;
    public float4 up;
};

public struct Domain {
    public float4 minimum;
    public float4 size;
};

public struct View {
    public Camera camera;
    public Domain domain;
};

public static const float top_fade = 0.085;
public static const float smoke_extinction = 18.0;
public static const float flame_emission = 10.0;
