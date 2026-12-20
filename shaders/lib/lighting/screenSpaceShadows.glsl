//Based on BSL
vec3 computeScreenSpaceShadows(vec3 viewPos, vec3 lightVector, sampler2D depthtex, mat4 projection, mat4 projectionInverse, float dither, float voxyTransparentAlpha) {
	if (voxyTransparentAlpha > 0.01) return vec3(1.0);
    
    float shadow = 1.0;

	float traceZ = 0.0;
	float zDelta = 0.0;
	float thickness = 4.0;

	float traceStep = exp2(dither * 0.5 - 2.0);

	for (int i = 0; i < 16; i++, traceStep *= 1.41421356237) {
		if (shadow < 0.001) break;

		vec3 tracePos = viewPos + lightVector * traceStep;

		vec4 pos = projection * vec4(tracePos, 1.0);
		if (pos.w == 0.0) break;
                pos = pos / pos.w * 0.5 + 0.5;

		if (pos.x < 0.0 || pos.x > 1.0 || pos.y < 0.0 || pos.y > 1.0) break;

		#ifdef VOXY
		traceZ = texture2D(depthtex0, pos.xy).r;
		zDelta = -tracePos.z - GetLinearDepth(traceZ, gbufferProjectionInverse);
		
		if (traceZ >= 1.0) {
		#endif
			traceZ = texture2D(depthtex, pos.xy).r;
			zDelta = -tracePos.z - GetLinearDepth(traceZ, projectionInverse);
		#ifdef VOXY
		}
		#endif

		shadow *= 1.0 - smoothstep(0.0, 0.5, zDelta) * smoothstep(-thickness - 1.0, -thickness, -zDelta);
		thickness += 0.5;
	}

    #ifdef OVERWORLD
	vec3 shadowCol = ambientCol;
    #else
    vec3 shadowCol = endAmbientCol;
    #endif

	return mix(shadowCol, vec3(1.0), min(0.5 + shadow * 0.5, 1.0));
}