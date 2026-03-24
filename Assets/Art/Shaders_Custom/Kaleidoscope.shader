Shader "Custom/Kaleidoscope"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _Segments ("Segments", Float) = 6
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        Pass
        {
            CGPROGRAM
            #pragma vertex vert_img
            #pragma fragment frag
            #include "UnityCG.cginc"

            sampler2D _MainTex;
            float _Segments;

            fixed4 frag(v2f_img i) : SV_Target
            {
                float2 uv = i.uv * 2 - 1;

                float r = length(uv);
                float angle = atan2(uv.y, uv.x);

                float segmentAngle = 6.283185 / _Segments;

                angle = fmod(angle, segmentAngle);
                angle = abs(angle - segmentAngle / 2);

                float2 newUV;
                newUV.x = cos(angle) * r;
                newUV.y = sin(angle) * r;

                newUV = newUV * 0.5 + 0.5;

                return tex2D(_MainTex, newUV);
            }
            ENDCG
        }
    }
}