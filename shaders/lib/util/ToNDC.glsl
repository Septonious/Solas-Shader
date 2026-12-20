vec3 ToNDC(vec3 screenPos, mat4 projectionInverse) {
	vec4 iProjDiag = vec4(projectionInverse[0].x,
						  projectionInverse[1].y,
						  projectionInverse[2].zw);
    vec3 p3 = screenPos * 2.0 - 1.0;
    vec4 NDC = iProjDiag * p3.xyzz + projectionInverse[3];
    
    return NDC.xyz / NDC.w;
}

vec3 ToNDC(vec3 screenPos) {
	return ToNDC(screenPos, gbufferProjectionInverse);
}
