Shader "Custom/TimeTravelScroll"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _ScrollDirection ("Scroll Direction", Vector) = (1, 0, 0, 0)
        _ScrollSpeed ("Scroll Speed", Float) = 1.0

        _DistortionStrength ("Distortion Strength", Range(0,1)) = 0.1
        _DistortionScale ("Distortion Scale", Float) = 5.0
    }

    SubShader
    {
        Tags { "RenderType"="Opaque" "RenderPipeline"="UniversalRenderPipeline" }

        Pass
        {
            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            float4 _MainTex_ST;

            float2 _ScrollDirection;
            float _ScrollSpeed;

            float _DistortionStrength;
            float _DistortionScale;

            Varyings vert (Attributes v)
            {
                Varyings o;
                o.positionHCS = TransformObjectToHClip(v.positionOS.xyz);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                return o;
            }

            float noise(float2 p)
            {
                return sin(p.x) * sin(p.y);
            }

            half4 frag (Varyings i) : SV_Target
            {
                float time = _Time.y;

                // 🔷 Scroll UV
                float2 scrollOffset = _ScrollDirection * _ScrollSpeed * time;

                // 🔷 Procedural distortion
                float distortion = noise(i.uv * _DistortionScale + time);
                float2 distortionOffset = distortion * _DistortionStrength;

                float2 finalUV = i.uv + scrollOffset + distortionOffset;

                // 🔷 Sample texture
                half4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, finalUV);

                return col;
            }

            ENDHLSL
        }
    }
}