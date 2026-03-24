Shader "Custom/TimeTravelScroll"
{
    
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}

        _ScrollDirection ("Scroll Direction (XY)", Vector) = (1, 0, 0, 0)
        _ScrollSpeed ("Scroll Speed", Float) = 1.0

        _DistortionStrength ("Distortion Strength", Range(0,1)) = 0.1
        _DistortionScale ("Distortion Scale", Float) = 5.0
    }

    SubShader
    {
        Tags { "RenderType"="Opaque" "RenderPipeline"="UniversalRenderPipeline" }

        Pass
        {
            Name "ForwardUnlit"

            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv         : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float2 uv          : TEXCOORD0;
            };

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            float4 _MainTex_ST;

            float2 _ScrollDirection;
            float  _ScrollSpeed;

            float  _DistortionStrength;
            float  _DistortionScale;

            // 🔷 Vertex
            Varyings vert (Attributes v)
            {
                Varyings o;
                o.positionHCS = TransformObjectToHClip(v.positionOS.xyz);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                return o;
            }

            // 🔷 Smooth periodic noise (seamless)
            float seamlessNoise(float2 p)
            {
                return sin(p.x) * cos(p.y);
            }

            // 🔷 Fragment
            half4 frag (Varyings i) : SV_Target
            {
                float time = _Time.y;

                // =========================
                // 1. Scroll UV
                // =========================
                float2 uv = i.uv + (_ScrollDirection * _ScrollSpeed * time);

                // Wrap UV (removes seam)
                uv = frac(uv);

                // =========================
                // 2. Procedural Distortion
                // =========================
                float2 noiseUV = uv * _DistortionScale + time;

                float distortion = seamlessNoise(noiseUV);

                float2 distortionOffset = distortion * _DistortionStrength;

                uv += distortionOffset;

                // Wrap AGAIN after distortion (critical)
                uv = frac(uv);

                // =========================
                // 3. Sample Texture
                // =========================
                half4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv);

                return col;
            }

            ENDHLSL
        }
    }
}